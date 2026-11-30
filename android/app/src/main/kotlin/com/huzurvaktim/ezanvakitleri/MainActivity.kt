package com.huzurvaktim.ezanvakitleri

import android.app.Activity
import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.huzurvaktim.ezanvakitleri/ringtone"
    private var pendingResult: MethodChannel.Result? = null
    private val RINGTONE_PICKER_REQUEST_CODE = 999

    private var currentRingtone: android.media.Ringtone? = null

    private fun playSystemSound(type: Int) {
        try {
            currentRingtone?.stop()
            val uri = RingtoneManager.getDefaultUri(type)
            currentRingtone = RingtoneManager.getRingtone(applicationContext, uri)
            currentRingtone?.play()
        } catch (e: Exception) { e.printStackTrace() }
    }

    override fun onResume() {
        super.onResume()
        // Bildirime tıklanarak uygulama açıldığında çalan ezan/alarm sesini durdur
        AlarmReceiver.stopAlarmSound()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "pickRingtone") {
                pendingResult = result
                val intent = Intent(RingtoneManager.ACTION_RINGTONE_PICKER).apply {
                    putExtra(RingtoneManager.EXTRA_RINGTONE_TYPE, RingtoneManager.TYPE_ALARM)
                    putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_DEFAULT, true)
                    putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_SILENT, false)
                }
                startActivityForResult(intent, RINGTONE_PICKER_REQUEST_CODE)
            } else if (call.method == "playDefaultNotification") {
                playSystemSound(RingtoneManager.TYPE_NOTIFICATION)
                result.success(true)
            } else if (call.method == "playDefaultAlarm") {
                playSystemSound(RingtoneManager.TYPE_ALARM)
                result.success(true)
            } else if (call.method == "stopSystemSound") {
                currentRingtone?.stop()
                AlarmReceiver.stopAlarmSound()
                result.success(true)
            } else if (call.method == "scheduleAlarms") {
                AlarmScheduler.scheduleAlarms(applicationContext)
                result.success(true)
            } else if (call.method == "triggerTestAlarm") {
                val prefs = applicationContext.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
                val globalTargetMode = prefs.getString("flutter.pref_alarm_target_mode", "watch_only") ?: "watch_only"
                val nextName = WidgetThemeHelper.getPrefString(applicationContext, prefs, "next_prayer_name", "Namaz")
                val nextTime = WidgetThemeHelper.getPrefString(applicationContext, prefs, "next_prayer_time", "")
                val imsak = WidgetThemeHelper.getPrefString(applicationContext, prefs, "imsak", "06:01")
                val gunes = WidgetThemeHelper.getPrefString(applicationContext, prefs, "gunes", "07:25")
                val ogle = WidgetThemeHelper.getPrefString(applicationContext, prefs, "ogle", "12:40")
                val ikindi = WidgetThemeHelper.getPrefString(applicationContext, prefs, "ikindi", "15:21")
                val aksam = WidgetThemeHelper.getPrefString(applicationContext, prefs, "aksam", "17:45")
                val yatsi = WidgetThemeHelper.getPrefString(applicationContext, prefs, "yatsi", "19:04")

                val modeBody = when (globalTargetMode) {
                    "phone_only" -> "📱 Sadece Telefon Modu Aktif! Seçili ses yalnızca telefondan çalar."
                    "both" -> "⌚+📱 Saat ve Telefon Modu Aktif! Telefondan ses çalar ve saatinize bildirim gider."
                    else -> "⌚ Sadece Akıllı Saat Modu (Telefon Sessiz)! Telefondan ses çıkmadan yalnızca saatinize bildirim gider."
                }

                val testIntent = Intent(applicationContext, AlarmReceiver::class.java).apply {
                    putExtra("prayerName", "$nextName Namazı Vakti (Test)")
                    putExtra("prayerTime", nextTime)
                    putExtra("prefKey", "pref_ogle")
                    putExtra("forceTargetMode", globalTargetMode)
                    putExtra(
                        "customBody",
                        "$modeBody (İmsak $imsak • Güneş $gunes • Öğle $ogle • İkindi $ikindi • Akşam $aksam • Yatsı $yatsi • Kuşluk 10:00)"
                    )
                }
                // 1. Anında gönder
                applicationContext.sendBroadcast(testIntent)

                // 2. Akıllı saat modlarında ("watch_only" veya "both"), ekran kilitliyken saate iletimi test etmek için
                // 8 saniye sonrasına sessiz saat bildirimi kur ("both" modunda çalan ezanı bölmemek için "watch_only" olarak gönderir)
                if (globalTargetMode != "phone_only") {
                    try {
                        val watchDelayedIntent = Intent(testIntent).apply {
                            putExtra("forceTargetMode", "watch_only")
                        }
                        val alarmManager = applicationContext.getSystemService(Context.ALARM_SERVICE) as AlarmManager
                        val delayedPendingIntent = PendingIntent.getBroadcast(
                            applicationContext,
                            99999,
                            watchDelayedIntent,
                            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                        )
                        val triggerAt = System.currentTimeMillis() + 8_000L
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                            val showIntent = PendingIntent.getActivity(
                                applicationContext,
                                99998,
                                Intent(applicationContext, MainActivity::class.java),
                                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                            )
                            alarmManager.setAlarmClock(AlarmManager.AlarmClockInfo(triggerAt, showIntent), delayedPendingIntent)
                        } else {
                            alarmManager.setExact(AlarmManager.RTC_WAKEUP, triggerAt, delayedPendingIntent)
                        }
                    } catch (e: Exception) {
                        e.printStackTrace()
                    }
                }
                result.success(globalTargetMode)
            } else {
                result.notImplemented()
            }
        }
    }

    @Suppress("DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == RINGTONE_PICKER_REQUEST_CODE) {
            if (resultCode == Activity.RESULT_OK) {
                val uri: Uri? = data?.getParcelableExtra(RingtoneManager.EXTRA_RINGTONE_PICKED_URI)
                if (uri != null) {
                    val ringtone = RingtoneManager.getRingtone(this, uri)
                    val title = ringtone?.getTitle(this) ?: "Seçilen Ses"
                    pendingResult?.success(mapOf("uri" to uri.toString(), "title" to title))
                } else {
                    pendingResult?.success(null)
                }
            } else {
                pendingResult?.success(null)
            }
            pendingResult = null
        }
    }
}
