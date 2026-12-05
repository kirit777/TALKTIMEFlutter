package com.talktime.talktime

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import java.util.Calendar

class TalkingClockAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val enabled = prefs.getBoolean(KEY_ENABLED, false)
        if (!enabled) return

        val intervalMinutes = prefs.getInt(KEY_INTERVAL, 15).coerceAtLeast(1)
        val languageCode = prefs.getString(KEY_LANG_CODE, "en") ?: "en"
        val ttsLocale = prefs.getString(KEY_TTS_LOCALE, "en-US") ?: "en-US"
        val use24Hour = prefs.getBoolean(KEY_USE_24H, false)
        val includeDate = prefs.getBoolean(KEY_INCLUDE_DATE, true)

        val windowEnabled = prefs.getBoolean(KEY_WINDOW_ENABLED, true)
        val windowStartMin = prefs.getInt(KEY_WINDOW_START_MIN, 8 * 60)
        val windowEndMin = prefs.getInt(KEY_WINDOW_END_MIN, 21 * 60)

        val cal = Calendar.getInstance()
        val nowMinutes = cal.get(Calendar.HOUR_OF_DAY) * 60 + cal.get(Calendar.MINUTE)
        val withinWindow = !windowEnabled || isWithinWindow(nowMinutes, windowStartMin, windowEndMin)

        if (withinWindow) {
            val serviceIntent = Intent(context, TalkingClockBackgroundService::class.java).apply {
                action = TalkingClockBackgroundService.ACTION_SPEAK_NOW
                putExtra(KEY_LANG_CODE, languageCode)
                putExtra(KEY_TTS_LOCALE, ttsLocale)
                putExtra(KEY_USE_24H, use24Hour)
                putExtra(KEY_INCLUDE_DATE, includeDate)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(serviceIntent)
            } else {
                context.startService(serviceIntent)
            }
        }

        scheduleNextAlarm(context, intervalMinutes)
    }

    companion object {
        const val PREFS_NAME = "talktime_native_bg_prefs"
        const val KEY_ENABLED = "bg_enabled"
        const val KEY_INTERVAL = "bg_interval_minutes"
        const val KEY_LANG_CODE = "bg_lang_code"
        const val KEY_TTS_LOCALE = "bg_tts_locale"
        const val KEY_USE_24H = "bg_use_24h"
        const val KEY_INCLUDE_DATE = "bg_include_date"
        const val KEY_WINDOW_ENABLED = "bg_window_enabled"
        const val KEY_WINDOW_START_MIN = "bg_window_start_min"
        const val KEY_WINDOW_END_MIN = "bg_window_end_min"
        private const val REQUEST_CODE = 4041

        fun isWithinWindow(nowMinutes: Int, startMin: Int, endMin: Int): Boolean {
            if (startMin == endMin) return true
            return if (startMin < endMin) {
                nowMinutes in startMin..endMin
            } else {
                nowMinutes >= startMin || nowMinutes <= endMin
            }
        }

        fun scheduleNextAlarm(context: Context, intervalMinutes: Int) {
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val now = Calendar.getInstance()
            val minutesSinceMidnight = now.get(Calendar.HOUR_OF_DAY) * 60 + now.get(Calendar.MINUTE)
            val nextSlotMinutes = ((minutesSinceMidnight / intervalMinutes) + 1) * intervalMinutes

            val triggerCal = Calendar.getInstance().apply {
                set(Calendar.HOUR_OF_DAY, 0)
                set(Calendar.MINUTE, 0)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
                add(Calendar.MINUTE, nextSlotMinutes)
            }

            val intent = Intent(context, TalkingClockAlarmReceiver::class.java)
            val pendingIntent = PendingIntent.getBroadcast(
                context,
                REQUEST_CODE,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && !alarmManager.canScheduleExactAlarms()) {
                    alarmManager.setAndAllowWhileIdle(
                        AlarmManager.RTC_WAKEUP,
                        triggerCal.timeInMillis,
                        pendingIntent
                    )
                } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    alarmManager.setExactAndAllowWhileIdle(
                        AlarmManager.RTC_WAKEUP,
                        triggerCal.timeInMillis,
                        pendingIntent
                    )
                } else {
                    alarmManager.setExact(
                        AlarmManager.RTC_WAKEUP,
                        triggerCal.timeInMillis,
                        pendingIntent
                    )
                }
            } catch (_: SecurityException) {
                alarmManager.setAndAllowWhileIdle(
                    AlarmManager.RTC_WAKEUP,
                    triggerCal.timeInMillis,
                    pendingIntent
                )
            }
        }

        fun cancelAlarm(context: Context) {
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val intent = Intent(context, TalkingClockAlarmReceiver::class.java)
            val pendingIntent = PendingIntent.getBroadcast(
                context,
                REQUEST_CODE,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            alarmManager.cancel(pendingIntent)
        }
    }
}