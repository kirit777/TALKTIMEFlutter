package com.talktime.talktime

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build

class BootCompletedReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_BOOT_COMPLETED) return
        val prefs = context.getSharedPreferences(TalkingClockAlarmReceiver.PREFS_NAME, Context.MODE_PRIVATE)
        if (!prefs.getBoolean(TalkingClockAlarmReceiver.KEY_ENABLED, false)) return

        val interval = prefs.getInt(TalkingClockAlarmReceiver.KEY_INTERVAL, 15).coerceAtLeast(1)
        val serviceIntent = Intent(context, TalkingClockBackgroundService::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            context.startForegroundService(serviceIntent)
        } else {
            context.startService(serviceIntent)
        }
        TalkingClockAlarmReceiver.scheduleNextAlarm(context, interval)
    }
}