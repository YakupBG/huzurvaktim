package com.huzurvaktim.ezanvakitleri

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale

object AlarmScheduler {

    data class AlarmDefinition(
        val alarmKey: String,          // Örn: "imsak", "imsak_hatirlatma", "sahur", "israk"
        val enabledPrefKey: String,    // Örn: "pref_imsak_ezan", "pref_imsak_hatirlatma", "pref_sahur_hatirlatma"
        val title: String,             // Bildirim başlığı
        val baseTimeKey: String,       // Hangi vakit baz alınacak ("imsak", "gunes", "ogle", "ikindi", "aksam", "yatsi")
        val defaultOffsetMinutes: Int, // Varsayılan dakika farkı (negatif = önce, pozitif = sonra)
        val allowAfterTiming: Boolean = false, // İşrak (+45) ve Evvabin (+10) gibi vakitten sonra olanlar
        val defaultDays: String = "Her gün",
        val defaultEnabled: Boolean = false,
        val defaultTimingStr: String? = null,
        val customBody: String? = null
    )

    private val allAlarms = listOf(
        // 1. BÖLÜM: 6 Vakit Ezan & Akıllı Saat Bildirimi (Varsayılan olarak hepsi AÇIK: defaultEnabled = true)
        AlarmDefinition(
            alarmKey = "imsak",
            enabledPrefKey = "pref_imsak_ezan",
            title = "İmsak (Sabah Namazı) Vakti",
            baseTimeKey = "imsak",
            defaultOffsetMinutes = 0,
            defaultEnabled = true,
            customBody = "İmsak ve Sabah namazı vakti girdi. Haydi namaza, haydi kurtuluşa!"
        ),
        AlarmDefinition(
            alarmKey = "gunes",
            enabledPrefKey = "pref_gunes_alarm",
            title = "Güneş Doğuş Vakti",
            baseTimeKey = "gunes",
            defaultOffsetMinutes = 0,
            defaultEnabled = true,
            customBody = "Güneş doğuş vakti girdi (Sabah namazı vakti çıktı, kerahat vakti başladı)."
        ),
        AlarmDefinition(
            alarmKey = "ogle",
            enabledPrefKey = "pref_ogle_ezan",
            title = "Öğle Namazı Vakti",
            baseTimeKey = "ogle",
            defaultOffsetMinutes = 0,
            defaultEnabled = true,
            customBody = "Öğle namazı vakti girdi. Haydi namaza, haydi kurtuluşa!"
        ),
        AlarmDefinition(
            alarmKey = "ikindi",
            enabledPrefKey = "pref_ikindi_ezan",
            title = "İkindi Namazı Vakti",
            baseTimeKey = "ikindi",
            defaultOffsetMinutes = 0,
            defaultEnabled = true,
            customBody = "İkindi namazı vakti girdi. Haydi namaza, haydi kurtuluşa!"
        ),
        AlarmDefinition(
            alarmKey = "aksam",
            enabledPrefKey = "pref_aksam_ezan",
            title = "Akşam Namazı Vakti",
            baseTimeKey = "aksam",
            defaultOffsetMinutes = 0,
            defaultEnabled = true,
            customBody = "Akşam namazı vakti girdi. Haydi namaza, haydi kurtuluşa!"
        ),
        AlarmDefinition(
            alarmKey = "yatsi",
            enabledPrefKey = "pref_yatsi_ezan",
            title = "Yatsı Namazı Vakti",
            baseTimeKey = "yatsi",
            defaultOffsetMinutes = 0,
            defaultEnabled = true,
            customBody = "Yatsı namazı vakti girdi. Haydi namaza, haydi kurtuluşa!"
        ),

        // 2. BÖLÜM: 6 Vakit Çıkmadan Hatırlatmalar (Bir sonraki vakit girmeden önce uyarır)
        AlarmDefinition("imsak_hatirlatma", "pref_imsak_hatirlatma", "Sabah Namazı Vakti Çıkmadan", "gunes", -30),
        AlarmDefinition("gunes_hatirlatma", "pref_gunes_hatirlatma", "Kerahat Vakti Çıkışı", "gunes", 30, allowAfterTiming = true),
        AlarmDefinition("ogle_hatirlatma", "pref_ogle_hatirlatma", "Öğle Vakti Çıkmadan", "ikindi", -30),
        AlarmDefinition("ikindi_hatirlatma", "pref_ikindi_hatirlatma", "İkindi Vakti Çıkmadan", "aksam", -30),
        AlarmDefinition("aksam_hatirlatma", "pref_aksam_hatirlatma", "Akşam Vakti Çıkmadan", "yatsi", -30),
        AlarmDefinition("yatsi_hatirlatma", "pref_yatsi_hatirlatma", "Yatsı Vakti Çıkmadan", "imsak", -45),

        // 3. BÖLÜM: 5 Diğer Hatırlatma (Sahur, Cuma, Nafile Namazlar)
        AlarmDefinition("sahur", "pref_sahur_hatirlatma", "Sahur Vakti Hatırlatması", "imsak", -90),
        AlarmDefinition("cuma", "pref_cuma_hatirlatma", "Cuma Namazı Hatırlatması", "ogle", -30, defaultDays = "Sadece Cuma"),
        AlarmDefinition("teheccud", "pref_teheccud_alarm", "Teheccüd Namazı Vakti", "imsak", -45),
        AlarmDefinition(
            alarmKey = "israk",
            enabledPrefKey = "pref_israk_alarm",
            title = "☀️ Kuşluk (Duhâ) Namazı Vakti",
            baseTimeKey = "gunes",
            defaultOffsetMinutes = 45,
            allowAfterTiming = true,
            defaultEnabled = true,
            defaultTimingStr = "Saat 10:00",
            customBody = "Saat 10:00 — Kuşluk (Duhâ) namazı vakti. \"Kuşluk vaktinde kılınan iki rekât namaz, vücuttaki her eklem için sadaka yerine geçer.\" (Müslim)"
        ),
        AlarmDefinition("evvabin", "pref_evvabin_alarm", "Evvâbîn Namazı Vakti", "aksam", 10, allowAfterTiming = true)
    )

