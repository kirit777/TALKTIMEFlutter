package com.talktime.talktime

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import androidx.core.app.NotificationCompat
import org.json.JSONArray
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale
import java.util.TimeZone

/**
 * On-demand transient speech service: starts only when an announcement or widget
 * speech trigger is needed, speaks the phrase via TextToSpeech, and immediately
 * shuts down (stopForeground + stopSelf) once finished.
 */
class TalkingClockBackgroundService : Service(), TextToSpeech.OnInitListener {
    private var tts: TextToSpeech? = null
    private var ttsReady = false
    private var pendingPhrase: String? = null
    private var pendingLocale: Locale = Locale.US
    private val shutdownHandler = Handler(Looper.getMainLooper())
    private val autoStopRunnable = Runnable { shutdownAndStopSelf() }

    override fun onCreate() {
        super.onCreate()
        ensureNotificationChannel()
        tts = TextToSpeech(this, this)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val action = intent?.action
        if (action != ACTION_SPEAK_NOW && action != ACTION_SPEAK_WORLD_CLOCK) {
            // Not needed right now -> turn off immediately without staying active
            startForeground(NOTIFICATION_ID, buildTransientNotification())
            shutdownAndStopSelf()
            return START_NOT_STICKY
        }

        startForeground(NOTIFICATION_ID, buildTransientNotification())

        val langCode = intent.getStringExtra(TalkingClockAlarmReceiver.KEY_LANG_CODE) ?: "en"
        val ttsLocaleTag = intent.getStringExtra(TalkingClockAlarmReceiver.KEY_TTS_LOCALE) ?: "en-US"
        val use24h = intent.getBooleanExtra(TalkingClockAlarmReceiver.KEY_USE_24H, false)
        val includeDate = intent.getBooleanExtra(TalkingClockAlarmReceiver.KEY_INCLUDE_DATE, true)

        pendingLocale = Locale.forLanguageTag(ttsLocaleTag)
        pendingPhrase = if (action == ACTION_SPEAK_WORLD_CLOCK) {
            val citiesJson = intent.getStringExtra("world_clock_cities_json") ?: "[]"
            buildWorldClockPhrase(citiesJson, use24h)
        } else {
            buildLocalizedPhrase(langCode, use24h, includeDate)
        }

        // Safety watchdog: guarantee service terminates within 12s even if TTS stalls
        shutdownHandler.removeCallbacks(autoStopRunnable)
        shutdownHandler.postDelayed(autoStopRunnable, 12_000L)

        if (ttsReady) {
            speakPending()
        }
        return START_NOT_STICKY
    }

