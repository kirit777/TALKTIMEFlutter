package com.talktime.talktime

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.os.Bundle

class TalkTimeSmallWidgetProvider : AppWidgetProvider() {
    override fun onEnabled(context: Context) {
        WidgetMinuteTickReceiver.scheduleNextMinuteTick(context)
    }

    override fun onDisabled(context: Context) {
        if (!WidgetMinuteTickReceiver.hasActiveWidgets(context)) {
            WidgetMinuteTickReceiver.cancelNextMinuteTick(context)
        }
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            TalkTimeWidgetRenderer.updateWidget(
                context = context,
                appWidgetManager = appWidgetManager,
                appWidgetId = appWidgetId,
                layoutResId = R.layout.talktime_widget_small,
                size = TalkTimeWidgetRenderer.WidgetSize.SMALL,
                options = appWidgetManager.getAppWidgetOptions(appWidgetId)
            )
        }
        WidgetMinuteTickReceiver.scheduleNextMinuteTick(context)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle
    ) {
        TalkTimeWidgetRenderer.updateWidget(
            context = context,
            appWidgetManager = appWidgetManager,
            appWidgetId = appWidgetId,
            layoutResId = R.layout.talktime_widget_small,
            size = TalkTimeWidgetRenderer.WidgetSize.SMALL,
            options = newOptions
        )
    }
}