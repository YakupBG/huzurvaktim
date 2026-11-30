import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/theme/theme_provider.dart';

import 'dart:io';

class BildirimAyarlariModal extends ConsumerStatefulWidget {
  const BildirimAyarlariModal({super.key});

  @override
  ConsumerState<BildirimAyarlariModal> createState() =>
      _BildirimAyarlariModalState();
}

class _BildirimAyarlariModalState extends ConsumerState<BildirimAyarlariModal> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  static const MethodChannel _ringtoneChannel = MethodChannel(
    'com.huzurvaktim.ezanvakitleri/ringtone',
  );
  bool _isPlayingPreview = false;

  // 6 Vakit Ezan & Akıllı Saat Bildirimleri (Her namaz vaktinde akıllı saate titreşimli bildirim için varsayılan açık: true)
  bool _imsakEzanAktif = true;
  bool _gunesAlarmAktif = true;
  bool _ogleEzanAktif = true;
  bool _ikindiEzanAktif = true;
  bool _aksamEzanAktif = true;
  bool _yatsiEzanAktif = true;

  // Vakit Çıkmadan Hatırlatmalar (İlk yüklemede hepsi kapalı: false)
  bool _imsakHatirlatma = false;
  bool _gunesHatirlatma = false;
  bool _ogleHatirlatma = false;
  bool _ikindiHatirlatma = false;
  bool _aksamHatirlatma = false;
  bool _yatsiHatirlatma = false;

  // Diğer Hatırlatmalar (Kuşluk namazı saat 10:00 akıllı saat bildirimi varsayılan açık: true)
  bool _sahurHatirlatma = false;
  bool _cumaHatirlatma = false;
  bool _teheccudAlarmAktif = false;
  bool _israkAlarmAktif = true;
  bool _evvabinAlarmAktif = false;

  // Genel Cihaz Hedefi Seçimi: 'watch_only' (Sadece Saat - Tel Sessiz), 'phone_only' (Sadece Telefon), 'both' (Saat + Telefon)
  String _globalTargetMode = 'watch_only';

  // Detaylı Ayar Map'leri (Zaman, Gün, Ses, Cihaz Hedefi)
  final Map<String, String> _alarmTimings = {};
  final Map<String, String> _alarmDays = {};
  final Map<String, String> _alarmSounds = {};
  final Map<String, String> _alarmSoundPaths = {};
  final Map<String, String> _alarmTargets = {};

  static const List<String> _allAlarmKeys = [
    'imsak',
    'gunes',
    'ogle',
    'ikindi',
    'aksam',
    'yatsi',
    'imsak_hatirlatma',
    'gunes_hatirlatma',
    'ogle_hatirlatma',
    'ikindi_hatirlatma',
    'aksam_hatirlatma',
    'yatsi_hatirlatma',
    'sahur',
    'cuma',
    'teheccud',
    'israk',
    'evvabin',
  ];

  static const Set<String> _builtInAssets = {
    'audio/ezan_tr_saba.mp3',
    'audio/ezan_tr_rast.mp3',
    'audio/ezan_tr_hicaz.mp3',
    'audio/ezan_tr_segah.mp3',
    'audio/ezan_tr_istanbul.mp3',
    'audio/ezan_mekke.mp3',
    'audio/ezan_medine.mp3',
    'audio/ezan_aksa.mp3',
    'audio/ezan_afasy.mp3',
    'audio/ezan_misir.mp3',
    'vibration_only',
    'system_alert',
    'system_alarm',
  };

  final List<Map<String, String>> _ezanSesleri = [
    {
      'name': '📳 Sadece Titreşim & Akıllı Saat Bildirimi (Sessiz)',
      'asset': 'vibration_only',
    },
    {
      'name': '🇹🇷 Türkiye • Saba Makamı (Sabah - Mehmet Erarabacı)',
      'asset': 'audio/ezan_tr_saba.mp3',
    },
    {
      'name': '🇹🇷 Türkiye • Rast Makamı (Öğle - Mehmet Erarabacı)',
      'asset': 'audio/ezan_tr_rast.mp3',
    },
    {
      'name': '🇹🇷 Türkiye • Hicaz Makamı (İkindi/Yatsı - Hacıveyiszade)',
      'asset': 'audio/ezan_tr_hicaz.mp3',
    },
    {
      'name': '🇹🇷 Türkiye • Segâh Makamı (Akşam - Mehmet Erarabacı)',
      'asset': 'audio/ezan_tr_segah.mp3',
    },
    {
      'name': '🇹🇷 Türkiye • İstanbul Makamı (Fatih Özer)',
      'asset': 'audio/ezan_tr_istanbul.mp3',
    },
    {
      'name': '🕋 Mekke-i Mükerreme • Mescid-i Haram Ezanı',
      'asset': 'audio/ezan_mekke.mp3',
    },
    {
      'name': '🕌 Medine-i Münevvere • Mescid-i Nebevî Ezanı',
      'asset': 'audio/ezan_medine.mp3',
    },
    {'name': '🕌 Kudüs • Mescid-i Aksa Ezanı', 'asset': 'audio/ezan_aksa.mp3'},
    {
      'name': '🇰🇼 Kuveyt • Şeyh Mişari Raşid el-Afasi',
      'asset': 'audio/ezan_afasy.mp3',
    },
    {
      'name': '🇪🇬 Mısır (Kahire) • Mısır Makamı Ezanı',
      'asset': 'audio/ezan_misir.mp3',
    },
    {
      'name': '🔔 Standart Bildirim Sesi (Bip / Uyarı)',
      'asset': 'system_alert',
    },
    {'name': '⏰ Standart Alarm Sesi (Sistem)', 'asset': 'system_alarm'},
  ];

  String _defaultTimingFor(String key) {
    switch (key) {
      case 'imsak_hatirlatma':
      case 'ogle_hatirlatma':
      case 'ikindi_hatirlatma':
      case 'aksam_hatirlatma':
      case 'cuma':
        return '30 dk önce';
      case 'yatsi_hatirlatma':
      case 'teheccud':
        return '45 dk önce';
      case 'sahur':
        return '90 dk önce';
      case 'gunes_hatirlatma':
        return '30 dk sonra';
      case 'israk':
        return 'Saat 10:00';
      case 'evvabin':
        return '10 dk sonra';
      default:
        return 'Vaktinde (0 dk)';
    }
  }

  String _defaultDaysFor(String key) {
    if (key == 'cuma') return 'Sadece Cuma';
    return 'Her gün';
  }

  Map<String, String> _defaultSoundFor(String key) {
    switch (key) {
      case 'imsak':
        return {
          'name': '🇹🇷 Türkiye • Saba Makamı (Sabah - Mehmet Erarabacı)',
          'asset': 'audio/ezan_tr_saba.mp3',
        };
      case 'ogle':
        return {
          'name': '🇹🇷 Türkiye • Rast Makamı (Öğle - Mehmet Erarabacı)',
          'asset': 'audio/ezan_tr_rast.mp3',
        };
      case 'ikindi':
        return {
          'name': '🇹🇷 Türkiye • Hicaz Makamı (İkindi/Yatsı - Hacıveyiszade)',
          'asset': 'audio/ezan_tr_hicaz.mp3',
        };
      case 'aksam':
        return {
          'name': '🇹🇷 Türkiye • Segâh Makamı (Akşam - Mehmet Erarabacı)',
          'asset': 'audio/ezan_tr_segah.mp3',
        };
      case 'yatsi':
        return {
          'name': '🇹🇷 Türkiye • İstanbul Makamı (Fatih Özer)',
          'asset': 'audio/ezan_tr_istanbul.mp3',
        };
      default:
        return {
          'name': '🔔 Standart Bildirim Sesi (Bip / Uyarı)',
          'asset': 'system_alert',
        };
    }
  }

  @override
  void initState() {
    super.initState();
    _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() => _isPlayingPreview = false);
      }
    });
    _loadSettings();
  }

  @override
  void dispose() {
    _audioPlayer.stop();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    // Eski kurulumdan kapalı (false) kalmış 6 namaz vakti ve kuşluk bildirimini otomatik aktif et
    if (!(prefs.getBool('pref_vakitler_watch_auto_enabled_v2') ?? false)) {
      await prefs.setBool('pref_imsak_ezan', true);
      await prefs.setBool('pref_gunes_alarm', true);
      await prefs.setBool('pref_ogle_ezan', true);
      await prefs.setBool('pref_ikindi_ezan', true);
      await prefs.setBool('pref_aksam_ezan', true);
      await prefs.setBool('pref_yatsi_ezan', true);
      await prefs.setBool('pref_israk_alarm', true);
      await prefs.setBool('pref_vakitler_watch_auto_enabled_v2', true);
      if (Platform.isAndroid) {
        try {
          await _ringtoneChannel.invokeMethod('scheduleAlarms');
        } catch (_) {}
      }
    }
    if (prefs.getString('pref_alarm_target_mode') == null) {
      await prefs.setString('pref_alarm_target_mode', 'watch_only');
    }
    final customAudios = prefs.getStringList('pref_custom_audio_files') ?? [];
    for (final customPath in customAudios) {
      final fileName = customPath.split('/').last.split('\\').last;
      if (!_ezanSesleri.any((element) => element['asset'] == customPath)) {
        _ezanSesleri.add({'name': '📁 $fileName', 'asset': customPath});
      }
    }

    setState(() {
      _globalTargetMode =
          prefs.getString('pref_alarm_target_mode') ?? 'watch_only';

      _imsakEzanAktif = prefs.getBool('pref_imsak_ezan') ?? true;
      _gunesAlarmAktif = prefs.getBool('pref_gunes_alarm') ?? true;
      _ogleEzanAktif = prefs.getBool('pref_ogle_ezan') ?? true;
      _ikindiEzanAktif = prefs.getBool('pref_ikindi_ezan') ?? true;
      _aksamEzanAktif = prefs.getBool('pref_aksam_ezan') ?? true;
      _yatsiEzanAktif = prefs.getBool('pref_yatsi_ezan') ?? true;

      _imsakHatirlatma = prefs.getBool('pref_imsak_hatirlatma') ?? false;
      _gunesHatirlatma = prefs.getBool('pref_gunes_hatirlatma') ?? false;
      _ogleHatirlatma = prefs.getBool('pref_ogle_hatirlatma') ?? false;
      _ikindiHatirlatma = prefs.getBool('pref_ikindi_hatirlatma') ?? false;
      _aksamHatirlatma = prefs.getBool('pref_aksam_hatirlatma') ?? false;
      _yatsiHatirlatma = prefs.getBool('pref_yatsi_hatirlatma') ?? false;

      _sahurHatirlatma = prefs.getBool('pref_sahur_hatirlatma') ?? false;
      _cumaHatirlatma = prefs.getBool('pref_cuma_hatirlatma') ?? false;
      _teheccudAlarmAktif = prefs.getBool('pref_teheccud_alarm') ?? false;
      _israkAlarmAktif = prefs.getBool('pref_israk_alarm') ?? true;
      _evvabinAlarmAktif = prefs.getBool('pref_evvabin_alarm') ?? false;

      for (var key in _allAlarmKeys) {
        final defSound = _defaultSoundFor(key);
        final defaultSoundName = defSound['name']!;
        final defaultSoundAsset = defSound['asset']!;

        _alarmTimings[key] =
            prefs.getString('pref_${key}_timing') ?? _defaultTimingFor(key);
        _alarmDays[key] =
            prefs.getString('pref_${key}_days') ?? _defaultDaysFor(key);

        final savedSound = prefs.getString('pref_${key}_ses');
        final existsInList =
            savedSound != null &&
            _ezanSesleri.any((s) => s['name'] == savedSound);
        _alarmSounds[key] = existsInList ? savedSound : defaultSoundName;

        final matchedAsset = _ezanSesleri.firstWhere(
          (s) => s['name'] == _alarmSounds[key],
          orElse: () => {'name': defaultSoundName, 'asset': defaultSoundAsset},
        )['asset']!;
        final savedPath = prefs.getString('pref_${key}_ses_path');
        final validSavedPath =
            savedPath != null &&
            (_builtInAssets.contains(savedPath) ||
                savedPath.startsWith('content://') ||
                savedPath.startsWith('/'));
        _alarmSoundPaths[key] = validSavedPath ? savedPath : matchedAsset;
        _alarmTargets[key] = prefs.getString('pref_${key}_target') ?? 'global';
      }
    });
  }

  String _shortModeLabel(String mode) {
    switch (mode) {
      case 'phone_only':
        return 'Sadece Telefon';
      case 'both':
        return 'Saat + Telefon';
      case 'watch_only':
      default:
        return 'Sadece Saat';
    }
  }

  String _effectiveTargetFor(String alarmKey) {
    final perTarget = _alarmTargets[alarmKey] ?? 'global';
    if (perTarget == 'watch_only' ||
        perTarget == 'phone_only' ||
        perTarget == 'both') {
      return perTarget;
    }
    return _globalTargetMode;
  }

  Future<void> _setGlobalTargetMode(String mode) async {
    if (mode == 'watch_only' && Platform.isAndroid) {
      try {
        await _ringtoneChannel.invokeMethod('stopSystemSound');
      } catch (_) {}
    }
    setState(() {
      _globalTargetMode = mode;
      for (final key in _allAlarmKeys) {
        _alarmTargets[key] = 'global';
      }
    });
    await _saveSettings();
    if (mounted) {
      final msg = switch (mode) {
        'watch_only' =>
          '⌚ Tüm alarmlar "Sadece Akıllı Saat (Telefon Sessiz)" moduna alındı. Telefondan ses çıkmayacak.',
        'phone_only' =>
          '📱 Tüm alarmlar "Sadece Telefon (Sesli)" moduna alındı.',
        _ => '⌚+📱 Tüm alarmlar "Akıllı Saat + Telefon" moduna alındı.',
      };
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 3),
          content: Text(msg),
        ),
      );
    }
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pref_alarm_target_mode', _globalTargetMode);
    await prefs.setBool('pref_imsak_ezan', _imsakEzanAktif);
    await prefs.setBool('pref_gunes_alarm', _gunesAlarmAktif);
    await prefs.setBool('pref_ogle_ezan', _ogleEzanAktif);
    await prefs.setBool('pref_ikindi_ezan', _ikindiEzanAktif);
    await prefs.setBool('pref_aksam_ezan', _aksamEzanAktif);
    await prefs.setBool('pref_yatsi_ezan', _yatsiEzanAktif);

    await prefs.setBool('pref_imsak_hatirlatma', _imsakHatirlatma);
    await prefs.setBool('pref_gunes_hatirlatma', _gunesHatirlatma);
    await prefs.setBool('pref_ogle_hatirlatma', _ogleHatirlatma);
    await prefs.setBool('pref_ikindi_hatirlatma', _ikindiHatirlatma);
    await prefs.setBool('pref_aksam_hatirlatma', _aksamHatirlatma);
    await prefs.setBool('pref_yatsi_hatirlatma', _yatsiHatirlatma);

    await prefs.setBool('pref_sahur_hatirlatma', _sahurHatirlatma);
    await prefs.setBool('pref_cuma_hatirlatma', _cumaHatirlatma);
    await prefs.setBool('pref_teheccud_alarm', _teheccudAlarmAktif);
    await prefs.setBool('pref_israk_alarm', _israkAlarmAktif);
    await prefs.setBool('pref_evvabin_alarm', _evvabinAlarmAktif);

    for (var key in _allAlarmKeys) {
      final defSound = _defaultSoundFor(key);
      final defaultSoundName = defSound['name']!;
      final defaultSoundAsset = defSound['asset']!;

      await prefs.setString(
        'pref_${key}_timing',
        _alarmTimings[key] ?? _defaultTimingFor(key),
      );
      await prefs.setString(
        'pref_${key}_days',
        _alarmDays[key] ?? _defaultDaysFor(key),
      );
      await prefs.setString(
        'pref_${key}_ses',
        _alarmSounds[key] ?? defaultSoundName,
      );
      await prefs.setString(
        'pref_${key}_ses_path',
        _alarmSoundPaths[key] ?? defaultSoundAsset,
      );
      await prefs.setString(
        'pref_${key}_target',
        _alarmTargets[key] ?? 'global',
      );
    }

    if (Platform.isAndroid) {
      try {
        await _ringtoneChannel.invokeMethod('scheduleAlarms');
      } catch (e) {
        debugPrint('Alarm kurma hatası: $e');
      }
    }
  }

  void _enableAllPrayerAlarms() {
    setState(() {
      _imsakEzanAktif = true;
      _gunesAlarmAktif = true;
      _ogleEzanAktif = true;
      _ikindiEzanAktif = true;
      _aksamEzanAktif = true;
      _yatsiEzanAktif = true;
      _israkAlarmAktif = true;
    });
    _saveSettings();
  }

  void _disableAllAlarms() {
    setState(() {
      _imsakEzanAktif = false;
      _gunesAlarmAktif = false;
      _ogleEzanAktif = false;
      _ikindiEzanAktif = false;
      _aksamEzanAktif = false;
      _yatsiEzanAktif = false;

      _imsakHatirlatma = false;
      _gunesHatirlatma = false;
      _ogleHatirlatma = false;
      _ikindiHatirlatma = false;
      _aksamHatirlatma = false;
      _yatsiHatirlatma = false;

      _sahurHatirlatma = false;
      _cumaHatirlatma = false;
      _teheccudAlarmAktif = false;
      _israkAlarmAktif = false;
      _evvabinAlarmAktif = false;
    });
    _saveSettings();
  }

  Future<void> _playAdhanPreview(String audioSource) async {
    try {
      if (_isPlayingPreview) {
        await _audioPlayer.stop();
        if (Platform.isAndroid) {
          await _ringtoneChannel.invokeMethod('stopSystemSound');
        }
        setState(() => _isPlayingPreview = false);
      } else {
        if (audioSource == 'vibration_only') {
          await HapticFeedback.vibrate();
          return;
        } else if (audioSource == 'system_alert') {
          if (Platform.isAndroid) {
            await _ringtoneChannel.invokeMethod('playDefaultNotification');
          } else {
            await SystemSound.play(SystemSoundType.alert);
          }
        } else if (audioSource == 'system_alarm') {
          if (Platform.isAndroid) {
            await _ringtoneChannel.invokeMethod('playDefaultAlarm');
          } else {
            await SystemSound.play(SystemSoundType.alert);
          }
        } else if (audioSource.startsWith('audio/')) {
          await _audioPlayer.play(AssetSource(audioSource));
        } else if (audioSource.startsWith('content://')) {
          if (Platform.isAndroid) {
            await _ringtoneChannel.invokeMethod('playDefaultAlarm');
          }
        } else {
          await _audioPlayer.play(DeviceFileSource(audioSource));
        }
        setState(() => _isPlayingPreview = true);
      }
    } catch (e) {
      debugPrint('Ses dinletme hatası: $e');
    }
  }

  Future<String?> _pickSystemRingtone() async {
    try {
      if (Platform.isAndroid) {
        final result = await _ringtoneChannel.invokeMethod('pickRingtone');
        if (result != null) {
          final uri = result['uri'] as String;
          final title = result['title'] as String;
          final displayName = '🔔 $title';

          final prefs = await SharedPreferences.getInstance();
          final currentList =
              prefs.getStringList('pref_custom_audio_files') ?? [];
          if (!currentList.contains(uri)) {
            currentList.add(uri);
            await prefs.setStringList('pref_custom_audio_files', currentList);
          }

          setState(() {
            if (!_ezanSesleri.any((element) => element['asset'] == uri)) {
              _ezanSesleri.add({'name': displayName, 'asset': uri});
            }
          });
          return displayName;
        }
      }
    } catch (e) {
      debugPrint('Sistem sesi seçme hatası: $e');
    }
    return null;
  }

  Future<void> _deleteCustomSound(String asset) async {
    final prefs = await SharedPreferences.getInstance();
    final currentList = prefs.getStringList('pref_custom_audio_files') ?? [];
    if (currentList.contains(asset)) {
      currentList.remove(asset);
      await prefs.setStringList('pref_custom_audio_files', currentList);
    }
    setState(() {
      _ezanSesleri.removeWhere((element) => element['asset'] == asset);
    });
  }

  Future<String?> _pickCustomAudioFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final path = result.files.single.path!;
        final fileName = result.files.single.name;
        final displayName = '📁 $fileName';

        final prefs = await SharedPreferences.getInstance();
        final currentList =
            prefs.getStringList('pref_custom_audio_files') ?? [];
        if (!currentList.contains(path)) {
          currentList.add(path);
          await prefs.setStringList('pref_custom_audio_files', currentList);
        }

        setState(() {
          if (!_ezanSesleri.any((element) => element['asset'] == path)) {
            _ezanSesleri.add({'name': displayName, 'asset': path});
          }
        });
        return displayName;
      }
    } catch (e) {
      debugPrint('Müzik seçme hatası: $e');
    }
    return null;
  }

  void _showAlarmEditDialog(String alarmKey, String title) {
    final activeTheme = ref.read(themeProvider);
    String selectedTiming =
        _alarmTimings[alarmKey] ?? _defaultTimingFor(alarmKey);
    String selectedDay = _alarmDays[alarmKey] ?? _defaultDaysFor(alarmKey);
    String selectedTarget = _alarmTargets[alarmKey] ?? 'global';
    String selectedSound =
        _alarmSounds[alarmKey] ?? _ezanSesleri.first['name']!;
    if (!_ezanSesleri.any((s) => s['name'] == selectedSound)) {
      selectedSound = _ezanSesleri.first['name']!;
    }

    final bool isAfterAlarm =
        alarmKey == 'israk' ||
        alarmKey == 'evvabin' ||
        alarmKey == 'gunes_hatirlatma';
    final List<String> timings = alarmKey == 'israk'
        ? [
            'Saat 10:00',
            'Saat 09:30',
            'Saat 10:30',
            '45 dk sonra',
            '30 dk sonra',
          ]
        : (isAfterAlarm
              ? [
                  '10 dk sonra',
                  '15 dk sonra',
                  '30 dk sonra',
                  '45 dk sonra',
                  '60 dk sonra',
                ]
              : [
                  'Vaktinde (0 dk)',
                  '15 dk önce',
                  '30 dk önce',
                  '45 dk önce',
                  '60 dk önce',
                  '90 dk önce',
                ]);
    if (!timings.contains(selectedTiming)) {
      timings.insert(0, selectedTiming);
    }
    final daysOptions = ['Her gün', 'Hafta içi', 'Hafta sonu', 'Sadece Cuma'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: activeTheme.cardBackground,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: activeTheme.cardBorder),
          ),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '⚙️ $title Ayarları',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: activeTheme.primaryAccent,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _audioPlayer.stop();
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // 1. Bildirim Zamanı
                Text(
                  '⏰ Bildirim Zamanı:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: activeTheme.textColor,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: timings.map((t) {
                    final isSel = selectedTiming == t;
                    return ChoiceChip(
                      label: Text(
                        t,
                        style: TextStyle(
                          fontSize: 11,
                          color: isSel
                              ? activeTheme.onPrimary
                              : activeTheme.textColor,
                        ),
                      ),
                      selected: isSel,
                      selectedColor: activeTheme.primaryAccent,
                      backgroundColor: activeTheme.cardBackground,
                      onSelected: (val) {
                        if (val) setModalState(() => selectedTiming = t);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),

                // 2. Günler
                Text(
                  '📅 Tekrarlama Günler:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: activeTheme.textColor,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: daysOptions.map((d) {
                    final isSel = selectedDay == d;
                    return ChoiceChip(
                      label: Text(
                        d,
                        style: TextStyle(
                          fontSize: 11,
                          color: isSel
                              ? activeTheme.onPrimary
                              : activeTheme.textColor,
                        ),
                      ),
                      selected: isSel,
                      selectedColor: activeTheme.primaryAccent,
                      backgroundColor: activeTheme.cardBackground,
                      onSelected: (val) {
                        if (val) setModalState(() => selectedDay = d);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),

                // 3. Çalma / Bildirim Yeri (Saat / Telefon Seçimi)
                Text(
                  '📍 Nereden Bildirim / Ses Gelsin:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: activeTheme.textColor,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    ('global', '🔄 Genel (${_shortModeLabel(_globalTargetMode)})'),
                    ('watch_only', '⌚ Sadece Saat (Tel Sessiz)'),
                    ('phone_only', '📱 Sadece Telefon (Sesli)'),
                    ('both', '⌚+📱 Saat + Telefon'),
                  ].map((opt) {
                    final isSel = selectedTarget == opt.$1;
                    return ChoiceChip(
                      label: Text(
                        opt.$2,
                        style: TextStyle(
                          fontSize: 11,
                          color: isSel
                              ? activeTheme.onPrimary
                              : activeTheme.textColor,
                        ),
                      ),
                      selected: isSel,
                      selectedColor: activeTheme.primaryAccent,
                      backgroundColor: activeTheme.cardBackground,
                      onSelected: (val) {
                        if (val) setModalState(() => selectedTarget = opt.$1);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),

                // 4. Bildirim & Alarm Sesi Seçimi
                if ((selectedTarget == 'global'
                        ? _globalTargetMode
                        : selectedTarget) ==
                    'watch_only')
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: activeTheme.primaryAccent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: activeTheme.primaryAccent.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.volume_off_rounded,
                          color: activeTheme.primaryAccent,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Sadece Akıllı Saat seçili olduğu için bu vakitte telefondan hiçbir ses çıkmaz. Telefondan ezan/alarm çalmasını isterseniz yukarıdan "Sadece Telefon" veya "Saat + Telefon" seçin.',
                            style: TextStyle(
                              fontSize: 11,
                              color: activeTheme.textColor,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '🔊 Telefon Ezan / Alarm Sesi:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: activeTheme.textColor,
                        fontSize: 13,
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        _isPlayingPreview
                            ? Icons.stop_circle_rounded
                            : Icons.play_circle_fill_rounded,
                        color: activeTheme.primaryAccent,
                        size: 26,
                      ),
                      tooltip: 'Sesi Dinle',
                      onPressed: () async {
                        final item = _ezanSesleri.firstWhere(
                          (element) => element['name'] == selectedSound,
                          orElse: () => _ezanSesleri.first,
                        );
                        await _playAdhanPreview(item['asset']!);
                        setModalState(() {});
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: activeTheme.cardBackground,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: activeTheme.cardBorder),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedSound,
                            isExpanded: true,
                            dropdownColor: activeTheme.cardBackground,
                            icon: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: activeTheme.primaryAccent,
                            ),
                            style: TextStyle(
                              color: activeTheme.textColor,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                            items: _ezanSesleri.map((s) {
                              return DropdownMenuItem<String>(
                                value: s['name'],
                                child: Text(
                                  s['name']!,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: activeTheme.textColor,
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) async {
                              if (val != null) {
                                if (_isPlayingPreview) {
                                  await _audioPlayer.stop();
                                  if (Platform.isAndroid) {
                                    await _ringtoneChannel.invokeMethod('stopSystemSound');
                                  }
                                  _isPlayingPreview = false;
                                }
                                setModalState(() => selectedSound = val);
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    if (!_builtInAssets.contains(
                      _ezanSesleri.firstWhere(
                        (element) => element['name'] == selectedSound,
                        orElse: () => _ezanSesleri.first,
                      )['asset'],
                    )) ...[
                      const SizedBox(width: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.red.withValues(alpha: 0.3),
                          ),
                        ),
                        child: IconButton(
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: Colors.red,
                            size: 22,
                          ),
                          tooltip: 'Özel Sesi Sil',
                          onPressed: () async {
                            final item = _ezanSesleri.firstWhere(
                              (element) => element['name'] == selectedSound,
                            );
                            await _deleteCustomSound(item['asset']!);
                            setModalState(() {
                              selectedSound = _ezanSesleri.first['name']!;
                            });
                          },
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),

                // Telefondan Müzik / Ses Seç Butonu
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: Icon(
                          Icons.folder_open_rounded,
                          color: activeTheme.primaryAccent,
                          size: 16,
                        ),
                        label: Text(
                          '📂 Müzik/Ses',
                          style: TextStyle(
                            color: activeTheme.primaryAccent,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: activeTheme.primaryAccent),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          minimumSize: const Size(double.infinity, 42),
                        ),
                        onPressed: () async {
                          final newSoundName = await _pickCustomAudioFile();
                          if (newSoundName != null) {
                            setModalState(() {
                              selectedSound = newSoundName;
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: Icon(
                          Icons.notifications_active_outlined,
                          color: activeTheme.primaryAccent,
                          size: 16,
                        ),
                        label: Text(
                          '🔔 Alarm Sesi',
                          style: TextStyle(
                            color: activeTheme.primaryAccent,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: activeTheme.primaryAccent),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          minimumSize: const Size(double.infinity, 42),
                        ),
                        onPressed: () async {
                          final newSoundName = await _pickSystemRingtone();
                          if (newSoundName != null) {
                            setModalState(() {
                              selectedSound = newSoundName;
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Kaydet Butonu
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                    label: const Text(
                      'Ayarları Kaydet',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: activeTheme.primaryAccent,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      _audioPlayer.stop();
                      if (Platform.isAndroid) {
                        _ringtoneChannel.invokeMethod('stopSystemSound');
                      }
                      setState(() {
                        _alarmTimings[alarmKey] = selectedTiming;
                        _alarmDays[alarmKey] = selectedDay;
                        _alarmTargets[alarmKey] = selectedTarget;
                        _alarmSounds[alarmKey] = selectedSound;

                        final asset = _ezanSesleri.firstWhere(
                          (element) => element['name'] == selectedSound,
                          orElse: () => _ezanSesleri.first,
                        )['asset']!;
                        _alarmSoundPaths[alarmKey] = asset;
                      });
                      _saveSettings();
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('$title ayarları güncellendi!'),
                          backgroundColor: activeTheme.primaryAccent,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).whenComplete(() {
      _audioPlayer.stop();
      if (Platform.isAndroid) {
        _ringtoneChannel.invokeMethod('stopSystemSound');
      }
      if (mounted) {
        setState(() => _isPlayingPreview = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeTheme = ref.watch(themeProvider);

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 20.0),
      decoration: BoxDecoration(
        color: activeTheme.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: activeTheme.cardBorder),
      ),
      child: Material(
        color: Colors.transparent,
        child: Column(
          children: [
            // Tutamaç
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: activeTheme.textColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Üst Bar (Başlık ve Kapat)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Bildirim & Alarm Ayarları',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: activeTheme.textColor,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Aksiyon Butonları (Tümünü Kapat & Test Bildirimi)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(
                      Icons.check_circle_outline_rounded,
                      color: Color(0xFF10B981),
                      size: 15,
                    ),
                    label: const Text(
                      'Tüm Vakitleri Aç',
                      style: TextStyle(
                        color: Color(0xFF10B981),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF10B981)),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: _enableAllPrayerAlarms,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(
                      Icons.notifications_off_outlined,
                      color: Colors.redAccent,
                      size: 15,
                    ),
                    label: const Text(
                      'Tümünü Kapat',
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.redAccent),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: _disableAllAlarms,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: Icon(
                      Icons.notifications_active_rounded,
                      color: activeTheme.onPrimary,
                      size: 15,
                    ),
                    label: Text(
                      '🔔 Test Bildirimi',
                      style: TextStyle(
                        color: activeTheme.onPrimary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: activeTheme.primaryAccent,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () async {
                      String usedMode = _globalTargetMode;
                      if (Platform.isAndroid) {
                        try {
                          final res = await _ringtoneChannel.invokeMethod(
                            'triggerTestAlarm',
                          );
                          if (res is String) usedMode = res;
                        } catch (_) {
                          if (_globalTargetMode != 'watch_only') {
                            await NotificationService().sendTestNotification();
                          }
                        }
                      } else if (_globalTargetMode != 'watch_only') {
                        await NotificationService().sendTestNotification();
                      }
                      if (context.mounted) {
                        final snackText = switch (usedMode) {
                          'phone_only' =>
                            '📱 Sadece Telefon modunda sesli test başlatıldı! Durdurmak için bildirimdeki "Sesi Durdur"a dokunun.',
                          'both' =>
                            '⌚+📱 Telefon sesi başlatıldı! Saatte de görmek için şimdi ekranı KİLİTLEYİN (8 sn içinde saate de düşecektir).',
                          _ =>
                            '🔇 Telefon SESSİZ modda! Şimdi telefon ekranını KİLİTLEYİN; 8 sn içinde telefondan ses çıkmadan sadece saatinize bildirim gelecektir.',
                        };
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            duration: const Duration(seconds: 7),
                            content: Text(snackText),
                            backgroundColor: activeTheme.primaryAccent,
                          ),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Cihaz Hedefi Seçici Kartı (Sadece Saat / Sadece Telefon / İkisi Birden)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: activeTheme.primaryAccent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: activeTheme.primaryAccent.withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.devices_other_rounded,
                        color: activeTheme.primaryAccent,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Alarm Kurulduğunda Nereden Uyarsın?',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: activeTheme.textColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _buildTargetModeButton(
                        activeTheme: activeTheme,
                        mode: 'watch_only',
                        icon: Icons.watch_rounded,
                        title: 'Sadece Saat',
                        subtitle: 'Tel Sessiz',
                      ),
                      const SizedBox(width: 6),
                      _buildTargetModeButton(
                        activeTheme: activeTheme,
                        mode: 'phone_only',
                        icon: Icons.smartphone_rounded,
                        title: 'Sadece Tel',
                        subtitle: 'Sesli Alarm',
                      ),
                      const SizedBox(width: 6),
                      _buildTargetModeButton(
                        activeTheme: activeTheme,
                        mode: 'both',
                        icon: Icons.phonelink_ring_rounded,
                        title: 'İkisi Birden',
                        subtitle: 'Saat + Tel',
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _globalTargetMode == 'watch_only'
                        ? '🔇 Telefondan hiçbir ezan/uyarı sesi çıkmaz; yalnızca akıllı saatinize titreşimli bildirim gider. (Mi Fitness / Zepp / Huawei Health > Uygulama Bildirimleri > Huzur Vaktim izni açık olmalıdır.)'
                        : (_globalTargetMode == 'phone_only'
                              ? '🔊 Seçtiğiniz ezan veya alarm sesi yalnızca telefondan çalar.'
                              : '⌚+🔊 Hem telefondan seçtiğiniz ezan/alarm sesi çalar hem de akıllı saatinize bildirim gider.'),
                    style: TextStyle(
                      fontSize: 10.2,
                      color: activeTheme.textColor.withValues(alpha: 0.85),
                      height: 1.28,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // --- BÖLÜM 1: EZAN ALARMLARI ---
                    _buildSectionTitle(activeTheme, 'Ezan Alarmları'),

                    _buildAlarmTile(
                      activeTheme: activeTheme,
                      alarmKey: 'imsak',
                      title: 'İmsak Ezanı',
                      defaultSubtitle: 'Her gün • Standart Ezan Sesi',
                      icon: Icons.wb_twilight_rounded,
                      value: _imsakEzanAktif,
                      onChanged: (val) {
                        setState(() => _imsakEzanAktif = val);
                        _saveSettings();
                      },
                    ),
                    _buildAlarmTile(
                      activeTheme: activeTheme,
                      alarmKey: 'gunes',
                      title: 'Güneş Doğuş Alarmı',
                      defaultSubtitle: 'Her gün • Kerahat Çıkışı Uyarısı',
                      icon: Icons.wb_sunny_rounded,
                      value: _gunesAlarmAktif,
                      onChanged: (val) {
                        setState(() => _gunesAlarmAktif = val);
                        _saveSettings();
                      },
                    ),
                    _buildAlarmTile(
                      activeTheme: activeTheme,
                      alarmKey: 'ogle',
                      title: 'Öğle Ezanı',
                      defaultSubtitle: 'Her gün • Standart Ezan Sesi',
                      icon: Icons.wb_sunny_outlined,
                      value: _ogleEzanAktif,
                      onChanged: (val) {
                        setState(() => _ogleEzanAktif = val);
                        _saveSettings();
                      },
                    ),
                    _buildAlarmTile(
                      activeTheme: activeTheme,
                      alarmKey: 'ikindi',
                      title: 'İkindi Ezanı',
                      defaultSubtitle: 'Her gün • Standart Ezan Sesi',
                      icon: Icons.wb_sunny_outlined,
                      value: _ikindiEzanAktif,
                      onChanged: (val) {
                        setState(() => _ikindiEzanAktif = val);
                        _saveSettings();
                      },
                    ),
                    _buildAlarmTile(
                      activeTheme: activeTheme,
                      alarmKey: 'aksam',
                      title: 'Akşam Ezanı',
                      defaultSubtitle: 'Her gün • Standart Ezan Sesi',
                      icon: Icons.nights_stay_outlined,
                      value: _aksamEzanAktif,
                      onChanged: (val) {
                        setState(() => _aksamEzanAktif = val);
                        _saveSettings();
                      },
                    ),
                    _buildAlarmTile(
                      activeTheme: activeTheme,
                      alarmKey: 'yatsi',
                      title: 'Yatsı Ezanı',
                      defaultSubtitle: 'Her gün • Standart Ezan Sesi',
                      icon: Icons.bedtime_rounded,
                      value: _yatsiEzanAktif,
                      onChanged: (val) {
                        setState(() => _yatsiEzanAktif = val);
                        _saveSettings();
                      },
                    ),
                    const SizedBox(height: 20),

                    // --- BÖLÜM 2: VAKİT ÇIKMADAN HATIRLATMALAR ---
                    _buildSectionTitle(
                      activeTheme,
                      'Vakit Çıkmadan Hatırlatmalar',
                    ),

                    _buildAlarmTile(
                      activeTheme: activeTheme,
                      alarmKey: 'imsak_hatirlatma',
                      title: 'Sabah (İmsak) Vakti Çıkmadan',
                      defaultSubtitle: 'Güneş doğmadan • 30dk önce • Her gün',
                      icon: Icons.access_alarm_rounded,
                      value: _imsakHatirlatma,
                      onChanged: (val) {
                        setState(() => _imsakHatirlatma = val);
                        _saveSettings();
                      },
                    ),
                    _buildAlarmTile(
                      activeTheme: activeTheme,
                      alarmKey: 'gunes_hatirlatma',
                      title: 'Güneş (Kerahat) Çıkmadan',
                      defaultSubtitle: 'Kerahat çıkışına • 15dk kala • Her gün',
                      icon: Icons.wb_sunny_outlined,
                      value: _gunesHatirlatma,
                      onChanged: (val) {
                        setState(() => _gunesHatirlatma = val);
                        _saveSettings();
                      },
                    ),
                    _buildAlarmTile(
                      activeTheme: activeTheme,
                      alarmKey: 'ogle_hatirlatma',
                      title: 'Öğle Vakti Çıkmadan',
                      defaultSubtitle: 'İkindiye • 30dk kala • Her gün',
                      icon: Icons.access_alarm_rounded,
                      value: _ogleHatirlatma,
                      onChanged: (val) {
                        setState(() => _ogleHatirlatma = val);
                        _saveSettings();
                      },
                    ),
                    _buildAlarmTile(
                      activeTheme: activeTheme,
                      alarmKey: 'ikindi_hatirlatma',
                      title: 'İkindi Vakti Çıkmadan',
                      defaultSubtitle: 'Akşama • 30dk kala • Her gün',
                      icon: Icons.access_alarm_rounded,
                      value: _ikindiHatirlatma,
                      onChanged: (val) {
                        setState(() => _ikindiHatirlatma = val);
                        _saveSettings();
                      },
                    ),
                    _buildAlarmTile(
                      activeTheme: activeTheme,
                      alarmKey: 'aksam_hatirlatma',
                      title: 'Akşam Vakti Çıkmadan',
                      defaultSubtitle: 'Yatsıya • 30dk kala • Her gün',
                      icon: Icons.access_alarm_rounded,
                      value: _aksamHatirlatma,
                      onChanged: (val) {
                        setState(() => _aksamHatirlatma = val);
                        _saveSettings();
                      },
                    ),
                    _buildAlarmTile(
                      activeTheme: activeTheme,
                      alarmKey: 'yatsi_hatirlatma',
                      title: 'Yatsı Vakti Çıkmadan',
                      defaultSubtitle:
                          'Gece yarısına / İmsaka • 45dk kala • Her gün',
                      icon: Icons.access_alarm_rounded,
                      value: _yatsiHatirlatma,
                      onChanged: (val) {
                        setState(() => _yatsiHatirlatma = val);
                        _saveSettings();
                      },
                    ),
                    const SizedBox(height: 20),

                    // --- BÖLÜM 3: DİĞER HATIRLATMALAR ---
                    _buildSectionTitle(activeTheme, 'Diğer Hatırlatmalar'),

                    _buildAlarmTile(
                      activeTheme: activeTheme,
                      alarmKey: 'sahur',
                      title: 'Sahur Vakti',
                      defaultSubtitle: 'İmsak • 90dk önce • Her gün • Bip',
                      icon: Icons.volume_up_rounded,
                      value: _sahurHatirlatma,
                      onChanged: (val) {
                        setState(() => _sahurHatirlatma = val);
                        _saveSettings();
                      },
                    ),
                    _buildAlarmTile(
                      activeTheme: activeTheme,
                      alarmKey: 'cuma',
                      title: 'Cuma Namazı Hatırlatması',
                      defaultSubtitle: 'Öğle • 30dk önce • Cuma günleri',
                      icon: Icons.volume_up_rounded,
                      value: _cumaHatirlatma,
                      onChanged: (val) {
                        setState(() => _cumaHatirlatma = val);
                        _saveSettings();
                      },
                    ),
                    _buildAlarmTile(
                      activeTheme: activeTheme,
                      alarmKey: 'teheccud',
                      title: 'Teheccüd Namazı',
                      defaultSubtitle: 'İmsak • 45dk önce • Her gün',
                      icon: Icons.nightlight_round,
                      value: _teheccudAlarmAktif,
                      onChanged: (val) {
                        setState(() => _teheccudAlarmAktif = val);
                        _saveSettings();
                      },
                    ),
                    _buildAlarmTile(
                      activeTheme: activeTheme,
                      alarmKey: 'israk',
                      title: 'Kuşluk (Duhâ) & İşrak Namazı',
                      defaultSubtitle:
                          'Saat 10:00 • Her gün • Akıllı Saat & Telefon',
                      icon: Icons.watch_rounded,
                      value: _israkAlarmAktif,
                      onChanged: (val) {
                        setState(() => _israkAlarmAktif = val);
                        _saveSettings();
                      },
                    ),
                    _buildAlarmTile(
                      activeTheme: activeTheme,
                      alarmKey: 'evvabin',
                      title: 'Evvâbîn Namazı',
                      defaultSubtitle: 'Akşam • 10dk sonra • Her gün',
                      icon: Icons.wb_twilight_rounded,
                      value: _evvabinAlarmAktif,
                      onChanged: (val) {
                        setState(() => _evvabinAlarmAktif = val);
                        _saveSettings();
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTargetModeButton({
    required dynamic activeTheme,
    required String mode,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final bool isSelected = _globalTargetMode == mode;
    return Expanded(
      child: InkWell(
        onTap: () => _setGlobalTargetMode(mode),
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
          decoration: BoxDecoration(
            color: isSelected
                ? activeTheme.primaryAccent
                : activeTheme.cardBackground,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected
                  ? activeTheme.primaryAccent
                  : activeTheme.cardBorder,
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 17,
                color: isSelected
                    ? activeTheme.onPrimary
                    : activeTheme.primaryAccent,
              ),
              const SizedBox(height: 2),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isSelected
                      ? activeTheme.onPrimary
                      : activeTheme.textColor,
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 9.5,
                  color: isSelected
                      ? activeTheme.onPrimary.withValues(alpha: 0.85)
                      : activeTheme.subtitleColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(dynamic activeTheme, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 15.5,
          fontWeight: FontWeight.bold,
          color: activeTheme.textColor,
        ),
      ),
    );
  }

  Widget _buildAlarmTile({
    required dynamic activeTheme,
    required String alarmKey,
    required String title,
    required String defaultSubtitle,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final timingStr = _alarmTimings[alarmKey];
    final dayStr = _alarmDays[alarmKey];
    final soundStr = _alarmSounds[alarmKey];
    final effectiveTarget = _effectiveTargetFor(alarmKey);

    String subtitle = defaultSubtitle;
    if (timingStr != null || dayStr != null || soundStr != null) {
      final targetBadge = switch (effectiveTarget) {
        'watch_only' => '⌚ Sadece Saat (Tel Sessiz)',
        'phone_only' => '📱 Tel: ${soundStr ?? "Standart Ses"}',
        _ => '⌚+📱 ${soundStr ?? "Standart Ses"}',
      };
      subtitle =
          '${dayStr ?? "Her gün"} • ${timingStr ?? "Vaktinde"} • $targetBadge';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: activeTheme.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: activeTheme.cardBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: activeTheme.primaryAccent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: activeTheme.primaryAccent, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: InkWell(
              onTap: () => _showAlarmEditDialog(alarmKey, title),
              borderRadius: BorderRadius.circular(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: activeTheme.textColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.edit_note_rounded,
                        size: 16,
                        color: activeTheme.primaryAccent,
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: activeTheme.subtitleColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Switch(
            value: value,
            activeTrackColor: activeTheme.primaryAccent,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
