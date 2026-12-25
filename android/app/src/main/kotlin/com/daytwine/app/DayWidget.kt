package com.daytwine.app

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.Path
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.util.SizeF
import android.view.View
import android.widget.RemoteViews
import androidx.work.Data
import androidx.work.ExistingWorkPolicy
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.WorkManager
import dev.fluttercommunity.workmanager.BackgroundWorker
import org.json.JSONArray
import org.json.JSONObject

/**
 * The day bar and the next routines. A tap on one marks it done, and another tap takes that
 * back. The app prepares every word and colour, so this only draws them.
 */
class DayWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val content = read(context)
        for (id in ids) manager.updateAppWidget(id, draw(context, manager, id, content))
        if (ids.isEmpty()) return
        // Tomorrow has other rows, also when nobody opens the app.
        // An alarm, because a new job would stop the one that is drawing now.
        if (content == null) return work(context, "")
        val soon = System.currentTimeMillis() + MINUTE
        context.getSystemService(AlarmManager::class.java)
            .set(AlarmManager.RTC, content.getLong("until").coerceAtLeast(soon), redraw(context))
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        manager: AppWidgetManager,
        id: Int,
        options: Bundle,
    ) = manager.updateAppWidget(id, draw(context, manager, id, read(context)))

    override fun onDisabled(context: Context) {
        context.getSystemService(AlarmManager::class.java).cancel(redraw(context))
        context.getSharedPreferences(STORE, Context.MODE_PRIVATE).edit().clear().apply()
    }

    private fun draw(
        context: Context,
        manager: AppWidgetManager,
        id: Int,
        content: JSONObject?,
    ): RemoteViews {
        // Newer phones choose by the true size themselves, also while it is being resized.
        if (content != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            return RemoteViews(
                (1..MOST).associate {
                    SizeF(100f, (HEADER + it * ROW).toFloat()) to draw(context, manager, id, content, it)
                },
            )
        }
        val height = manager.getAppWidgetOptions(id)
            .getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 220)
        return draw(context, manager, id, content, ((height - HEADER) / ROW).coerceIn(1, MOST))
    }

    /** The widget with room for [fit] rows. */
    private fun draw(
        context: Context,
        manager: AppWidgetManager,
        id: Int,
        content: JSONObject?,
        fit: Int,
    ): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.day_widget)
        views.setOnClickPendingIntent(R.id.widget, open(context, "/today", 0))
        views.removeAllViews(R.id.rows)
        if (content == null) {
            views.setTextViewText(R.id.title, context.getString(R.string.app_name))
            return views
        }
        val colours = content.getJSONObject(if (isDark(context, content)) "dark" else "light")
        fun colour(name: String) = colours.getLong(name).toInt()
        views.setInt(
            R.id.widget,
            "setLayoutDirection",
            if (content.getBoolean("rtl")) View.LAYOUT_DIRECTION_RTL else View.LAYOUT_DIRECTION_LTR,
        )
        views.setInt(R.id.ground, "setColorFilter", colour("ground"))
        views.setTextViewText(R.id.title, content.getString("title"))
        views.setTextColor(R.id.title, colour("text"))
        views.setTextViewText(R.id.count, content.getString("count"))
        views.setTextColor(R.id.count, colour("quiet"))

        val options = manager.getAppWidgetOptions(id)
        val density = context.resources.displayMetrics.density
        val width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 300) - 2 * SIDE
        views.setImageViewBitmap(
            R.id.bar,
            bar(content, colour("empty"), (width.coerceAtLeast(60) * density).toInt(), density),
        )
        views.setContentDescription(R.id.bar, content.getString("count"))

        val rows = content.getJSONArray("rows")
        // What is done stays in reach to take it back, if there is room.
        val first = if (fit < 3) content.optInt("open") else 0
        for (i in first until minOf(rows.length(), first + fit)) {
            val row = rows.getJSONObject(i)
            val line = RemoteViews(context.packageName, R.layout.day_widget_row)
            line.setTextViewText(R.id.name, row.getString("name"))
            line.setTextColor(R.id.name, colour("text"))
            line.setTextViewText(R.id.detail, row.getString("detail"))
            line.setTextColor(R.id.detail, colour("quiet"))
            line.setImageViewBitmap(R.id.circle, circle(row, isDark(context, content), density))
            line.setContentDescription(R.id.row, row.getString(if (row.optBoolean("done")) "sayUndo" else "say"))
            // For null `optString` would answer with the word "null".
            val page = if (row.isNull("page")) "" else row.getString("page")
            line.setOnClickPendingIntent(
                R.id.row,
                if (page.isEmpty()) log(context, row.getString("key"), i) else open(context, page, i + 1),
            )
            views.addView(R.id.rows, line)
        }
        val note = content.getString("empty")
        views.setViewVisibility(R.id.empty, if (note.isEmpty()) View.GONE else View.VISIBLE)
        views.setTextViewText(R.id.empty, note)
        views.setTextColor(R.id.empty, colour("quiet"))
        return views
    }

    private fun redraw(context: Context): PendingIntent =
        PendingIntent.getBroadcast(
            context,
            REDRAW,
            Intent(context, DayWidgetTap::class.java).putExtra(KEY, ""),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

    private fun isDark(context: Context, content: JSONObject) = when (content.getString("theme")) {
        "dark" -> true
        "light" -> false
        else ->
            context.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK ==
                Configuration.UI_MODE_NIGHT_YES
    }

    private fun bar(content: JSONObject, empty: Int, width: Int, density: Float): Bitmap {
        val height = 8 * density
        val image = Bitmap.createBitmap(width, height.toInt().coerceAtLeast(1), Bitmap.Config.ARGB_8888)
        val canvas = Canvas(image)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG)
        val parts = content.getJSONArray("bar")
        if (parts.length() == 0) {
            paint.color = empty
            canvas.drawRoundRect(0f, 0f, width.toFloat(), height, height / 2, height / 2, paint)
            return image
        }
        if (content.getBoolean("rtl")) canvas.scale(-1f, 1f, width / 2f, 0f)
        val gap = 3 * density
        val part = (width - gap * (parts.length() - 1)) / parts.length()
        for (i in 0 until parts.length()) {
            val one = parts.getJSONObject(i)
            val start = i * (part + gap)
            paint.color = empty
            canvas.drawRoundRect(start, 0f, start + part, height, height / 2, height / 2, paint)
            canvas.save()
            canvas.clipRect(start, 0f, start + part * one.getDouble("fill").toFloat(), height)
            paint.color = one.getLong("colour").toInt()
            canvas.drawRoundRect(start, 0f, start + part, height, height / 2, height / 2, paint)
            canvas.restore()
        }
        return image
    }

    /** A ring, or a filled circle with a tick. */
    private fun circle(row: JSONObject, isDark: Boolean, density: Float): Bitmap {
        val size = 28 * density
        val image = Bitmap.createBitmap(size.toInt(), size.toInt(), Bitmap.Config.ARGB_8888)
        val canvas = Canvas(image)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG)
        val line = 2.5f * density
        val isDone = row.optBoolean("done")
        paint.color = row.getLong(if (isDone) "fill" else if (isDark) "ringDark" else "ring").toInt()
        paint.strokeWidth = line
        paint.style = if (isDone) Paint.Style.FILL else Paint.Style.STROKE
        canvas.drawCircle(size / 2, size / 2, size / 2 - line, paint)
        if (isDone) {
            paint.color = row.getLong("onFill").toInt()
            paint.style = Paint.Style.STROKE
            paint.strokeCap = Paint.Cap.ROUND
            paint.strokeJoin = Paint.Join.ROUND
            canvas.drawPath(
                Path().apply {
                    moveTo(size * .32f, size * .52f)
                    lineTo(size * .45f, size * .64f)
                    lineTo(size * .69f, size * .38f)
                },
                paint,
            )
        }
        return image
    }

    private fun open(context: Context, page: String, code: Int): PendingIntent =
        PendingIntent.getActivity(
            context,
            code,
            Intent(context, MainActivity::class.java)
                .setAction(Intent.ACTION_VIEW)
                .setData(Uri.parse("https://daytwine-app.web.app$page")),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

    private fun log(context: Context, key: String, code: Int): PendingIntent =
        PendingIntent.getBroadcast(
            context,
            code,
            Intent(context, DayWidgetTap::class.java).putExtra(KEY, key),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

    companion object {
        const val KEY = "key"
        private const val STORE = "day_widget"
        private const val CONTENT = "content"
        private const val TURN = "turn"
        private const val REFRESH = "day_widget_refresh"
        private const val LOG = "day_widget_log"
        private const val MINUTE = 60_000L

        /** Apart from the numbers of the rows. */
        private const val REDRAW = 100

        // In dp.
        private const val SIDE = 16
        private const val HEADER = 68
        private const val ROW = 48

        /** The most rows it shows. */
        private const val MOST = 7

        fun read(context: Context): JSONObject? =
            context.getSharedPreferences(STORE, Context.MODE_PRIVATE)
                .getString(CONTENT, null)?.let(::JSONObject)

        /** Shows at once what a tap does. The log itself follows a moment later. */
        fun tap(context: Context, key: String) {
            val content = read(context) ?: return
            val rows = content.getJSONArray("rows")
            val row = (0 until rows.length()).map(rows::getJSONObject)
                .firstOrNull { it.optString(KEY) == key } ?: return
            val isDone = row.getBoolean("done")
            val detail = row.getString("detail")
            val after = row.getJSONArray("after")
            if (isDone) {
                row.put("done", false).put("detail", row.getString("undo"))
                    .put("after", JSONArray().put(JSONObject().put("detail", detail).put("done", true)))
            } else if (after.length() > 0) {
                val next = after.getJSONObject(0)
                after.remove(0)
                row.put("done", next.getBoolean("done")).put("detail", next.getString("detail"))
                    .put("undo", detail)
            }
            val store = context.getSharedPreferences(STORE, Context.MODE_PRIVATE)
            val turn = store.getLong(TURN, 0) + 1
            store.edit().putString(CONTENT, content.toString()).putLong(TURN, turn).apply()
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, DayWidget::class.java))
            for (id in ids) manager.updateAppWidget(id, DayWidget().draw(context, manager, id, content))
            work(context, "$turn|${if (isDone) "undo" else "done"}|$key")
        }

        /** Runs the app's own code without opening it. An empty [tap] only draws again. */
        fun work(context: Context, tap: String) {
            val task = Data.Builder()
                .putString(BackgroundWorker.DART_TASK_KEY, "widget|$tap")
                .build()
            WorkManager.getInstance(context).enqueueUniqueWork(
                if (tap.isEmpty()) REFRESH else LOG,
                if (tap.isEmpty()) ExistingWorkPolicy.KEEP else ExistingWorkPolicy.APPEND_OR_REPLACE,
                OneTimeWorkRequestBuilder<BackgroundWorker>()
                    .setInputData(task)
                    .build(),
            )
        }
    }
}

/** A tap on a row of the widget, or the time to draw it again when nothing was tapped. */
class DayWidgetTap : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val key = intent.getStringExtra(DayWidget.KEY) ?: return
        if (key.isEmpty()) DayWidget.work(context, "") else DayWidget.tap(context, key)
    }
}
