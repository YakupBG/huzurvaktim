import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();
  final AudioPlayer _audioPlayer = AudioPlayer();

  bool _isPlaying = false;
  bool _isInitialized = false;
  bool get isPlaying => _isPlaying;

  static const Map<String, String> ezanAudioAssets = {
    '🇹🇷 Türkiye • Saba Makamı (Sabah - Mehmet Erarabacı)': 'audio/ezan_tr_saba.mp3',
    '🇹🇷 Türkiye • Rast Makamı (Öğle - Mehmet Erarabacı)': 'audio/ezan_tr_rast.mp3',
    '🇹🇷 Türkiye • Hicaz Makamı (İkindi/Yatsı - Hacıveyiszade)': 'audio/ezan_tr_hicaz.mp3',
    '🇹🇷 Türkiye • Segâh Makamı (Akşam - Mehmet Erarabacı)': 'audio/ezan_tr_segah.mp3',
    '🇹🇷 Türkiye • İstanbul Makamı (Fatih Özer)': 'audio/ezan_tr_istanbul.mp3',
    '🕋 Mekke-i Mükerreme • Mescid-i Haram Ezanı': 'audio/ezan_mekke.mp3',
    '🕌 Medine-i Münevvere • Mescid-i Nebevî Ezanı': 'audio/ezan_medine.mp3',
    '🕌 Kudüs • Mescid-i Aksa Ezanı': 'audio/ezan_aksa.mp3',
    '🇰🇼 Kuveyt • Şeyh Mişari Raşid el-Afasi': 'audio/ezan_afasy.mp3',
    '🇪🇬 Mısır (Kahire) • Mısır Makamı Ezanı': 'audio/ezan_misir.mp3',
  };

  static const Map<String, double> ezanPlaybackRates = {};

  Stream<PlayerState> get onPlayerStateChanged => _audioPlayer.onPlayerStateChanged;
  PlayerState get playerState => _audioPlayer.state;

  Future<void> init() async {
    if (_isInitialized) return;
    _isInitialized = true;

    _audioPlayer.onPlayerStateChanged.listen((state) {
      _isPlaying = (state == PlayerState.playing);
    });

    if (kIsWeb) return;
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);

    await _notificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        debugPrint("--> Bildirime tıklandı: ${details.payload}");
        stopEzanSound();
      },
    );

    _notificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  Future<void> playEzanSound([String? soundName]) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final selectedSound = soundName ?? prefs.getString('pref_ezan_sesi') ?? '🔔 Standart Bildirim Sesi (Bip / Uyarı)';

      // Standart Bip / Uyarı Sesi Kontrolü
      if (selectedSound.contains('Standart') ||
          selectedSound.contains('Bip') ||
          selectedSound.contains('Sistem') ||
          selectedSound == 'Bip Sesi (Standart Uyarı)') {
        await stopEzanSound();
        SystemSound.play(SystemSoundType.alert);
        return;
      }

      await _audioPlayer.stop();

      // Telefondan seçilen özel dosya yolu kontrolü
      if (selectedSound.startsWith('📁') || selectedSound.endsWith('.mp3') || selectedSound.endsWith('.wav')) {
        final customAudios = prefs.getStringList('pref_custom_audio_files') ?? [];
        String? actualPath;
        
        for (final path in customAudios) {
          final fileName = path.split('/').last.split('\\').last;
          if (selectedSound == '📁 $fileName' || selectedSound == fileName || selectedSound == 'custom:$fileName') {
            actualPath = path;
            break;
          }
        }

        if (actualPath != null) {
          if (actualPath.startsWith('content://')) {
            const ringtoneChannel = MethodChannel('com.huzurvaktim.ezanvakitleri/ringtone');
            await ringtoneChannel.invokeMethod('playDefaultAlarm'); // Fallback if someone still has content uri saved
          } else {
            await _audioPlayer.play(DeviceFileSource(actualPath));
          }
          _isPlaying = true;
          return;
        }
      }

      // Yerleşik ezan sesleri kontrolü
      if (ezanAudioAssets.containsKey(selectedSound)) {
        final assetPath = ezanAudioAssets[selectedSound]!;
        final rate = ezanPlaybackRates[selectedSound] ?? 1.0;
        await _audioPlayer.setPlaybackRate(rate);
        await _audioPlayer.play(AssetSource(assetPath));
        _isPlaying = true;
        return;
      }

      // Varsayılan sistem uyarısı
      SystemSound.play(SystemSoundType.alert);
    } catch (e) {
      debugPrint("Bildirim sesi çalınırken hata oluştu: $e");
    }
  }

  Future<void> stopEzanSound() async {
    try {
      await _audioPlayer.stop();
      _isPlaying = false;
    } catch (e) {
      debugPrint("Ezan sesi durdurulurken hata: $e");
    }
  }

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
    bool playEzan = true,
  }) async {
    if (!kIsWeb) {
      const androidDetails = AndroidNotificationDetails(
        'ezan_vakitleri_channel_v2',
        'Ezan Vakti Bildirimleri',
        channelDescription: 'Ezan vakti ve sesli ezan bildirimleri',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
      );

      const details = NotificationDetails(android: androidDetails);
      await _notificationsPlugin.show(
        id,
        title,
        body,
        details,
        payload: payload,
      );
    }

    if (playEzan) {
      await playEzanSound();
    }
  }

  Future<void> sendTestNotification() async {
    await showNotification(
      id: 99,
      title: '🕌 Huzur Vaktim Ezan Vakti (Test)',
      body: 'Ezan-ı Şerif okunuyor... Dinlemek veya durdurmak için bildirime tıklayın.',
      playEzan: true,
    );
  }
}