    override fun onInit(status: Int) {
        if (status == TextToSpeech.SUCCESS) {
            ttsReady = true
            tts?.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
                override fun onStart(utteranceId: String?) {}

                override fun onDone(utteranceId: String?) {
                    if (pendingPhrase.isNullOrBlank()) {
                        shutdownAndStopSelf()
                    } else {
                        speakPending()
                    }
                }

                @Deprecated("Deprecated in Java")
                override fun onError(utteranceId: String?) {
                    shutdownAndStopSelf()
                }
            })
            speakPending()
        } else {
            shutdownAndStopSelf()
        }
    }

    private fun shutdownAndStopSelf() {
        shutdownHandler.removeCallbacks(autoStopRunnable)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
        stopSelf()
    }

    private fun speakPending() {
        val phrase = pendingPhrase
        if (phrase.isNullOrBlank()) {
            shutdownAndStopSelf()
            return
        }
        val engine = tts
        if (engine == null) {
            shutdownAndStopSelf()
            return
        }
        engine.language = pendingLocale
        engine.setSpeechRate(0.95f)
        engine.speak(phrase, TextToSpeech.QUEUE_FLUSH, null, "talktime_bg_utterance")
        pendingPhrase = null
    }

    private fun buildWorldClockPhrase(citiesJson: String, use24h: Boolean): String {
        val timeFmt = SimpleDateFormat(if (use24h) "HH:mm" else "h:mm a", Locale.US).apply {
            timeZone = TimeZone.getTimeZone("UTC")
        }
        return try {
            val arr = JSONArray(citiesJson)
            if (arr.length() == 0) {
                return buildLocalizedPhrase("en", use24h, false)
            }
            val parts = mutableListOf<String>()
            val limit = arr.length().coerceAtMost(5)
            for (i in 0 until limit) {
                val obj = arr.getJSONObject(i)
                val name = obj.optString("cityName", "City")
                val offsetMin = obj.optInt("utcOffsetMinutes", 0)
                val cityCal = Calendar.getInstance(TimeZone.getTimeZone("UTC")).apply {
                    add(Calendar.MINUTE, offsetMin)
                }
                parts.add("In $name, ${timeFmt.format(cityCal.time)}")
            }
            parts.joinToString(". ") + "."
        } catch (_: Exception) {
            buildLocalizedPhrase("en", use24h, false)
        }
    }

    private fun buildLocalizedPhrase(langCode: String, use24h: Boolean, includeDate: Boolean): String {
        val cal = Calendar.getInstance()
        val hour24 = cal.get(Calendar.HOUR_OF_DAY)
        val hour12 = if (hour24 % 12 == 0) 12 else hour24 % 12
        val min = cal.get(Calendar.MINUTE)
        val timeText = if (use24h) {
            SimpleDateFormat("HH:mm", Locale.US).format(cal.time)
        } else {
            SimpleDateFormat("h:mm a", Locale.US).format(cal.time)
        }
        val dateText = SimpleDateFormat("d/M/yyyy", Locale.US).format(cal.time)

        return when (langCode) {
            "hi" -> "नमस्ते। अभी समय है ${if (use24h) hour24 else hour12} बजकर ${min} मिनट।${if (includeDate) " आज ${dateText} है।" else ""}"
            "gu" -> "નમસ્તે. અત્યારે સમય ${if (use24h) hour24 else hour12} વાગ્યે ${min} મિનિટ થયો છે.${if (includeDate) " આજે તારીખ ${dateText} છે." else ""}"
            "zh" -> "现在时间是${if (use24h) hour24 else hour12}点${min}分。${if (includeDate) "今天是${dateText}。" else ""}"
            "es" -> "Son las ${timeText}.${if (includeDate) " Hoy es ${dateText}." else ""}"
            "ar" -> "الساعة الآن ${timeText}.${if (includeDate) " اليوم هو ${dateText}." else ""}"
            "fr" -> "Il est ${timeText}.${if (includeDate) " Nous sommes le ${dateText}." else ""}"
            "bn" -> "এখন সময় ${if (use24h) hour24 else hour12} টা ${min} মিনিট।${if (includeDate) " আজ ${dateText}।" else ""}"
            "pt" -> "Agora são ${timeText}.${if (includeDate) " Hoje é ${dateText}." else ""}"
            "ru" -> "Сейчас ${timeText}.${if (includeDate) " Сегодня ${dateText}." else ""}"
            "ur" -> "اس وقت ${if (use24h) hour24 else hour12} بج کر ${min} منٹ ہوئے ہیں۔${if (includeDate) " آج ${dateText} ہے۔" else ""}"
            "id" -> "Sekarang pukul ${timeText}.${if (includeDate) " Hari ini ${dateText}." else ""}"
            "de" -> "Es ist ${timeText}.${if (includeDate) " Heute ist der ${dateText}." else ""}"
            "ja" -> "現在の時刻は${if (use24h) hour24 else hour12}時${min}分です。${if (includeDate) "今日は${dateText}です。" else ""}"
            else -> "The time is ${timeText}.${if (includeDate) " Today is ${dateText}." else ""}"
        }
    }

    private fun buildTransientNotification(): Notification {
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("TalkTime")
            .setContentText("Announcing current time...")
            .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .build()
    }

    private fun ensureNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "TalkTime Voice Announcements",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Briefly active while speaking scheduled time announcements"
            }
            val manager = getSystemService(NotificationManager::class.java)
            manager.createNotificationChannel(channel)
        }
    }

    override fun onDestroy() {
        shutdownHandler.removeCallbacks(autoStopRunnable)
        tts?.stop()
        tts?.shutdown()
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    companion object {
        const val ACTION_SPEAK_NOW = "com.talktime.talktime.ACTION_SPEAK_NOW"
        const val ACTION_SPEAK_WORLD_CLOCK = "com.talktime.talktime.ACTION_SPEAK_WORLD_CLOCK"
        private const val CHANNEL_ID = "talktime_foreground_clock_channel"
        private const val NOTIFICATION_ID = 7071
    }
}