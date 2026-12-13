package com.talktime.talktime

import android.content.Context
import android.content.Intent
import android.media.AudioManager
import android.media.ToneGenerator
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.talktime.talktime/background_clock"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "updateWidgetsNow" -> {
                        TalkTimeWidgetRenderer.updateAllWidgets(this)
                        result.success(true)
                    }

                    "playChime" -> {
                        try {
                            val toneGen = ToneGenerator(AudioManager.STREAM_MUSIC, 80)
                            toneGen.startTone(ToneGenerator.TONE_PROP_BEEP2, 260)
                        } catch (_: Exception) {
                        }
                        result.success(true)
                    }

                    "startBackgroundClock" -> {
                        val interval = call.argument<Int>("intervalMinutes") ?: 15
                        val langCode = call.argument<String>("languageCode") ?: "en"
                        val ttsLocale = call.argument<String>("ttsLocale") ?: "en-US"
                        val use24h = call.argument<Boolean>("use24HourFormat") ?: false
                        val includeDate = call.argument<Boolean>("includeDate") ?: true
                        val windowEnabled = call.argument<Boolean>("windowEnabled") ?: true
                        val windowStart = call.argument<Int>("windowStartMinutes") ?: (8 * 60)
                        val windowEnd = call.argument<Int>("windowEndMinutes") ?: (21 * 60)
                        val schedulesJson = call.argument<String>("schedulesJson") ?: "[]"
                        val quietEnabled = call.argument<Boolean>("quietHoursEnabled") ?: false
                        val quietStart = call.argument<Int>("quietStartMinutes") ?: (22 * 60)
                        val quietEnd = call.argument<Int>("quietEndMinutes") ?: (7 * 60)
                        val nextTriggerMs = call.argument<Number>("nextTriggerEpochMs")?.toLong() ?: 0L

                        val prefs = getSharedPreferences(
                            TalkingClockAlarmReceiver.PREFS_NAME,
                            Context.MODE_PRIVATE
                        )
                        prefs.edit()
                            .putBoolean(TalkingClockAlarmReceiver.KEY_ENABLED, true)
                            .putInt(TalkingClockAlarmReceiver.KEY_INTERVAL, interval)
                            .putString(TalkingClockAlarmReceiver.KEY_LANG_CODE, langCode)
                            .putString(TalkingClockAlarmReceiver.KEY_TTS_LOCALE, ttsLocale)
                            .putBoolean(TalkingClockAlarmReceiver.KEY_USE_24H, use24h)
                            .putBoolean(TalkingClockAlarmReceiver.KEY_INCLUDE_DATE, includeDate)
                            .putBoolean(TalkingClockAlarmReceiver.KEY_WINDOW_ENABLED, windowEnabled)
                            .putInt(TalkingClockAlarmReceiver.KEY_WINDOW_START_MIN, windowStart)
                            .putInt(TalkingClockAlarmReceiver.KEY_WINDOW_END_MIN, windowEnd)
                            .putString(TalkingClockAlarmReceiver.KEY_SCHEDULES_JSON, schedulesJson)
                            .putBoolean(TalkingClockAlarmReceiver.KEY_QUIET_ENABLED, quietEnabled)
                            .putInt(TalkingClockAlarmReceiver.KEY_QUIET_START_MIN, quietStart)
                            .putInt(TalkingClockAlarmReceiver.KEY_QUIET_END_MIN, quietEnd)
                            .apply()

                        // Do NOT keep a persistent foreground service running while idle.
                        // Schedule the next exact alarm; TalkingClockBackgroundService starts
                        // only when an announcement is due and stops immediately after speaking.
                        stopService(Intent(this, TalkingClockBackgroundService::class.java))
                        TalkingClockAlarmReceiver.scheduleNextAlarm(
                            this,
                            interval,
                            overrideTriggerMs = if (nextTriggerMs > System.currentTimeMillis()) nextTriggerMs else null
                        )
                        result.success(true)
                    }

                    "stopBackgroundClock" -> {
                        val prefs = getSharedPreferences(
                            TalkingClockAlarmReceiver.PREFS_NAME,
                            Context.MODE_PRIVATE
                        )
                        prefs.edit()
                            .putBoolean(TalkingClockAlarmReceiver.KEY_ENABLED, false)
                            .apply()
                        TalkingClockAlarmReceiver.cancelAlarm(this)
                        stopService(Intent(this, TalkingClockBackgroundService::class.java))
                        result.success(true)
                    }

                    "requestBatteryOptimizationExemption" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
                            if (!pm.isIgnoringBatteryOptimizations(packageName)) {
                                val intent = Intent(
                                    Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
                                    Uri.parse("package:$packageName")
                                )
                                startActivity(intent)
                            }
                        }
                        result.success(true)
                    }

                    else -> result.notImplemented()
                }
            }
    }
}