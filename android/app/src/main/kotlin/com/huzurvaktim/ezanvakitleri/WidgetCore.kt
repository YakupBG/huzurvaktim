package com.huzurvaktim.ezanvakitleri

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Color
import android.os.Build
import android.os.SystemClock
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import org.json.JSONArray
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale

object WidgetCore {

    data class WidgetDataModel(
        val city: String,
        val date: String,
        val hijriDate: String,
        val imsak: String,
        val gunes: String,
        val ogle: String,
        val ikindi: String,
        val aksam: String,
        val yatsi: String,
        val nextPrayerName: String,
        val nextPrayerTime: String,
        val nextPrayerRemaining: String,
        val nextPrayerTargetEpochMillis: Long,
        val dailyTitle: String,
        val dailyContent: String,
        val dailySource: String,
        val themeCardBg: String?,
        val themeAccent: String,
        val themeTextColor: String,
        val themeSubtitleColor: String,
        val themeOnPrimary: String,
        val isLight: Boolean
    )

    fun resolveDailyContent(context: Context, widgetData: SharedPreferences): Triple<String, String, String> {
        val cal = Calendar.getInstance()
        val hour = cal.get(Calendar.HOUR_OF_DAY)

        // 1. Öncelik: 31 günlük tam havuz (Uygulama açılmasa bile her gün otomatik yeni içerik seçer)
        val poolJson = WidgetThemeHelper.getPrefString(context, widgetData, "daily_pool_json", "")
        if (poolJson.isNotEmpty()) {
            try {
                val poolArray = JSONArray(poolJson)
                if (poolArray.length() > 0) {
                    val dayOfYear = (cal.get(Calendar.DAY_OF_YEAR) - 1).coerceAtLeast(0)
                    val dayIndex = dayOfYear % poolArray.length()
                    val dayObj = poolArray.getJSONObject(dayIndex)

                    val dayItems = mutableListOf<Triple<String, String, String>>()
                    val hadith = dayObj.optString("hadith", "")
                    val hadithSrc = dayObj.optString("hadithSource", "")
                    if (hadith.isNotEmpty()) {
                        dayItems.add(Triple("✨ Günün Hadisi", hadith, if (hadithSrc.isNotEmpty()) "— $hadithSrc" else ""))
                    }
                    val verse = dayObj.optString("verse", "")
                    val verseSrc = dayObj.optString("verseSource", "")
                    if (verse.isNotEmpty()) {
                        dayItems.add(Triple("📖 Günün Ayeti", verse, if (verseSrc.isNotEmpty()) "— $verseSrc" else ""))
                    }
                    val pray = dayObj.optString("pray", "")
                    val praySrc = dayObj.optString("praySource", "")
                    if (pray.isNotEmpty()) {
                        dayItems.add(Triple("🤲 Günün Duası", pray, if (praySrc.isNotEmpty()) "— $praySrc" else ""))
                    }
                    val risale = dayObj.optString("risaleAphorism", "")
                    val risaleSrc = dayObj.optString("risaleSource", "")
                    if (risale.isNotEmpty()) {
                        dayItems.add(Triple("💡 Günün Sözü", risale, if (risaleSrc.isNotEmpty()) "— $risaleSrc" else ""))
                    }

                    if (dayItems.isNotEmpty()) {
                        val slotIndex = (hour / 2) % dayItems.size
                        return dayItems[slotIndex]
                    }
                }
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }

        // 2. Yedek: O güne ait 4'lü liste
        val itemsJson = WidgetThemeHelper.getPrefString(context, widgetData, "daily_items_json", "")
        if (itemsJson.isNotEmpty()) {
            try {
                val jsonArray = JSONArray(itemsJson)
                if (jsonArray.length() > 0) {
                    val slotIndex = (hour / 2) % jsonArray.length()
                    val obj = jsonArray.getJSONObject(slotIndex)
                    val title = obj.optString("title", "✨ Günün Hadisi")
                    val content = obj.optString("content", "")
                    val source = obj.optString("source", "")
                    if (content.isNotEmpty()) {
                        return Triple(title, content, source)
                    }
                }
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }

        val savedTitle = WidgetThemeHelper.getPrefString(context, widgetData, "daily_title", "")
        val savedContent = WidgetThemeHelper.getPrefString(context, widgetData, "daily_content", "")
        val savedSource = WidgetThemeHelper.getPrefString(context, widgetData, "daily_source", "")

        if (savedContent.isNotEmpty() && savedTitle.isNotEmpty()) {
            return Triple(savedTitle, savedContent, savedSource)
        }

        // Varsayılan havuz (2 saatlik periyotlarla sırayla dönüşür)
        val defaultList = listOf(
            Triple("✨ Günün Hadisi", "Doğruluktan ayrılmayınız. Çünkü doğruluk iyiliğe, iyilik de cennete götürür.", "— Buhârî, Edeb, 69"),
            Triple("📖 Günün Ayeti", "Şüphesiz güçlükle beraber bir kolaylık vardır.", "— İnşirâh Suresi, 5. Ayet"),
            Triple("🤲 Günün Duası", "Allah'ım! Sen affedicisin, affetmeyi seversin, beni de affet.", "— Tirmizî, Deavât, 84"),
            Triple("💡 Günün Sözü", "Güzel gören güzel düşünür, güzel düşünen hayatından lezzet alır.", "— Risale-i Nur, Mektubat")
        )
        val defaultSlot = (hour / 2) % defaultList.size
        return defaultList[defaultSlot]
    }

    /**
     * Gece 00:00 geçildiğinde veya gün değiştiğinde widget hafızasındaki vakitleri yeni güne devreder.
     */
    fun checkAndRolloverDay(context: Context, widgetData: SharedPreferences) {
        try {
            val todayFormat = SimpleDateFormat("yyyy-MM-dd", Locale.getDefault())
            val todayStr = todayFormat.format(Date())
            val savedDateStr = WidgetThemeHelper.getPrefString(context, widgetData, "saved_date_str", "")

            if (savedDateStr.isNotEmpty() && savedDateStr != todayStr) {
                val homePrefs = context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
                val flutterPrefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)

                // 1. Çoklu gün listesi kontrolü (prayer_days_json)
                val daysJsonStr = WidgetThemeHelper.getPrefString(context, widgetData, "prayer_days_json", "")
                var found = false

                val ddmmyyyyFormat = SimpleDateFormat("dd.MM.yyyy", Locale.getDefault())
                val todayDdmmyyyy = ddmmyyyyFormat.format(Date())

                if (daysJsonStr.isNotEmpty()) {
                    try {
                        val arr = JSONArray(daysJsonStr)
                        for (i in 0 until arr.length()) {
                            val obj = arr.getJSONObject(i)
                            val kisa = obj.optString("MiladiTarihKisa", "")
                            val kisaIso = obj.optString("MiladiTarihKisaIso8601", "")
                            val greg = obj.optString("gregorianDateShort", "")
                            if (kisa == todayDdmmyyyy || kisaIso == todayDdmmyyyy || greg == todayDdmmyyyy) {
                                val imsak = obj.optString("Imsak", obj.optString("fajr", ""))
                                val gunes = obj.optString("Gunes", obj.optString("sunrise", ""))
                                val ogle = obj.optString("Ogle", obj.optString("dhuhr", ""))
                                val ikindi = obj.optString("Ikindi", obj.optString("asr", ""))
                                val aksam = obj.optString("Aksam", obj.optString("maghrib", ""))
                                val yatsi = obj.optString("Yatsi", obj.optString("isha", ""))
                                val hijri = obj.optString("HicriTarihUzun", obj.optString("hijriDateLong", ""))

                                if (imsak.isNotEmpty() && ogle.isNotEmpty()) {
                                    val monthNames = arrayOf("", "Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran", "Temmuz", "Ağustos", "Eylül", "Ekim", "Kasım", "Aralık")
                                    val cal = Calendar.getInstance()
                                    val trDate = "${cal.get(Calendar.DAY_OF_MONTH)} ${monthNames[cal.get(Calendar.MONTH) + 1]}"
                                    val fullDate = if (hijri.isNotEmpty()) "$trDate - $hijri" else trDate

                                    val editorHome = homePrefs.edit()
                                    val editorFlutter = flutterPrefs.edit()

                                    fun saveBoth(k: String, v: String) {
                                        editorHome.putString(k, v)
                                        editorFlutter.putString("flutter.$k", v)
                                    }

                                    saveBoth("saved_date_str", todayStr)
                                    saveBoth("imsak", imsak)
                                    saveBoth("gunes", gunes)
                                    saveBoth("ogle", ogle)
                                    saveBoth("ikindi", ikindi)
                                    saveBoth("aksam", aksam)
                                    saveBoth("yatsi", yatsi)
                                    saveBoth("date", "Bugünün Vakitleri")
                                    saveBoth("hijri_date", fullDate)

                                    editorHome.apply()
                                    editorFlutter.apply()
                                    found = true
                                    break
                                }
                            }
                        }
                    } catch (e: Exception) {
                        e.printStackTrace()
                    }
                }

                // 2. Çoklu gün listesi yoksa yedek tomorrow_* alanlarını bugüne devret
                if (!found) {
                    val tomImsak = WidgetThemeHelper.getPrefString(context, widgetData, "tomorrow_imsak", "")
                    if (tomImsak.isNotEmpty()) {
                        val editorHome = homePrefs.edit()
                        val editorFlutter = flutterPrefs.edit()

                        fun saveBoth(k: String, v: String) {
                            editorHome.putString(k, v)
                            editorFlutter.putString("flutter.$k", v)
                        }

                        saveBoth("saved_date_str", todayStr)
                        saveBoth("imsak", tomImsak)
                        saveBoth("gunes", WidgetThemeHelper.getPrefString(context, widgetData, "tomorrow_gunes", ""))
                        saveBoth("ogle", WidgetThemeHelper.getPrefString(context, widgetData, "tomorrow_ogle", ""))
                        saveBoth("ikindi", WidgetThemeHelper.getPrefString(context, widgetData, "tomorrow_ikindi", ""))
                        saveBoth("aksam", WidgetThemeHelper.getPrefString(context, widgetData, "tomorrow_aksam", ""))
                        saveBoth("yatsi", WidgetThemeHelper.getPrefString(context, widgetData, "tomorrow_yatsi", ""))
                        saveBoth("hijri_date", WidgetThemeHelper.getPrefString(context, widgetData, "tomorrow_hijri_date", ""))
                        saveBoth("date", "Bugünün Vakitleri")

                        editorHome.apply()
                        editorFlutter.apply()
                    }
                }
            }
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    fun loadData(context: Context, widgetData: SharedPreferences): WidgetDataModel {
        // Gece 00:00 geçildiyse önce yeni günün vakitlerini aktar
        checkAndRolloverDay(context, widgetData)

        val isLightStr = WidgetThemeHelper.getPrefString(context, widgetData, "theme_is_light", "true")
        val isLight = isLightStr == "true"

        val defaultText = if (isLight) "#0F172A" else "#F8FAFC"
        val defaultSub = if (isLight) "#334155" else "#CBD5E1"

        val themeBg = WidgetThemeHelper.getPrefString(context, widgetData, "theme_card_bg", "")
        val themeAccent = WidgetThemeHelper.getPrefString(context, widgetData, "theme_primary_accent", "#EC4899")
        val themeTextColor = WidgetThemeHelper.getPrefString(context, widgetData, "theme_text_color", defaultText)
        val themeSubtitleColor = WidgetThemeHelper.getPrefString(context, widgetData, "theme_subtitle_color", defaultSub)
        val themeOnPrimary = WidgetThemeHelper.getPrefString(context, widgetData, "theme_on_primary", "#FFFFFF")

        val (dailyTitle, dailyContent, dailySource) = resolveDailyContent(context, widgetData)

        return WidgetDataModel(
            city = WidgetThemeHelper.getPrefString(context, widgetData, "city", "Konya - Selçuklu"),
            date = WidgetThemeHelper.getPrefString(context, widgetData, "date", "Bugünün Vakitleri"),
            hijriDate = WidgetThemeHelper.getPrefString(context, widgetData, "hijri_date", "3 Ağustos - 17 Safer 1448"),
            imsak = WidgetThemeHelper.getPrefString(context, widgetData, "imsak", "04:12"),
            gunes = WidgetThemeHelper.getPrefString(context, widgetData, "gunes", "05:48"),
            ogle = WidgetThemeHelper.getPrefString(context, widgetData, "ogle", "13:01"),
            ikindi = WidgetThemeHelper.getPrefString(context, widgetData, "ikindi", "16:50"),
            aksam = WidgetThemeHelper.getPrefString(context, widgetData, "aksam", "20:05"),
            yatsi = WidgetThemeHelper.getPrefString(context, widgetData, "yatsi", "21:34"),
            nextPrayerName = WidgetThemeHelper.getPrefString(context, widgetData, "next_prayer_name", "İmsak"),
            nextPrayerTime = WidgetThemeHelper.getPrefString(context, widgetData, "next_prayer_time", "04:12"),
            nextPrayerRemaining = WidgetThemeHelper.getPrefString(context, widgetData, "next_prayer_remaining", "5:20"),
            nextPrayerTargetEpochMillis = WidgetThemeHelper.getPrefLong(context, widgetData, "next_prayer_target_epoch", 0L),
            dailyTitle = dailyTitle,
            dailyContent = dailyContent,
            dailySource = dailySource,
            themeCardBg = if (themeBg.isNotEmpty()) themeBg else null,
            themeAccent = themeAccent,
            themeTextColor = themeTextColor,
            themeSubtitleColor = themeSubtitleColor,
            themeOnPrimary = themeOnPrimary,
            isLight = isLight
        )
    }

    fun parseColor(hex: String, fallbackHex: String): Int {
        return try {
            Color.parseColor(hex)
        } catch (e: Exception) {
            try {
                Color.parseColor(fallbackHex)
            } catch (e2: Exception) {
                Color.parseColor("#EC4899")
            }
        }
    }

    fun recalculateNextPrayer(context: Context, data: WidgetDataModel): WidgetDataModel {
        val now = System.currentTimeMillis()
        if (data.nextPrayerTargetEpochMillis > now) {
            return data // Still valid
        }

        // Süre doldu, sonraki vakti yerel olarak hesapla
        val format = SimpleDateFormat("HH:mm", Locale.getDefault())
        fun getEpoch(timeStr: String, addDay: Boolean = false): Long {
            try {
                val parsed = format.parse(timeStr) ?: return 0L
                val timeCal = Calendar.getInstance()
                timeCal.time = parsed
                val resultCal = Calendar.getInstance()
                resultCal.set(Calendar.HOUR_OF_DAY, timeCal.get(Calendar.HOUR_OF_DAY))
                resultCal.set(Calendar.MINUTE, timeCal.get(Calendar.MINUTE))
                resultCal.set(Calendar.SECOND, 0)
                resultCal.set(Calendar.MILLISECOND, 0)
                if (addDay) resultCal.add(Calendar.DAY_OF_YEAR, 1)
                return resultCal.timeInMillis
            } catch (e: Exception) { return 0L }
        }

        val times = listOf(
            Pair("İmsak", getEpoch(data.imsak)),
            Pair("Güneş", getEpoch(data.gunes)),
            Pair("Öğle", getEpoch(data.ogle)),
            Pair("İkindi", getEpoch(data.ikindi)),
            Pair("Akşam", getEpoch(data.aksam)),
            Pair("Yatsı", getEpoch(data.yatsi)),
            Pair("İmsak", getEpoch(data.imsak, true))
        )

        for (t in times) {
            if (t.second > now) {
                val tStr = when(t.first) {
                    "İmsak" -> data.imsak
                    "Güneş" -> data.gunes
                    "Öğle" -> data.ogle
                    "İkindi" -> data.ikindi
                    "Akşam" -> data.aksam
                    "Yatsı" -> data.yatsi
                    else -> data.imsak
                }

                // Hem FlutterSharedPreferences hem HomeWidgetPreferences'a kaydet (Uyum için)
                val flutterPrefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
                flutterPrefs.edit().apply {
                    putString("flutter.next_prayer_name", t.first)
                    putString("flutter.next_prayer_time", tStr)
                    putLong("flutter.next_prayer_target_epoch", t.second)
                }.apply()

                val homePrefs = context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
                homePrefs.edit().apply {
                    putString("next_prayer_name", t.first)
                    putString("next_prayer_time", tStr)
                    putLong("next_prayer_target_epoch", t.second)
                }.apply()
                
                return data.copy(
                    nextPrayerName = t.first,
                    nextPrayerTime = tStr,
                    nextPrayerTargetEpochMillis = t.second
                )
            }
        }
        return data
    }

    fun scheduleNextUpdate(context: Context, epochMillis: Long) {
        try {
            val now = System.currentTimeMillis()

            // 1. 2 saatlik periyot için bir sonraki çift saat başını hesapla (örn: 00:00, 02:00, ..., 22:00)
            val cal = Calendar.getInstance()
            val currentHour = cal.get(Calendar.HOUR_OF_DAY)
            val next2Hour = ((currentHour / 2) + 1) * 2
            if (next2Hour >= 24) {
                cal.add(Calendar.DAY_OF_YEAR, 1)
                cal.set(Calendar.HOUR_OF_DAY, 0)
            } else {
                cal.set(Calendar.HOUR_OF_DAY, next2Hour)
            }
            cal.set(Calendar.MINUTE, 0)
            cal.set(Calendar.SECOND, 1)
            cal.set(Calendar.MILLISECOND, 0)
            val next2HourEpochMillis = cal.timeInMillis

            // 2. Gece yarısı geçişi için ertesi gün 00:00:01
            val midnightCal = Calendar.getInstance().apply {
                add(Calendar.DAY_OF_YEAR, 1)
                set(Calendar.HOUR_OF_DAY, 0)
                set(Calendar.MINUTE, 0)
                set(Calendar.SECOND, 1)
                set(Calendar.MILLISECOND, 0)
            }
            val midnightEpochMillis = midnightCal.timeInMillis

            // Hedef zaman: Namaz vakti değişimi (epochMillis + 1000L), 2 saatlik içerik veya gece yarısı (00:00:01)
            var targetTime = minOf(next2HourEpochMillis, midnightEpochMillis)
            if (epochMillis > now) {
                targetTime = minOf(targetTime, epochMillis + 1000L)
            }

            if (targetTime <= now) return

            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val intent = Intent(context, WidgetUpdateReceiver::class.java)
            val pendingIntent = PendingIntent.getBroadcast(
                context, 0, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            // Xiaomi (MIUI/HyperOS) ve modern Android'de Doze modunu ve pil kısıtlamalarını aşmak için setAlarmClock kullanılır
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                val showIntent = PendingIntent.getActivity(
                    context, 100,
                    Intent(context, MainActivity::class.java),
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                val alarmClockInfo = AlarmManager.AlarmClockInfo(targetTime, showIntent)
                alarmManager.setAlarmClock(alarmClockInfo, pendingIntent)
            } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                alarmManager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, targetTime, pendingIntent)
            } else {
                alarmManager.setExact(AlarmManager.RTC_WAKEUP, targetTime, pendingIntent)
            }

            // 3. Chronometer'ın MIUI/HyperOS gibi launcher'larda donmasını önlemek için
            // her dakikanın başında (uykudan uyandırmayan RTC ile) widget'ı tazele.
            scheduleMinuteKeepAlive(context, alarmManager, now)
        } catch (e: SecurityException) {
            try {
                val now = System.currentTimeMillis()
                val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
                val intent = Intent(context, WidgetUpdateReceiver::class.java)
                val pendingIntent = PendingIntent.getBroadcast(
                    context, 0, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                val fallbackTime = if (epochMillis > now) epochMillis + 1000L else now + 60_000L
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, fallbackTime, pendingIntent)
                } else {
                    alarmManager.set(AlarmManager.RTC_WAKEUP, fallbackTime, pendingIntent)
                }
                scheduleMinuteKeepAlive(context, alarmManager, now)
            } catch (e2: Exception) {
                e2.printStackTrace()
            }
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    private fun scheduleMinuteKeepAlive(context: Context, alarmManager: AlarmManager, nowMillis: Long) {
        try {
            val nextMinuteMillis = ((nowMillis / 60_000L) + 1L) * 60_000L + 500L
            val intent = Intent(context, WidgetUpdateReceiver::class.java)
            val minutePendingIntent = PendingIntent.getBroadcast(
                context, 1, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            // RTC (wakeup olmadan): Ekran kapalıyken pili tüketmez, ekran açılınca hemen tazeler
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && !alarmManager.canScheduleExactAlarms()) {
                alarmManager.set(AlarmManager.RTC, nextMinuteMillis, minutePendingIntent)
            } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.KITKAT) {
                alarmManager.setExact(AlarmManager.RTC, nextMinuteMillis, minutePendingIntent)
            } else {
                alarmManager.set(AlarmManager.RTC, nextMinuteMillis, minutePendingIntent)
            }
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    // -------------------------------------------------------------------
    // 1. prayer_widget — Ana 4x1 Vakitler Barı + Kalan Süre
    // -------------------------------------------------------------------
    fun renderPrayer(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        originalData: WidgetDataModel
    ) {
        val data = recalculateNextPrayer(context, originalData)
        scheduleNextUpdate(context, data.nextPrayerTargetEpochMillis)
        
        val accentColor = parseColor(data.themeAccent, "#EC4899")
        val textColor = if (data.isLight) Color.parseColor("#0F172A") else Color.parseColor("#F8FAFC")
        val subColor = if (data.isLight) Color.parseColor("#64748B") else Color.parseColor("#94A3B8")

        val views = RemoteViews(context.packageName, R.layout.prayer_widget)

        views.setTextColor(R.id.widget_city, accentColor)
        views.setTextViewText(R.id.widget_city, "📍 ${data.city}")

        views.setTextColor(R.id.widget_date, subColor)
        views.setTextViewText(R.id.widget_date, data.hijriDate)

        views.setTextColor(R.id.widget_timer_label, subColor)
        views.setTextViewText(R.id.widget_timer_label, "${data.nextPrayerName} Vaktine Kalan Süre: ")

        views.setTextColor(R.id.widget_timer_value, textColor)
        val nowPrayer = System.currentTimeMillis()
        if (data.nextPrayerTargetEpochMillis > nowPrayer) {
            val base = SystemClock.elapsedRealtime() + (data.nextPrayerTargetEpochMillis - nowPrayer)
            views.setChronometer(R.id.widget_timer_value, base, null, true)
        } else {
            views.setTextViewText(R.id.widget_timer_value, "00:00")
        }

        views.setTextViewText(R.id.widget_imsak_time, data.imsak)
        views.setTextViewText(R.id.widget_gunes_time, data.gunes)
        views.setTextViewText(R.id.widget_ogle_time, data.ogle)
        views.setTextViewText(R.id.widget_ikindi_time, data.ikindi)
        views.setTextViewText(R.id.widget_aksam_time, data.aksam)
        views.setTextViewText(R.id.widget_yatsi_time, data.yatsi)

        val pendingIntent = HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
        views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)

        val layoutMap = mapOf(
            "İmsak"  to (R.id.widget_imsak_bg  to Pair(R.id.widget_imsak_label,  R.id.widget_imsak_time)),
            "Güneş"  to (R.id.widget_gunes_bg  to Pair(R.id.widget_gunes_label,  R.id.widget_gunes_time)),
            "Öğle"   to (R.id.widget_ogle_bg   to Pair(R.id.widget_ogle_label,   R.id.widget_ogle_time)),
            "İkindi" to (R.id.widget_ikindi_bg to Pair(R.id.widget_ikindi_label, R.id.widget_ikindi_time)),
            "Akşam"  to (R.id.widget_aksam_bg  to Pair(R.id.widget_aksam_label,  R.id.widget_aksam_time)),
            "Yatsı"  to (R.id.widget_yatsi_bg  to Pair(R.id.widget_yatsi_label,  R.id.widget_yatsi_time))
        )

        for ((name, pair) in layoutMap) {
            val (bgId, labels) = pair
            val (labelId, timeId) = labels
            if (name.equals(data.nextPrayerName, ignoreCase = true)) {
                views.setInt(bgId, "setImageResource", R.drawable.active_prayer_bg)
                views.setInt(bgId, "setColorFilter", accentColor)
                views.setTextColor(labelId, Color.WHITE)
                views.setTextColor(timeId, Color.WHITE)
            } else {
                views.setInt(bgId, "setImageResource", R.drawable.inactive_prayer_bg)
                views.setInt(bgId, "setColorFilter", Color.TRANSPARENT)
                views.setTextColor(labelId, subColor)
                views.setTextColor(timeId, textColor)
            }
        }

        appWidgetManager.updateAppWidget(appWidgetId, views)
    }

    // -------------------------------------------------------------------
    // 2. combined_prayer_widget — 4x2 Hem Vakitler Hem Günün İçeriği
    // -------------------------------------------------------------------
    fun renderCombined(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        originalData: WidgetDataModel
    ) {
        val data = recalculateNextPrayer(context, originalData)
        scheduleNextUpdate(context, data.nextPrayerTargetEpochMillis)
        
        val accentColor = parseColor(data.themeAccent, "#EC4899")
        val textColor = if (data.isLight) Color.parseColor("#0F172A") else Color.parseColor("#F8FAFC")
        val subColor = if (data.isLight) Color.parseColor("#64748B") else Color.parseColor("#94A3B8")

        val views = RemoteViews(context.packageName, R.layout.combined_prayer_widget)
        
        // Kart arka planını ayarla (Yarı Saydam destekli)
        data.themeCardBg?.let { bg ->
            views.setInt(R.id.widget_root, "setBackgroundColor", parseColor(bg, "#FFFFFF"))
        }

        views.setTextColor(R.id.widget_city, accentColor)
        views.setTextViewText(R.id.widget_city, "📍 ${data.city}")

        views.setTextColor(R.id.widget_date, subColor)
        views.setTextViewText(R.id.widget_date, data.hijriDate)

        views.setTextColor(R.id.widget_timer_label, subColor)
        views.setTextViewText(R.id.widget_timer_label, "${data.nextPrayerName} Vaktine Kalan Süre: ")

        views.setTextColor(R.id.widget_timer_value, textColor)
        val nowCombined = System.currentTimeMillis()
        if (data.nextPrayerTargetEpochMillis > nowCombined) {
            val base = SystemClock.elapsedRealtime() + (data.nextPrayerTargetEpochMillis - nowCombined)
            views.setChronometer(R.id.widget_timer_value, base, null, true)
        } else {
            views.setTextViewText(R.id.widget_timer_value, "00:00")
        }

        views.setTextViewText(R.id.widget_imsak_time, data.imsak)
        views.setTextViewText(R.id.widget_gunes_time, data.gunes)
        views.setTextViewText(R.id.widget_ogle_time, data.ogle)
        views.setTextViewText(R.id.widget_ikindi_time, data.ikindi)
        views.setTextViewText(R.id.widget_aksam_time, data.aksam)
        views.setTextViewText(R.id.widget_yatsi_time, data.yatsi)

        val layoutMap = mapOf(
            "İmsak"  to (R.id.widget_imsak_bg  to Pair(R.id.widget_imsak_label,  R.id.widget_imsak_time)),
            "Güneş"  to (R.id.widget_gunes_bg  to Pair(R.id.widget_gunes_label,  R.id.widget_gunes_time)),
            "Öğle"   to (R.id.widget_ogle_bg   to Pair(R.id.widget_ogle_label,   R.id.widget_ogle_time)),
            "İkindi" to (R.id.widget_ikindi_bg to Pair(R.id.widget_ikindi_label, R.id.widget_ikindi_time)),
            "Akşam"  to (R.id.widget_aksam_bg  to Pair(R.id.widget_aksam_label,  R.id.widget_aksam_time)),
            "Yatsı"  to (R.id.widget_yatsi_bg  to Pair(R.id.widget_yatsi_label,  R.id.widget_yatsi_time))
        )

        for ((name, pair) in layoutMap) {
            val (bgId, labels) = pair
            val (labelId, timeId) = labels
            if (name.equals(data.nextPrayerName, ignoreCase = true)) {
                views.setInt(bgId, "setImageResource", R.drawable.active_prayer_bg)
                views.setInt(bgId, "setColorFilter", accentColor)
                views.setTextColor(labelId, Color.WHITE)
                views.setTextColor(timeId, Color.WHITE)
            } else {
                views.setInt(bgId, "setImageResource", R.drawable.inactive_prayer_bg)
                views.setInt(bgId, "setColorFilter", Color.TRANSPARENT)
                views.setTextColor(labelId, subColor)
                views.setTextColor(timeId, textColor)
            }
        }

        views.setTextColor(R.id.combined_daily_title, accentColor)
        views.setTextViewText(R.id.combined_daily_title, data.dailyTitle)
        views.setTextColor(R.id.combined_daily_content, textColor)
        views.setTextViewText(R.id.combined_daily_content, data.dailyContent)
        views.setTextColor(R.id.combined_daily_source, subColor)
        views.setTextViewText(R.id.combined_daily_source, data.dailySource)

        val pendingIntent = HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
        views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)

        appWidgetManager.updateAppWidget(appWidgetId, views)
    }

    // -------------------------------------------------------------------
    // 3. next_prayer_widget — Küçük 2x1 Vakit & Kalan Süre Kartı
    // -------------------------------------------------------------------
    fun renderNextPrayer(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        originalData: WidgetDataModel
    ) {
        val data = recalculateNextPrayer(context, originalData)
        scheduleNextUpdate(context, data.nextPrayerTargetEpochMillis)
        
        val accentColor = parseColor(data.themeAccent, "#EC4899")
        val textColor = if (data.isLight) Color.parseColor("#0F172A") else Color.parseColor("#F8FAFC")
        val subColor = if (data.isLight) Color.parseColor("#64748B") else Color.parseColor("#94A3B8")

        val views = RemoteViews(context.packageName, R.layout.next_prayer_widget)

        views.setTextColor(R.id.next_widget_city, accentColor)
        views.setTextViewText(R.id.next_widget_city, "📍 ${data.city}")

        views.setTextColor(R.id.next_widget_date, subColor)
        views.setTextViewText(R.id.next_widget_date, data.hijriDate)

        views.setInt(R.id.next_widget_badge_bg, "setImageResource", R.drawable.active_prayer_bg)
        views.setInt(R.id.next_widget_badge_bg, "setColorFilter", accentColor)

        views.setTextColor(R.id.next_widget_name, Color.WHITE)
        views.setTextViewText(R.id.next_widget_name, data.nextPrayerName)

        views.setTextColor(R.id.next_widget_time, Color.WHITE)
        views.setTextViewText(R.id.next_widget_time, data.nextPrayerTime)

        views.setTextColor(R.id.next_widget_label, subColor)
        views.setTextViewText(R.id.next_widget_label, "⏱️ ${data.nextPrayerName} vaktine kalan süre")

        views.setTextColor(R.id.next_widget_remaining, textColor)
        val nowNext = System.currentTimeMillis()
        if (data.nextPrayerTargetEpochMillis > nowNext) {
            val base = SystemClock.elapsedRealtime() + (data.nextPrayerTargetEpochMillis - nowNext)
            views.setChronometer(R.id.next_widget_remaining, base, null, true)
        } else {
            views.setTextViewText(R.id.next_widget_remaining, "00:00")
        }

        val pendingIntent = HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
        views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)

        appWidgetManager.updateAppWidget(appWidgetId, views)
    }

}
