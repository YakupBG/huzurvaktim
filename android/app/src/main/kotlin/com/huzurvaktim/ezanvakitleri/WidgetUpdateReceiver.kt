package com.huzurvaktim.ezanvakitleri

import android.appwidget.AppWidgetManager
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent

class WidgetUpdateReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val widgetData = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val appWidgetManager = AppWidgetManager.getInstance(context)

        val combinedIds = appWidgetManager.getAppWidgetIds(ComponentName(context, CombinedWidgetProvider::class.java))
        val prayerIds = appWidgetManager.getAppWidgetIds(ComponentName(context, PrayerWidgetProvider::class.java))
        val nextIds = appWidgetManager.getAppWidgetIds(ComponentName(context, NextPrayerWidgetProvider::class.java))

        val model = WidgetCore.loadData(context, widgetData)
        AlarmScheduler.scheduleAlarms(context)
        
        for (id in combinedIds) { WidgetCore.renderCombined(context, appWidgetManager, id, model) }
        for (id in prayerIds) { WidgetCore.renderPrayer(context, appWidgetManager, id, model) }
        for (id in nextIds) { WidgetCore.renderNextPrayer(context, appWidgetManager, id, model) }
    }
}
