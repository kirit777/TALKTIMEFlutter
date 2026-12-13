package com.talktime.talktime

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class BootCompletedReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_BOOT_COMPLETED) return

        val prefs = context.getSharedPreferences(
            TalkingClockAlarmReceiver.PREFS_NAME,
            Context.MODE_PRIVATE
        )
        val enabled = prefs.getBoolean(TalkingClockAlarmReceiver.KEY_ENABLED, false)
        if (enabled) {
            val interval = prefs.getInt(TalkingClockAlarmReceiver.KEY_INTERVAL, 15).coerceAtLeast(1)
            TalkingClockAlarmReceiver.scheduleNextAlarm(context, interval)
        }

        if (WidgetMinuteTickReceiver.hasActiveWidgets(context)) {
            TalkTimeWidgetRenderer.updateAllWidgets(context)
        }
    }
}