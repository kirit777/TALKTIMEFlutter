package com.talktime.talktime

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context

class TalkTimeMediumWidgetProvider : AppWidgetProvider() {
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
                layoutResId = R.layout.talktime_widget_medium,
                size = TalkTimeWidgetRenderer.WidgetSize.MEDIUM
            )
        }
    }
}