package com.daytwine.app

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.IOException
import kotlin.concurrent.thread

/** Answers the few questions about this phone that no package answers. */
class MainActivity : FlutterActivity() {
    private var waiting: MethodChannel.Result? = null
    private var toSave: ByteArray? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "daytwine/phone")
            .setMethodCallHandler(::answer)
    }

    private fun answer(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "isBatteryLimited" -> {
                val power = getSystemService(PowerManager::class.java)
                result.success(!power.isIgnoringBatteryOptimizations(packageName))
            }
            "openBatterySettings" -> {
                openSettings(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
                result.success(null)
            }
            "openReminderSettings" -> {
                openSettings(
                    Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                        .putExtra(Settings.EXTRA_APP_PACKAGE, packageName),
                )
                result.success(null)
            }
            "openLink" -> result.success(openLink(Uri.parse(call.arguments as String)))
            "model" -> result.success(
                "${Build.MANUFACTURER} ${Build.MODEL}, Android ${Build.VERSION.RELEASE}",
            )
            // Android's own file picker, so no storage permission is needed.
            "saveFile" -> {
                toSave = call.argument<ByteArray>("bytes")
                pick(
                    Intent(Intent.ACTION_CREATE_DOCUMENT)
                        .setType(call.argument<String>("type"))
                        .putExtra(Intent.EXTRA_TITLE, call.argument<String>("name")),
                    SAVE,
                    result,
                )
            }
            "openFile" -> pick(Intent(Intent.ACTION_OPEN_DOCUMENT).setType("*/*"), OPEN, result)
            else -> result.notImplemented()
        }
    }

    private fun pick(intent: Intent, code: Int, result: MethodChannel.Result) {
        // A second tap while the picker opens.
        waiting?.success(null)
        waiting = result
        try {
            startActivityForResult(intent.addCategory(Intent.CATEGORY_OPENABLE), code)
        } catch (error: ActivityNotFoundException) {
            waiting = null
            result.error("no_picker", null, null)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != SAVE && requestCode != OPEN) return
        val result = waiting ?: return
        waiting = null
        val bytes = toSave
        toSave = null
        val file = data?.data
        if (resultCode != Activity.RESULT_OK || file == null) {
            result.success(null)
            return
        }
        thread {
            try {
                val answer: Any? = if (requestCode == SAVE) {
                    (contentResolver.openOutputStream(file, "wt") ?: throw IOException())
                        .use { it.write(bytes) }
                    true
                } else {
                    (contentResolver.openInputStream(file) ?: throw IOException())
                        .use { it.readNBytesUpTo(MAX_FILE) }
                }
                runOnUiThread { result.success(answer) }
            } catch (error: Exception) {
                // The message could name a file, so it stays here.
                runOnUiThread { result.error("file", null, null) }
            }
        }
    }

    /** No backup is near this size, and a film picked by mistake must not fill the memory. */
    private fun java.io.InputStream.readNBytesUpTo(limit: Int): ByteArray {
        val out = java.io.ByteArrayOutputStream()
        val part = ByteArray(64 * 1024)
        while (true) {
            val count = read(part)
            if (count < 0) return out.toByteArray()
            out.write(part, 0, count)
            if (out.size() > limit) throw IOException()
        }
    }

    private fun openLink(link: Uri): Boolean = try {
        val action = if (link.scheme == "mailto") Intent.ACTION_SENDTO else Intent.ACTION_VIEW
        startActivity(Intent(action, link))
        true
    } catch (_: ActivityNotFoundException) {
        false
    }

    /** Some phones leave a settings page out, so their main page is next best. */
    private fun openSettings(intent: Intent) {
        try {
            startActivity(intent)
        } catch (_: ActivityNotFoundException) {
            startActivity(Intent(Settings.ACTION_SETTINGS))
        }
    }

    private companion object {
        const val SAVE = 7101
        const val OPEN = 7102
        const val MAX_FILE = 64 * 1024 * 1024
    }
}
