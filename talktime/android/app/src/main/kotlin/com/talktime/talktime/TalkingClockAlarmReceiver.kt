package com.talktime.talktime

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import org.json.JSONArray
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

        val quietEnabled = prefs.getBoolean(KEY_QUIET_ENABLED, false)
        val quietStartMin = prefs.getInt(KEY_QUIET_START_MIN, 22 * 60)
        val quietEndMin = prefs.getInt(KEY_QUIET_END_MIN, 7 * 60)
        val schedulesJson = prefs.getString(KEY_SCHEDULES_JSON, "[]") ?: "[]"

        val cal = Calendar.getInstance()
        val nowMinutes = cal.get(Calendar.HOUR_OF_DAY) * 60 + cal.get(Calendar.MINUTE)
        val isoWeekday = when (cal.get(Calendar.DAY_OF_WEEK)) {
            Calendar.MONDAY -> 1
            Calendar.TUESDAY -> 2
            Calendar.WEDNESDAY -> 3
            Calendar.THURSDAY -> 4
            Calendar.FRIDAY -> 5
            Calendar.SATURDAY -> 6
            else -> 7
        }

        val isQuiet = quietEnabled && isWithinWindow(nowMinutes, quietStartMin, quietEndMin)
        var shouldSpeak = !isQuiet
        var effectiveIncludeDate = includeDate

        if (shouldSpeak && schedulesJson != "[]") {
            val matchedObj = findMatchingScheduleJson(schedulesJson, nowMinutes, isoWeekday)
            if (matchedObj != null) {
                effectiveIncludeDate = matchedObj.optBoolean("includeDate", includeDate)
            } else {
                shouldSpeak = false
            }
        }

        if (shouldSpeak) {
            val serviceIntent = Intent(context, TalkingClockBackgroundService::class.java).apply {
                action = TalkingClockBackgroundService.ACTION_SPEAK_NOW
                putExtra(KEY_LANG_CODE, languageCode)
                putExtra(KEY_TTS_LOCALE, ttsLocale)
                putExtra(KEY_USE_24H, use24Hour)
                putExtra(KEY_INCLUDE_DATE, effectiveIncludeDate)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(serviceIntent)
            } else {
                context.startService(serviceIntent)
            }
        }

        scheduleNextAlarm(context, intervalMinutes)
    }

    private fun findMatchingScheduleJson(
        schedulesJson: String,
        nowMinutes: Int,
        isoWeekday: Int
    ): org.json.JSONObject? {
        return try {
            val array = JSONArray(schedulesJson)
            for (i in 0 until array.length()) {
                val obj = array.getJSONObject(i)
                if (!obj.optBoolean("enabled", true)) continue
                val interval = obj.optInt("intervalMinutes", 15).coerceAtLeast(1)
                if (nowMinutes % interval != 0) continue

                val startMin = obj.optInt("startMinutes", 0)
                val endMin = obj.optInt("endMinutes", 1439)
                if (!isWithinWindow(nowMinutes, startMin, endMin)) continue

                val days = obj.optJSONArray("weekdays")
                var dayMatches = days == null || days.length() == 0
                if (days != null) {
                    for (d in 0 until days.length()) {
                        if (days.getInt(d) == isoWeekday) {
                            dayMatches = true
                            break
                        }
                    }
                }
                if (dayMatches) return obj
            }
            null
        } catch (_: Exception) {
            null
        }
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
        const val KEY_SCHEDULES_JSON = "bg_schedules_json"
        const val KEY_QUIET_ENABLED = "bg_quiet_enabled"
        const val KEY_QUIET_START_MIN = "bg_quiet_start_min"
        const val KEY_QUIET_END_MIN = "bg_quiet_end_min"
        private const val REQUEST_CODE = 4041

        fun isWithinWindow(nowMinutes: Int, startMin: Int, endMin: Int): Boolean {
            if (startMin == endMin) return true
            return if (startMin < endMin) {
                nowMinutes in startMin..endMin
            } else {
                nowMinutes >= startMin || nowMinutes <= endMin
            }
        }

        fun scheduleNextAlarm(
            context: Context,
            intervalMinutes: Int,
            overrideTriggerMs: Long? = null
        ) {
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val triggerAtMillis: Long = overrideTriggerMs ?: run {
                val now = Calendar.getInstance()
                val minutesSinceMidnight =
                    now.get(Calendar.HOUR_OF_DAY) * 60 + now.get(Calendar.MINUTE)
                val step = 1
                val nextSlotMinutes = minutesSinceMidnight + step
                Calendar.getInstance().apply {
                    set(Calendar.HOUR_OF_DAY, 0)
                    set(Calendar.MINUTE, 0)
                    set(Calendar.SECOND, 0)
                    set(Calendar.MILLISECOND, 0)
                    add(Calendar.MINUTE, nextSlotMinutes)
                }.timeInMillis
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
                        triggerAtMillis,
                        pendingIntent
                    )
                } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    alarmManager.setExactAndAllowWhileIdle(
                        AlarmManager.RTC_WAKEUP,
                        triggerAtMillis,
                        pendingIntent
                    )
                } else {
                    alarmManager.setExact(
                        AlarmManager.RTC_WAKEUP,
                        triggerAtMillis,
                        pendingIntent
                    )
                }
            } catch (_: SecurityException) {
                alarmManager.setAndAllowWhileIdle(
                    AlarmManager.RTC_WAKEUP,
                    triggerAtMillis,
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