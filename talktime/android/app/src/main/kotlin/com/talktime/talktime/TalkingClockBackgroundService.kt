package com.talktime.talktime

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.IBinder
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import androidx.core.app.NotificationCompat
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale

class TalkingClockBackgroundService : Service(), TextToSpeech.OnInitListener {
    private var tts: TextToSpeech? = null
    private var ttsReady = false
    private var pendingPhrase: String? = null
    private var pendingLocale: Locale = Locale.US

    override fun onCreate() {
        super.onCreate()
        ensureNotificationChannel()
        tts = TextToSpeech(this, this)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val prefs = getSharedPreferences(TalkingClockAlarmReceiver.PREFS_NAME, Context.MODE_PRIVATE)
        val interval = prefs.getInt(TalkingClockAlarmReceiver.KEY_INTERVAL, 15)
        startForeground(NOTIFICATION_ID, buildForegroundNotification(interval))

        if (intent?.action == ACTION_SPEAK_NOW) {
            val langCode = intent.getStringExtra(TalkingClockAlarmReceiver.KEY_LANG_CODE) ?: "en"
            val ttsLocaleTag = intent.getStringExtra(TalkingClockAlarmReceiver.KEY_TTS_LOCALE) ?: "en-US"
            val use24h = intent.getBooleanExtra(TalkingClockAlarmReceiver.KEY_USE_24H, false)
            val includeDate = intent.getBooleanExtra(TalkingClockAlarmReceiver.KEY_INCLUDE_DATE, true)

            pendingLocale = Locale.forLanguageTag(ttsLocaleTag)
            pendingPhrase = buildLocalizedPhrase(langCode, use24h, includeDate)
            if (ttsReady) {
                speakPending()
            }
        }
        return START_STICKY
    }

    override fun onInit(status: Int) {
        if (status == TextToSpeech.SUCCESS) {
            ttsReady = true
            tts?.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
                override fun onStart(utteranceId: String?) {}

                override fun onDone(utteranceId: String?) {
                    stopIfContinuousScheduleDisabled()
                }

                @Deprecated("Deprecated in Java")
                override fun onError(utteranceId: String?) {
                    stopIfContinuousScheduleDisabled()
                }
            })
            speakPending()
        }
    }

    private fun stopIfContinuousScheduleDisabled() {
        val prefs = getSharedPreferences(TalkingClockAlarmReceiver.PREFS_NAME, Context.MODE_PRIVATE)
        val continuousEnabled = prefs.getBoolean(TalkingClockAlarmReceiver.KEY_ENABLED, false)
        if (!continuousEnabled) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                stopForeground(STOP_FOREGROUND_REMOVE)
            } else {
                @Suppress("DEPRECATION")
                stopForeground(true)
            }
            stopSelf()
        }
    }

    private fun speakPending() {
        val phrase = pendingPhrase ?: return
        val engine = tts ?: return
        engine.language = pendingLocale
        engine.setSpeechRate(0.95f)
        engine.speak(phrase, TextToSpeech.QUEUE_FLUSH, null, "talktime_bg_utterance")
        pendingPhrase = null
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

    private fun buildForegroundNotification(intervalMinutes: Int): Notification {
        val openAppIntent = Intent(this, MainActivity::class.java)
        val pendingOpen = PendingIntent.getActivity(
            this,
            0,
            openAppIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("TalkTime Talking Clock Active")
            .setContentText("Announcing time automatically every $intervalMinutes min")
            .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
            .setOngoing(true)
            .setContentIntent(pendingOpen)
            .build()
    }

    private fun ensureNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "TalkTime Talking Clock Service",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Keeps automatic spoken time announcements active in the background"
            }
            val manager = getSystemService(NotificationManager::class.java)
            manager.createNotificationChannel(channel)
        }
    }

    override fun onDestroy() {
        tts?.stop()
        tts?.shutdown()
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    companion object {
        const val ACTION_SPEAK_NOW = "com.talktime.talktime.ACTION_SPEAK_NOW"
        private const val CHANNEL_ID = "talktime_foreground_clock_channel"
        private const val NOTIFICATION_ID = 7071
    }
}