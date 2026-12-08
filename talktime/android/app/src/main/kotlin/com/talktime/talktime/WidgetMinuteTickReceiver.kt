package com.talktime.talktime

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import java.util.Calendar

/**
 * Keeps placed Android Home Screen widgets updated at every minute boundary
 * while at least one TalkTime widget is active on the launcher.
 */
class WidgetMinuteTickReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (!hasActiveWidgets(context)) {
            cancelNextMinuteTick(context)
            return
        }
        TalkTimeWidgetRenderer.updateAllWidgets(context)
        scheduleNextMinuteTick(context)
    }

    companion object {
        private const val REQUEST_CODE = 8081

        fun hasActiveWidgets(context: Context): Boolean {
            val manager = AppWidgetManager.getInstance(context)
            val small = manager.getAppWidgetIds(ComponentName(context, TalkTimeSmallWidgetProvider::class.java))
            val medium = manager.getAppWidgetIds(ComponentName(context, TalkTimeMediumWidgetProvider::class.java))
            val large = manager.getAppWidgetIds(ComponentName(context, TalkTimeLargeWidgetProvider::class.java))
            return small.isNotEmpty() || medium.isNotEmpty() || large.isNotEmpty()
        }

        fun scheduleNextMinuteTick(context: Context) {
            if (!hasActiveWidgets(context)) return
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val nextMinute = Calendar.getInstance().apply {
                add(Calendar.MINUTE, 1)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 50)
            }.timeInMillis

            val intent = Intent(context, WidgetMinuteTickReceiver::class.java)
            val pendingIntent = PendingIntent.getBroadcast(
                context,
                REQUEST_CODE,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && !alarmManager.canScheduleExactAlarms()) {
                    alarmManager.setAndAllowWhileIdle(AlarmManager.RTC, nextMinute, pendingIntent)
                } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    alarmManager.setExactAndAllowWhileIdle(AlarmManager.RTC, nextMinute, pendingIntent)
                } else {
                    alarmManager.setExact(AlarmManager.RTC, nextMinute, pendingIntent)
                }
            } catch (_: SecurityException) {
                alarmManager.setAndAllowWhileIdle(AlarmManager.RTC, nextMinute, pendingIntent)
            }
        }

        fun cancelNextMinuteTick(context: Context) {
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val intent = Intent(context, WidgetMinuteTickReceiver::class.java)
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