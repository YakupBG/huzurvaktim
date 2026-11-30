package com.huzurvaktim.ezanvakitleri

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.ContentResolver
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.Ringtone
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import androidx.core.app.NotificationCompat
import androidx.core.app.Person
import java.io.File

class AlarmReceiver : BroadcastReceiver() {
    companion object {
        const val ACTION_STOP_ALARM = "com.huzurvaktim.ezanvakitleri.ACTION_STOP_ALARM"
        var mediaPlayer: MediaPlayer? = null
        var activeRingtone: Ringtone? = null
        private var wakeLock: PowerManager.WakeLock? = null

        fun stopAlarmSound() {
            try {
                mediaPlayer?.let {
                    if (it.isPlaying) {
                        it.stop()
                    }
                    it.release()
                }
            } catch (e: Exception) {
                e.printStackTrace()
            } finally {
                mediaPlayer = null
            }

            try {
                activeRingtone?.stop()
            } catch (e: Exception) {
                e.printStackTrace()
            } finally {
                activeRingtone = null
            }

            releaseWakeLock()
        }

        private fun acquireWakeLock(context: Context) {
            try {
                releaseWakeLock()
                val pm = context.getSystemService(Context.POWER_SERVICE) as PowerManager
                wakeLock = pm.newWakeLock(
                    PowerManager.PARTIAL_WAKE_LOCK,
                    "huzur_vaktim:EzanAlarmWakeLock"
                ).apply {
                    setReferenceCounted(false)
                    acquire(180_000L) // Maksimum 3 dakika
                }
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }

        private fun releaseWakeLock() {
            try {
                wakeLock?.let {
                    if (it.isHeld) {
                        it.release()
                    }
                }
            } catch (e: Exception) {
                e.printStackTrace()
            } finally {
                wakeLock = null
            }
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            "android.intent.action.TIME_SET" -> {
                AlarmScheduler.scheduleAlarms(context)
                return
            }
            ACTION_STOP_ALARM -> {
                stopAlarmSound()
                val notifId = intent.getIntExtra("notificationId", 0)
                val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                if (notifId != 0) {
                    nm.cancel(notifId)
                } else {
                    nm.cancelAll()
                }
                return
            }
        }

        val prayerName = intent.getStringExtra("prayerName") ?: "Ezan Vakti"
        val prayerTime = intent.getStringExtra("prayerTime") ?: ""
        val prefKey = intent.getStringExtra("prefKey") ?: "pref_imsak"
        val customBody = intent.getStringExtra("customBody")

        val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val defaultAssetForKey = when (prefKey) {
            "pref_imsak" -> "audio/ezan_tr_saba.mp3"
            "pref_ogle" -> "audio/ezan_tr_rast.mp3"
            "pref_ikindi" -> "audio/ezan_tr_hicaz.mp3"
            "pref_aksam" -> "audio/ezan_tr_segah.mp3"
            "pref_yatsi" -> "audio/ezan_tr_istanbul.mp3"
            else -> "system_alert"
        }
        val rawSavedPath = prefs.getString("flutter.${prefKey}_ses_path", null)
        // Eski silinen ezan.mp3 veya ezan_kocatepe.mp3 kayıtlı kalmışsa yeni karşılığına yönlendir
        val selectedSoundPath = when (rawSavedPath) {
            null, "", "audio/ezan.mp3" -> defaultAssetForKey
            "audio/ezan_kocatepe.mp3" -> "audio/ezan_tr_rast.mp3"
            "audio/ezan_istanbul.mp3" -> "audio/ezan_tr_istanbul.mp3"
            else -> rawSavedPath
        }
        val defaultSoundLabel = if (defaultAssetForKey == "system_alert") {
            "🔔 Standart Bildirim Sesi (Bip / Uyarı)"
        } else {
            "🇹🇷 Türkiye • Hicaz Makamı"
        }
        val selectedSoundName = prefs.getString("flutter.${prefKey}_ses", defaultSoundLabel) ?: ""

        // Cihaz hedefi seçimi: "watch_only" (Sadece Saat - Telefon Sessiz), "phone_only" (Sadece Telefon), "both" (Saat + Telefon)
        val globalTargetMode = prefs.getString("flutter.pref_alarm_target_mode", "watch_only") ?: "watch_only"
        val perAlarmTarget = prefs.getString("flutter.${prefKey}_target", "global") ?: "global"
        val effectiveTargetMode = when {
            intent.hasExtra("forceTargetMode") -> intent.getStringExtra("forceTargetMode") ?: globalTargetMode
            perAlarmTarget == "watch_only" || perAlarmTarget == "phone_only" || perAlarmTarget == "both" -> perAlarmTarget
            else -> globalTargetMode
        }

        val isSilentWatchOnly = effectiveTargetMode == "watch_only" ||
            (effectiveTargetMode != "phone_only" && (selectedSoundPath == "vibration_only" || selectedSoundName.contains("Sadece Titreşim")))

        if (isSilentWatchOnly) {
            // Sadece Akıllı Saat modu: Telefondan hiçbir ses veya titreşim çıkmasın!
            stopAlarmSound()
            showNotification(context, prayerName, prayerTime, customBody, targetMode = "watch_only")
        } else {
            // Sadece Telefon ("phone_only") veya Saat + Telefon ("both") modu
            acquireWakeLock(context)
            triggerVibration(context)
            playSound(context, selectedSoundPath, selectedSoundName)
            showNotification(context, prayerName, prayerTime, customBody, targetMode = effectiveTargetMode)
        }

        // Vakit girdiği an widget'ı anında yeni vakte güncelle ve ertesi günün alarmlarını planla
        try {
            val updateIntent = Intent(context, WidgetUpdateReceiver::class.java)
            context.sendBroadcast(updateIntent)
            AlarmScheduler.scheduleAlarms(context)
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    private fun triggerVibration(context: Context) {
        try {
            val pattern = longArrayOf(0, 500, 200, 500, 200, 600)
            val vibrator = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                val vm = context.getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager
                vm.defaultVibrator
            } else {
                @Suppress("DEPRECATION")
                context.getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                vibrator.vibrate(VibrationEffect.createWaveform(pattern, -1))
            } else {
                @Suppress("DEPRECATION")
                vibrator.vibrate(pattern, -1)
            }
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    private fun playSound(context: Context, soundPath: String?, soundName: String) {
        stopAlarmSound()
        acquireWakeLock(context)

        try {
            // 0. Sadece Titreşim & Akıllı Saat Modu (Sessiz)
            if (soundPath == "vibration_only" || soundName.contains("Sadece Titreşim")) {
                Handler(Looper.getMainLooper()).postDelayed({ stopAlarmSound() }, 5_000L)
                return
            }

            val audioAttrs = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ALARM)
                .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                .build()

            // 1. Kısa Standart Bildirim Sesi (Bip / Uyarı) — Yalnızca telefon sesi açıkken çalar
            if (soundPath == "system_alert" || soundName.contains("Standart Bildirim")) {
                val notifUri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
                    ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
                val ringtone = RingtoneManager.getRingtone(context.applicationContext, notifUri)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                    ringtone?.audioAttributes = audioAttrs
                }
                activeRingtone = ringtone
                ringtone?.play()
                Handler(Looper.getMainLooper()).postDelayed({ stopAlarmSound() }, 10_000L)
                return
            }

            // 2. Sistemin Varsayılan Alarm Sesi
            if (soundPath == "system_alarm") {
                playDefaultAlarmUri(context, audioAttrs)
                return
            }

            // 3. Uygulama İçi Yerleşik Ezan Sesleri (assets/audio/*.mp3)
            val assetCandidate = when {
                !soundPath.isNullOrEmpty() && soundPath.startsWith("audio/") -> soundPath
                soundName.contains("Saba", ignoreCase = true) -> "audio/ezan_tr_saba.mp3"
                soundName.contains("Rast", ignoreCase = true) -> "audio/ezan_tr_rast.mp3"
                soundName.contains("Hicaz", ignoreCase = true) -> "audio/ezan_tr_hicaz.mp3"
                soundName.contains("Segâh", ignoreCase = true) || soundName.contains("Segah", ignoreCase = true) -> "audio/ezan_tr_segah.mp3"
                soundName.contains("İstanbul", ignoreCase = true) -> "audio/ezan_tr_istanbul.mp3"
                soundName.contains("Medine", ignoreCase = true) -> "audio/ezan_medine.mp3"
                soundName.contains("Aksa", ignoreCase = true) || soundName.contains("Kudüs", ignoreCase = true) -> "audio/ezan_aksa.mp3"
                soundName.contains("Kuveyt", ignoreCase = true) || soundName.contains("Afasi", ignoreCase = true) -> "audio/ezan_afasy.mp3"
                soundName.contains("Mısır", ignoreCase = true) -> "audio/ezan_misir.mp3"
                soundName.contains("Mekke", ignoreCase = true) || soundName.contains("Ezan", ignoreCase = true) -> "audio/ezan_mekke.mp3"
                else -> null
            }

            if (assetCandidate != null && (soundPath == null || soundPath.startsWith("audio/"))) {
                val afd = try {
                    context.assets.openFd("flutter_assets/assets/$assetCandidate")
                } catch (_: Exception) {
                    context.assets.openFd("flutter_assets/$assetCandidate")
                }
                mediaPlayer = MediaPlayer().apply {
                    setAudioAttributes(audioAttrs)
                    setDataSource(afd.fileDescriptor, afd.startOffset, afd.length)
                    afd.close()
                    isLooping = false
                    setOnCompletionListener { stopAlarmSound() }
                    prepare()
                    start()
                }
                Handler(Looper.getMainLooper()).postDelayed({ stopAlarmSound() }, 180_000L)
                return
            }

            // 4. Telefondan Seçilen Özel Ses Dosyası veya Sistem Zil Sesi URI'si
            var actualUri: Uri? = null
            if (!soundPath.isNullOrEmpty()) {
                when {
                    soundPath.startsWith("content://") -> actualUri = Uri.parse(soundPath)
                    soundPath.startsWith("/") -> {
                        val file = File(soundPath)
                        if (file.exists()) {
                            actualUri = Uri.fromFile(file)
                        }
                    }
                    soundName.startsWith("🔔") -> actualUri = Uri.parse(soundPath)
                }
            }

            if (actualUri != null) {
                mediaPlayer = MediaPlayer().apply {
                    setAudioAttributes(audioAttrs)
                    setDataSource(context, actualUri)
                    isLooping = false
                    setOnCompletionListener { stopAlarmSound() }
                    prepare()
                    start()
                }
                Handler(Looper.getMainLooper()).postDelayed({ stopAlarmSound() }, 180_000L)
                return
            }

            // 5. Yedek: Yerleşik Türkiye Hicaz Ezanı veya Sistem Alarmı
            try {
                val afd = context.assets.openFd("flutter_assets/assets/audio/ezan_tr_hicaz.mp3")
                mediaPlayer = MediaPlayer().apply {
                    setAudioAttributes(audioAttrs)
                    setDataSource(afd.fileDescriptor, afd.startOffset, afd.length)
                    afd.close()
                    isLooping = false
                    setOnCompletionListener { stopAlarmSound() }
                    prepare()
                    start()
                }
                Handler(Looper.getMainLooper()).postDelayed({ stopAlarmSound() }, 180_000L)
            } catch (_: Exception) {
                playDefaultAlarmUri(context, audioAttrs)
            }
        } catch (e: Exception) {
            e.printStackTrace()
            try {
                val ringtone = RingtoneManager.getRingtone(
                    context.applicationContext,
                    RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
                )
                activeRingtone = ringtone
                ringtone?.play()
                Handler(Looper.getMainLooper()).postDelayed({ stopAlarmSound() }, 120_000L)
            } catch (_: Exception) {}
        }
    }

    private fun playDefaultAlarmUri(context: Context, audioAttrs: AudioAttributes) {
        val defaultUri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
            ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
        mediaPlayer = MediaPlayer().apply {
            setAudioAttributes(audioAttrs)
            setDataSource(context, defaultUri)
            isLooping = false
            setOnCompletionListener { stopAlarmSound() }
            prepare()
            start()
        }
        Handler(Looper.getMainLooper()).postDelayed({ stopAlarmSound() }, 120_000L)
    }

    private fun showNotification(
        context: Context,
        prayerName: String,
        prayerTime: String = "",
        customBody: String? = null,
        targetMode: String = "watch_only"
    ) {
        val notificationManager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val isWatchOnly = targetMode == "watch_only"
        val isPhoneOnly = targetMode == "phone_only"
        val channelId = when {
            isWatchOnly -> "ezan_watch_only_silent_v2"
            isPhoneOnly -> "ezan_phone_only_local_v2"
            else -> "ezan_watch_and_phone_v2"
        }
        val notifId = (System.currentTimeMillis() % 100000).toInt()
        val timeBadge = if (prayerTime.isNotEmpty()) " ($prayerTime)" else ""
        val titleText = "🕌 $prayerName$timeBadge"
        val bodyText = if (!customBody.isNullOrEmpty()) {
            if (prayerTime.isNotEmpty() && !customBody.contains(prayerTime)) {
                "⏰ Vakit: $prayerTime — $customBody"
            } else {
                customBody
            }
        } else {
            "⏰ $prayerName$timeBadge girdi. Haydi namaza, haydi kurtuluşa!"
        }
        val vibPattern = longArrayOf(0, 500, 200, 500, 200, 600)
        // 0 dB tamamen sessiz WAV kaynağı: Akıllı saat uygulamalarının (Mi Fitness, Zepp, Huawei Health, Wear OS)
        // bildirimi "sesli/önemli" olarak algılayıp saate iletmesini sağlar, ancak telefondan HİÇ SES ÇIKMAZ!
        val silentSoundUri = Uri.parse(
            "${ContentResolver.SCHEME_ANDROID_RESOURCE}://${context.packageName}/${R.raw.silent_tone}"
        )

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            try {
                notificationManager.deleteNotificationChannel("ezan_vakitleri_watch_msg_channel_v6")
            } catch (_: Exception) {}

            val audioAttrs = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()

            val channelName = when {
                isWatchOnly -> "Sadece Akıllı Saat Bildirimleri (Telefon Sessiz)"
                isPhoneOnly -> "Sadece Telefon Ezan & Alarm Bildirimleri"
                else -> "Akıllı Saat ve Telefon Bildirimleri"
            }
            val channel = NotificationChannel(
                channelId,
                channelName,
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Namaz vakti ve hatırlatma bildirimleri"
                setSound(silentSoundUri, audioAttrs)
                enableVibration(!isWatchOnly)
                if (!isWatchOnly) {
                    vibrationPattern = vibPattern
                }
                lockscreenVisibility = NotificationCompat.VISIBILITY_PUBLIC
            }
            notificationManager.createNotificationChannel(channel)
        }

        val launchIntent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val contentPendingIntent = PendingIntent.getActivity(
            context,
            notifId,
            launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val stopIntent = Intent(context, AlarmReceiver::class.java).apply {
            action = ACTION_STOP_ALARM
            putExtra("notificationId", notifId)
        }
        val stopPendingIntent = PendingIntent.getBroadcast(
            context,
            notifId + 1,
            stopIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val builder = NotificationCompat.Builder(context, channelId)
            .setSmallIcon(context.applicationInfo.icon)
            .setContentTitle(titleText)
            .setContentText(bodyText)
            .setTicker("$titleText: $bodyText")
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setSound(silentSoundUri)
            .setAutoCancel(true)
            .setContentIntent(contentPendingIntent)
            .setDeleteIntent(stopPendingIntent)

        if (isPhoneOnly) {
            // Sadece Telefon Modu: Akıllı saate köprülemeyi kapat (setLocalOnly = true)
            builder
                .setStyle(NotificationCompat.BigTextStyle().bigText(bodyText))
                .setCategory(NotificationCompat.CATEGORY_ALARM)
                .setLocalOnly(true)
                .setVibrate(vibPattern)
                .addAction(android.R.drawable.ic_lock_silent_mode, "🔇 Sesi Durdur", stopPendingIntent)
        } else {
            // Sadece Akıllı Saat veya Saat + Telefon Modu: MessagingStyle ile tüm akıllı saatlere ilet
            val sender = Person.Builder()
                .setName(titleText)
                .setImportant(true)
                .build()

            val messagingStyle = NotificationCompat.MessagingStyle(sender)
                .setConversationTitle(titleText)
                .addMessage(bodyText, System.currentTimeMillis(), sender)

            val actionLabel = if (isWatchOnly) "✓ Tamam" else "🔇 Sesi Durdur"
            val wearableActionLabel = if (isWatchOnly) "Tamam" else "Sesi Durdur"

            val wearableExtender = NotificationCompat.WearableExtender()
                .addAction(
                    NotificationCompat.Action.Builder(
                        android.R.drawable.ic_lock_silent_mode,
                        wearableActionLabel,
                        stopPendingIntent
                    ).build()
                )

            builder
                .setStyle(messagingStyle)
                .setCategory(NotificationCompat.CATEGORY_MESSAGE)
                .setLocalOnly(false)
                .setVibrate(if (isWatchOnly) longArrayOf(0L) else vibPattern)
                .addAction(android.R.drawable.ic_lock_silent_mode, actionLabel, stopPendingIntent)
                .extend(wearableExtender)
        }

        notificationManager.notify(notifId, builder.build())
    }
}
