package com.daytwine.app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import androidx.work.Data
import androidx.work.ExistingWorkPolicy
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.WorkManager
import dev.fluttercommunity.workmanager.BackgroundWorker

/** Plans the reminders again when the clock or time zone of the phone changes. */
class ZoneReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val task = Data.Builder().putString(BackgroundWorker.DART_TASK_KEY, "replan").build()
        WorkManager.getInstance(context).enqueueUniqueWork(
            "replan_now",
            ExistingWorkPolicy.REPLACE,
            OneTimeWorkRequestBuilder<BackgroundWorker>().setInputData(task).build(),
        )
    }
}
