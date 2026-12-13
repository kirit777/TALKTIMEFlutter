package com.talktime.talktime

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build

class WidgetSpeakReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action ?: return
        if (action != ACTION_WIDGET_SPEAK && action != ACTION_SPEAK_WORLD_CLOCK) return

        val widgetPrefs = context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
        val bgPrefs = context.getSharedPreferences(TalkingClockAlarmReceiver.PREFS_NAME, Context.MODE_PRIVATE)

        val langCode = widgetPrefs.getString("language_code", null)
            ?: bgPrefs.getString(TalkingClockAlarmReceiver.KEY_LANG_CODE, "en")
            ?: "en"
        val ttsLocale = widgetPrefs.getString("tts_locale", null)
            ?: bgPrefs.getString(TalkingClockAlarmReceiver.KEY_TTS_LOCALE, "en-US")
            ?: "en-US"
        val use24h = if (widgetPrefs.contains("use_24_hour")) {
            widgetPrefs.getBoolean("use_24_hour", false)
        } else {
            bgPrefs.getBoolean(TalkingClockAlarmReceiver.KEY_USE_24H, false)
        }
        val includeDate = if (widgetPrefs.contains("show_date")) {
            widgetPrefs.getBoolean("show_date", true)
        } else {
            bgPrefs.getBoolean(TalkingClockAlarmReceiver.KEY_INCLUDE_DATE, true)
        }
        val citiesJson = widgetPrefs.getString("world_clock_cities_json", "[]") ?: "[]"

        val serviceAction = if (action == ACTION_SPEAK_WORLD_CLOCK) {
            TalkingClockBackgroundService.ACTION_SPEAK_WORLD_CLOCK
        } else {
            TalkingClockBackgroundService.ACTION_SPEAK_NOW
        }

        val serviceIntent = Intent(context, TalkingClockBackgroundService::class.java).apply {
            this.action = serviceAction
            putExtra(TalkingClockAlarmReceiver.KEY_LANG_CODE, langCode)
            putExtra(TalkingClockAlarmReceiver.KEY_TTS_LOCALE, ttsLocale)
            putExtra(TalkingClockAlarmReceiver.KEY_USE_24H, use24h)
            putExtra(TalkingClockAlarmReceiver.KEY_INCLUDE_DATE, includeDate)
            putExtra("world_clock_cities_json", citiesJson)
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            context.startForegroundService(serviceIntent)
        } else {
            context.startService(serviceIntent)
        }

        TalkTimeWidgetRenderer.updateAllWidgets(context)
    }

    companion object {
        const val ACTION_WIDGET_SPEAK = "com.talktime.talktime.ACTION_WIDGET_SPEAK"
        const val ACTION_SPEAK_WORLD_CLOCK = "com.talktime.talktime.ACTION_SPEAK_WORLD_CLOCK"
    }
}