    fun scheduleAlarms(context: Context) {
        val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        // Eski kurulumda kapalı kalmış olan 6 namaz vakti ve kuşluk bildirimini otomatik aktif et
        if (!prefs.getBoolean("flutter.pref_vakitler_watch_auto_enabled_v2", false)) {
            prefs.edit().apply {
                putBoolean("flutter.pref_imsak_ezan", true)
                putBoolean("flutter.pref_gunes_alarm", true)
                putBoolean("flutter.pref_ogle_ezan", true)
                putBoolean("flutter.pref_ikindi_ezan", true)
                putBoolean("flutter.pref_aksam_ezan", true)
                putBoolean("flutter.pref_yatsi_ezan", true)
                putBoolean("flutter.pref_israk_alarm", true)
                putBoolean("flutter.pref_vakitler_watch_auto_enabled_v2", true)
            }.apply()
        }

        // Gece 00:00 geçildiyse yeni günün vakitlerini devret
        WidgetCore.checkAndRolloverDay(context, prefs)

        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager

        for (def in allAlarms) {
            val isEnabled = prefs.getBoolean("flutter.${def.enabledPrefKey}", def.defaultEnabled)
            val timeStr = WidgetThemeHelper.getPrefString(context, prefs, def.baseTimeKey, "07:00")
            val timingStr = prefs.getString("flutter.pref_${def.alarmKey}_timing", def.defaultTimingStr) ?: def.defaultTimingStr
            val daysStr = prefs.getString("flutter.pref_${def.alarmKey}_days", def.defaultDays) ?: def.defaultDays

            val requestCode = 10000 + def.alarmKey.hashCode()

            val intent = Intent(context, AlarmReceiver::class.java).apply {
                val displayTime = if (timingStr != null && timingStr.contains("Saat", ignoreCase = true)) {
                    timingStr.replace("Saat", "").trim()
                } else {
                    timeStr.trim().take(5)
                }
                putExtra("prayerName", def.title)
                putExtra("prayerTime", displayTime)
                putExtra("prefKey", "pref_${def.alarmKey}")
                putExtra("alarmKey", def.alarmKey)
                if (def.customBody != null) {
                    putExtra("customBody", def.customBody)
                }
            }
            val pendingIntent = PendingIntent.getBroadcast(
                context,
                requestCode,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            // Önce mevcut alarmı iptal et
            alarmManager.cancel(pendingIntent)

            if (isEnabled && timeStr.isNotEmpty() && timeStr.contains(":")) {
                val epochMillis = calculateAlarmEpoch(
                    timeStr = timeStr,
                    timingStr = timingStr,
                    defaultOffsetMinutes = def.defaultOffsetMinutes,
                    allowAfterTiming = def.allowAfterTiming,
                    daysStr = daysStr
                )
                if (epochMillis > System.currentTimeMillis()) {
                    scheduleExactAlarm(context, alarmManager, epochMillis, pendingIntent)
                }
            }
        }
    }

    private fun scheduleExactAlarm(
        context: Context,
        alarmManager: AlarmManager,
        epochMillis: Long,
        pendingIntent: PendingIntent
    ) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                val showIntent = PendingIntent.getActivity(
                    context,
                    200,
                    Intent(context, MainActivity::class.java),
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                val info = AlarmManager.AlarmClockInfo(epochMillis, showIntent)
                alarmManager.setAlarmClock(info, pendingIntent)
                return
            }
        } catch (e: SecurityException) {
            // setAlarmClock izni kısıtlıysa aşağıdaki fallback'e geç
        } catch (e: Exception) {
            e.printStackTrace()
        }

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                if (alarmManager.canScheduleExactAlarms()) {
                    alarmManager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, epochMillis, pendingIntent)
                } else {
                    alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, epochMillis, pendingIntent)
                }
            } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                alarmManager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, epochMillis, pendingIntent)
            } else {
                alarmManager.setExact(AlarmManager.RTC_WAKEUP, epochMillis, pendingIntent)
            }
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    private fun calculateAlarmEpoch(
        timeStr: String,
        timingStr: String?,
        defaultOffsetMinutes: Int,
        allowAfterTiming: Boolean,
        daysStr: String
    ): Long {
        try {
            // Sabit saat seçilmişse (örn: "Saat 10:00", "Saat 09:30", "Saat 10:30") doğrudan o saati kur
            val fixedTimeRegex = Regex("(\\d{1,2})[:.](\\d{2})")
            val fixedMatch = if (timingStr != null && timingStr.contains("Saat", ignoreCase = true)) {
                fixedTimeRegex.find(timingStr)
            } else null

            val resultCal = Calendar.getInstance()
            if (fixedMatch != null) {
                val fixedHour = fixedMatch.groupValues[1].toIntOrNull() ?: 10
                val fixedMin = fixedMatch.groupValues[2].toIntOrNull() ?: 0
                resultCal.apply {
                    set(Calendar.HOUR_OF_DAY, fixedHour)
                    set(Calendar.MINUTE, fixedMin)
                    set(Calendar.SECOND, 0)
                    set(Calendar.MILLISECOND, 0)
                }
            } else {
                val cleanTime = timeStr.trim().take(5)
                val format = SimpleDateFormat("HH:mm", Locale.getDefault())
                val parsed = format.parse(cleanTime) ?: return 0L
                val timeCal = Calendar.getInstance().apply { time = parsed }

                val offsetMinutes = resolveOffsetMinutes(timingStr, defaultOffsetMinutes, allowAfterTiming)

                resultCal.apply {
                    set(Calendar.HOUR_OF_DAY, timeCal.get(Calendar.HOUR_OF_DAY))
                    set(Calendar.MINUTE, timeCal.get(Calendar.MINUTE))
                    set(Calendar.SECOND, 0)
                    set(Calendar.MILLISECOND, 0)
                    add(Calendar.MINUTE, offsetMinutes)
                }
            }

            val now = System.currentTimeMillis()
            // Zaman geçmişse veya seçili gün kuralına (Cuma, Hafta içi, Hafta sonu) uymuyorsa
            // uygun olan ilk güne kadar (en fazla 8 gün) ileri sar
            for (step in 0..7) {
                if (resultCal.timeInMillis > now + 2000L && matchesDayFilter(resultCal, daysStr)) {
                    return resultCal.timeInMillis
                }
                resultCal.add(Calendar.DAY_OF_YEAR, 1)
            }

            return resultCal.timeInMillis
        } catch (e: Exception) {
            return 0L
        }
    }

    private fun resolveOffsetMinutes(
        timingStr: String?,
        defaultOffsetMinutes: Int,
        allowAfterTiming: Boolean
    ): Int {
        if (timingStr.isNullOrEmpty()) return defaultOffsetMinutes

        val numberRegex = Regex("(\\d+)")
        val matchedNum = numberRegex.find(timingStr)?.groupValues?.get(1)?.toIntOrNull()

        return when {
            timingStr.contains("sonra", ignoreCase = true) && matchedNum != null -> matchedNum
            timingStr.contains("önce", ignoreCase = true) && matchedNum != null -> -matchedNum
            timingStr.contains("kala", ignoreCase = true) && matchedNum != null -> -matchedNum
            timingStr.contains("Vaktinde", ignoreCase = true) -> if (allowAfterTiming) defaultOffsetMinutes else 0
            matchedNum != null && matchedNum > 0 -> if (allowAfterTiming) matchedNum else -matchedNum
            else -> defaultOffsetMinutes
        }
    }

    private fun matchesDayFilter(cal: Calendar, daysStr: String): Boolean {
        val dow = cal.get(Calendar.DAY_OF_WEEK) // Sunday = 1 .. Saturday = 7
        return when {
            daysStr.contains("Cuma", ignoreCase = true) -> dow == Calendar.FRIDAY
            daysStr.contains("Hafta sonu", ignoreCase = true) -> dow == Calendar.SATURDAY || dow == Calendar.SUNDAY
            daysStr.contains("Hafta içi", ignoreCase = true) -> dow in Calendar.MONDAY..Calendar.FRIDAY
            else -> true // "Her gün"
        }
    }
}
