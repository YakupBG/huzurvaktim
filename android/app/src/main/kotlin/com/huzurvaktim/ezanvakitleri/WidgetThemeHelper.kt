package com.huzurvaktim.ezanvakitleri

import android.content.Context
import android.content.SharedPreferences
import android.graphics.Color

object WidgetThemeHelper {

    fun getPrefString(context: Context, widgetData: SharedPreferences, key: String, fallback: String): String {
        // 1. HomeWidgetPreferences (HomeWidget plugin default store)
        val homePrefs = context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
        val vHome = homePrefs.getString(key, homePrefs.getString("flutter.$key", null))
        if (!vHome.isNullOrEmpty()) return vHome

        // 2. FlutterSharedPreferences (Flutter SharedPreferences plugin store)
        val flutterPrefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val vFlutter = flutterPrefs.getString("flutter.$key", flutterPrefs.getString(key, null))
        if (!vFlutter.isNullOrEmpty()) return vFlutter

        // 3. Passed widgetData parameter
        val vWidget = widgetData.getString(key, widgetData.getString("flutter.$key", null))
        if (!vWidget.isNullOrEmpty()) return vWidget

        return fallback
    }

    fun getPrefLong(context: Context, widgetData: SharedPreferences, key: String, fallback: Long): Long {
        val homePrefs = context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
        if (homePrefs.contains(key)) return homePrefs.getLong(key, fallback)
        if (homePrefs.contains("flutter.$key")) return homePrefs.getLong("flutter.$key", fallback)

        val flutterPrefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        if (flutterPrefs.contains("flutter.$key")) return flutterPrefs.getLong("flutter.$key", fallback)
        if (flutterPrefs.contains(key)) return flutterPrefs.getLong(key, fallback)

        if (widgetData.contains(key)) return widgetData.getLong(key, fallback)
        if (widgetData.contains("flutter.$key")) return widgetData.getLong("flutter.$key", fallback)

        return fallback
    }

    fun parseColorSafely(colorHex: String, fallbackColorHex: String): Int {
        return try {
            Color.parseColor(colorHex)
        } catch (e: Exception) {
            try {
                Color.parseColor(fallbackColorHex)
            } catch (e2: Exception) {
                Color.parseColor("#10B981")
            }
        }
    }
}
