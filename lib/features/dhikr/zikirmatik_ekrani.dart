import 'dart:convert';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/theme_provider.dart';

class ZikirmatikEkrani extends ConsumerStatefulWidget {
  const ZikirmatikEkrani({super.key});

  @override
  ConsumerState<ZikirmatikEkrani> createState() => _ZikirmatikEkraniState();
}

class _ZikirmatikEkraniState extends ConsumerState<ZikirmatikEkrani> {
  int _counter = 0;
  int _target = 33;
  int _totalCount = 0;
  bool _soundEnabled = true;
  String _activeZikirName = 'Sübhanallah';

  // Hızlı ardışık çekimlerde sesin kesilmemesi için çoklu düşük gecikmeli oynatıcı havuzu
  final List<AudioPlayer> _beadPlayers = List.generate(4, (_) => AudioPlayer());
  final AudioPlayer _imamePlayer = AudioPlayer();
  int _beadPoolIndex = 0;

  final List<Map<String, dynamic>> _presetZikirs = [
    {
      'name': 'Sübhanallah',
      'arabic': 'سُبْحَانَ اللَّهِ',
      'target': 33,
      'isCustom': false,
    },
    {
      'name': 'Elhamdülillah',
      'arabic': 'الْحَمْدُ لِلَّهِ',
      'target': 33,
      'isCustom': false,
    },
    {
      'name': 'Allahu Ekber',
      'arabic': 'اللَّهُ أَكْبَرُ',
      'target': 33,
      'isCustom': false,
    },
    {
      'name': 'Lâ ilâhe illallâh',
      'arabic': 'لَا إِلٰهَ إِلَّا اللَّهُ',
      'target': 100,
      'isCustom': false,
    },
    {
      'name': 'Estagfirullah',
      'arabic': 'أَسْتَغْفِرُ اللَّهَ',
      'target': 100,
      'isCustom': false,
    },
    {
      'name': 'Salavat-ı Şerife',
      'arabic': 'اللَّهُمَّ صَلِّ عَلَىٰ سَيِّدِنَا مُحَمَّدٍ',
      'target': 100,
      'isCustom': false,
    },
  ];

  List<Map<String, dynamic>> _customZikirs = [];

  @override
  void initState() {
    super.initState();
    _initTasbihAudio();
    _loadState();
  }

  Future<void> _initTasbihAudio() async {
    try {
      final audioContext = AudioContext(
        android: const AudioContextAndroid(
          isSpeakerphoneOn: false,
          stayAwake: false,
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.media,
          audioFocus: AndroidAudioFocus.none,
        ),
      );

      for (final player in _beadPlayers) {
        if (!kIsWeb) {
          await player.setAudioContext(audioContext);
          await player.setPlayerMode(PlayerMode.lowLatency);
        }
        await player.setReleaseMode(ReleaseMode.stop);
        await player.setVolume(1.0);
        await player.setSource(AssetSource('audio/tesbih_tane.wav'));
      }

      if (!kIsWeb) {
        await _imamePlayer.setAudioContext(audioContext);
        await _imamePlayer.setPlayerMode(PlayerMode.lowLatency);
      }
      await _imamePlayer.setReleaseMode(ReleaseMode.stop);
      await _imamePlayer.setVolume(1.0);
      await _imamePlayer.setSource(AssetSource('audio/tesbih_imame.wav'));
    } catch (e) {
      debugPrint('Tesbih sesi başlatma hatası: $e');
    }
  }

  Future<void> _playTasbihSound({required bool isImame}) async {
    try {
      if (isImame) {
        await _imamePlayer.stop();
        await _imamePlayer.play(
          AssetSource('audio/tesbih_imame.wav'),
          volume: 1.0,
          mode: kIsWeb ? PlayerMode.mediaPlayer : PlayerMode.lowLatency,
        );
      } else {
        final player = _beadPlayers[_beadPoolIndex];
        _beadPoolIndex = (_beadPoolIndex + 1) % _beadPlayers.length;
        await player.stop();
        await player.play(
          AssetSource('audio/tesbih_tane.wav'),
          volume: 1.0,
          mode: kIsWeb ? PlayerMode.mediaPlayer : PlayerMode.lowLatency,
        );
      }
    } catch (e) {
      debugPrint('Tesbih sesi çalma hatası: $e');
    }
  }

  @override
  void dispose() {
    for (final player in _beadPlayers) {
      player.dispose();
    }
    _imamePlayer.dispose();
    super.dispose();
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    final customZikirsJson = prefs.getString('custom_zikirs');
    List<Map<String, dynamic>> loadedCustoms = [];
    if (customZikirsJson != null && customZikirsJson.isNotEmpty) {
      try {
        final List decoded = jsonDecode(customZikirsJson);
        loadedCustoms = decoded
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      } catch (e) {
        debugPrint("Özel zikirler yüklenirken hata: $e");
      }
    }

    setState(() {
      _customZikirs = loadedCustoms;
      _counter = prefs.getInt('zikir_counter') ?? 0;
      _target = prefs.getInt('zikir_target') ?? 33;
      _totalCount = prefs.getInt('zikir_total') ?? 0;
      _soundEnabled = prefs.getBool('zikir_sound') ?? true;
      _activeZikirName = prefs.getString('zikir_name') ?? 'Sübhanallah';
    });
  }

  Future<void> _saveState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('zikir_counter', _counter);
    await prefs.setInt('zikir_target', _target);
    await prefs.setInt('zikir_total', _totalCount);
    await prefs.setBool('zikir_sound', _soundEnabled);
    await prefs.setString('zikir_name', _activeZikirName);
    await prefs.setString('custom_zikirs', jsonEncode(_customZikirs));
  }

  void _increment() {
    final nextCount = _counter + 1;
    final hitTarget = _target > 0 && (nextCount % _target == 0);

    if (_soundEnabled) {
      _playTasbihSound(isImame: hitTarget);
      HapticFeedback.selectionClick();
    } else {
      HapticFeedback.lightImpact();
    }
    setState(() {
      _counter = nextCount;
      _totalCount++;
    });

    if (hitTarget) {
      HapticFeedback.vibrate();
    }
    _saveState();
  }

  void _resetCounterOnly() {
    HapticFeedback.mediumImpact();
    setState(() {
      _counter = 0;
    });
    _saveState();
  }

  void _resetAllStats() {
    HapticFeedback.heavyImpact();
    setState(() {
      _counter = 0;
      _totalCount = 0;
    });
    _saveState();
  }

  List<Map<String, dynamic>> get _allZikirs => [
    ..._presetZikirs,
    ..._customZikirs,
  ];

  Map<String, dynamic>? get _currentZikirData {
    final list = _allZikirs;
    try {
      return list.firstWhere((element) => element['name'] == _activeZikirName);
    } catch (_) {
      return list.isNotEmpty ? list.first : null;
    }
  }

  void _addCustomZikir() {
    final nameController = TextEditingController();
    final arabicController = TextEditingController();
    final targetController = TextEditingController(text: '100');
    final activeTheme = ref.read(themeProvider);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: activeTheme.cardBackground,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: activeTheme.cardBorder),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '✨ Özel Zikir Ekle',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: activeTheme.primaryAccent,
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.close_rounded,
                      color: activeTheme.subtitleColor,
                    ),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: nameController,
                style: TextStyle(color: activeTheme.textColor),
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Zikir Adı (Türkçe)',
                  labelStyle: TextStyle(color: activeTheme.subtitleColor),
                  hintText: 'Örn: Ya Şâfî, İstiğfar...',
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: activeTheme.cardBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: activeTheme.primaryAccent,
                      width: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: arabicController,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  color: activeTheme.primaryAccent,
                  fontSize: 16,
                ),
                decoration: InputDecoration(
                  labelText: 'Arapça Okunuşu (İsteğe Bağlı)',
                  labelStyle: TextStyle(color: activeTheme.subtitleColor),
                  hintText: 'يا الله',
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: activeTheme.cardBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: activeTheme.primaryAccent,
                      width: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: targetController,
                keyboardType: TextInputType.number,
                style: TextStyle(color: activeTheme.textColor),
                decoration: InputDecoration(
                  labelText: 'Hedef Sayısı',
                  labelStyle: TextStyle(color: activeTheme.subtitleColor),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: activeTheme.cardBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: activeTheme.primaryAccent,
                      width: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [33, 99, 100, 500, 1000, 9999].map((cnt) {
                  return ActionChip(
                    label: Text('$cnt'),
                    backgroundColor: activeTheme.cardBackground,
                    labelStyle: TextStyle(
                      color: activeTheme.primaryAccent,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                    side: BorderSide(
                      color: activeTheme.primaryAccent.withValues(alpha: 0.5),
                    ),
                    onPressed: () {
                      targetController.text = '$cnt';
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.check_rounded, color: Colors.black87),
                label: const Text(
                  'Zikri Kaydet & Başla',
                  style: TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: activeTheme.primaryAccent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  final name = nameController.text.trim();
                  final arabic = arabicController.text.trim();
                  final target =
                      int.tryParse(targetController.text.trim()) ?? 100;
                  if (name.isNotEmpty) {
                    setState(() {
                      final newZikir = {
                        'name': name,
                        'arabic': arabic.isNotEmpty ? arabic : name,
                        'target': target,
                        'isCustom': true,
                      };
                      _customZikirs.add(newZikir);
                      _activeZikirName = name;
                      _target = target;
                      _counter = 0;
                    });
                    _saveState();
                    Navigator.pop(ctx);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _editCurrentTarget() {
    final targetController = TextEditingController(text: '$_target');
    final activeTheme = ref.read(themeProvider);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: activeTheme.cardBackground,
        title: Text(
          'Hedef Sayısını Düzenle',
          style: TextStyle(color: activeTheme.primaryAccent, fontSize: 16),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: targetController,
              keyboardType: TextInputType.number,
              style: TextStyle(color: activeTheme.textColor),
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Yeni Hedef',
                labelStyle: TextStyle(color: activeTheme.subtitleColor),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: activeTheme.cardBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: activeTheme.primaryAccent,
                    width: 2,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              children: [33, 99, 100, 500, 1000].map((cnt) {
                return ActionChip(
                  label: Text('$cnt'),
                  backgroundColor: activeTheme.cardBackground,
                  labelStyle: TextStyle(
                    color: activeTheme.primaryAccent,
                    fontSize: 11,
                  ),
                  side: BorderSide(
                    color: activeTheme.primaryAccent.withValues(alpha: 0.4),
                  ),
                  onPressed: () => targetController.text = '$cnt',
                );
              }).toList(),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'İptal',
              style: TextStyle(color: activeTheme.subtitleColor),
            ),
          ),
          TextButton(
            onPressed: () {
              final newTarget = int.tryParse(targetController.text.trim());
              if (newTarget != null && newTarget > 0) {
                setState(() {
                  _target = newTarget;
                });
                _saveState();
                Navigator.pop(ctx);
              }
            },
            child: Text(
              'Güncelle',
              style: TextStyle(
                color: activeTheme.primaryAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _deleteCustomZikir(String zikirName) {
    final activeTheme = ref.read(themeProvider);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: activeTheme.cardBackground,
        title: Text(
          'Zikri Sil',
          style: TextStyle(color: activeTheme.primaryAccent),
        ),
        content: Text(
          '"$zikirName" zikrini silmek istediğinize emin misiniz?',
          style: TextStyle(color: activeTheme.textColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'İptal',
              style: TextStyle(color: activeTheme.subtitleColor),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _customZikirs.removeWhere((item) => item['name'] == zikirName);
                if (_activeZikirName == zikirName) {
                  _activeZikirName = _presetZikirs.first['name'];
                  _target = _presetZikirs.first['target'];
                  _counter = 0;
                }
              });
              _saveState();
            },
            child: const Text(
              'Sil',
              style: TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeTheme = ref.watch(themeProvider);
    final progress = _target > 0 ? (_counter / _target).clamp(0.0, 1.0) : 0.0;
    final allZikirsList = _allZikirs;
    final currentZikir = _currentZikirData;
    final arabicText = currentZikir?['arabic'] ?? _activeZikirName;

    return Container(
      color: activeTheme.backgroundColor,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            'Akıllı Zikirmatik',
            style: TextStyle(
              color: activeTheme.textColor,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(color: activeTheme.textColor),
          actions: [
            IconButton(
              icon: Icon(
                _soundEnabled
                    ? Icons.volume_up_rounded
                    : Icons.volume_off_rounded,
                color: _soundEnabled
                    ? activeTheme.primaryAccent
                    : activeTheme.subtitleColor,
              ),
              tooltip: _soundEnabled
                  ? 'Tesbih Sesini Kapat'
                  : 'Tesbih Sesini Aç',
              onPressed: () {
                setState(() {
                  _soundEnabled = !_soundEnabled;
                });
                if (_soundEnabled) {
                  _playTasbihSound(isImame: false);
                }
                _saveState();
              },
            ),
            IconButton(
              icon: Icon(
                Icons.refresh_rounded,
                color: activeTheme.primaryAccent,
              ),
              tooltip: 'Tümünü Sıfırla',
              onPressed: _resetAllStats,
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Zikir Seçim Çipleri (Arapça Destekli Hazır Zikirler + Özel Zikirler)
              SizedBox(
                height: 42,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: allZikirsList.length + 1,
                  itemBuilder: (context, index) {
                    if (index == allZikirsList.length) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ActionChip(
                          avatar: Icon(
                            Icons.add_circle_outline_rounded,
                            color: activeTheme.primaryAccent,
                            size: 18,
                          ),
                          label: Text(
                            '＋ Özel Zikir Ekle',
                            style: TextStyle(
                              color: activeTheme.primaryAccent,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          backgroundColor: activeTheme.cardBackground,
                          side: BorderSide(
                            color: activeTheme.primaryAccent,
                            width: 1.5,
                          ),
                          onPressed: _addCustomZikir,
                        ),
                      );
                    }

                    final item = allZikirsList[index];
                    final isSelected = item['name'] == _activeZikirName;
                    final isCustom = item['isCustom'] == true;
                    final itemArabic = item['arabic'] ?? '';

                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: GestureDetector(
                        onLongPress: isCustom
                            ? () => _deleteCustomZikir(item['name'])
                            : null,
                        child: ChoiceChip(
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(item['name']),
                              if (itemArabic.isNotEmpty &&
                                  itemArabic != item['name']) ...[
                                const SizedBox(width: 4),
                                Text(
                                  '($itemArabic)',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isSelected
                                        ? Colors.black87
                                        : activeTheme.primaryAccent,
                                  ),
                                ),
                              ],
                              if (isCustom) ...[
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.bookmark_rounded,
                                  size: 12,
                                  color: isSelected
                                      ? Colors.black87
                                      : activeTheme.primaryAccent,
                                ),
                              ],
                            ],
                          ),
                          selected: isSelected,
                          selectedColor: activeTheme.primaryAccent,
                          backgroundColor: activeTheme.cardBackground,
                          labelStyle: TextStyle(
                            color: isSelected
                                ? Colors.black87
                                : activeTheme.textColor,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            fontSize: 12,
                          ),
                          side: BorderSide(
                            color: isSelected
                                ? activeTheme.primaryAccent
                                : activeTheme.cardBorder,
                          ),
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                _activeZikirName = item['name'];
                                _target = item['target'];
                                _counter = 0;
                              });
                              _saveState();
                            }
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Aktif Zikir Kartı & Arapça Hat & Hedef / Toplam Göstergesi
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: activeTheme.cardBackground,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: activeTheme.cardBorder),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Arapça İmla Metni
                          if (arabicText.isNotEmpty) ...[
                            Text(
                              arabicText,
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: activeTheme.primaryAccent,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                          ],
                          Text(
                            _activeZikirName,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: activeTheme.textColor,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Text(
                                'Hedef: $_target',
                                style: TextStyle(
                                  color: activeTheme.subtitleColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '  •  ',
                                style: TextStyle(
                                  color: activeTheme.subtitleColor,
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                'Toplam Çekilen: $_totalCount',
                                style: TextStyle(
                                  color: activeTheme.primaryAccent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Tooltip(
                                message: 'Toplamı Sıfırla',
                                child: InkWell(
                                  onTap: _resetAllStats,
                                  child: Icon(
                                    Icons.refresh_rounded,
                                    size: 14,
                                    color: activeTheme.primaryAccent,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.edit_outlined,
                        color: activeTheme.primaryAccent,
                        size: 22,
                      ),
                      tooltip: 'Hedefi Değiştir',
                      onPressed: _editCurrentTarget,
                    ),
                  ],
                ),
              ),
              const Spacer(),

              // Büyük Dairesel Zikirmatik Butonu
              Center(
                child: GestureDetector(
                  onTap: _increment,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 220,
                        height: 220,
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 10,
                          backgroundColor: activeTheme.textColor.withValues(
                            alpha: 0.08,
                          ),
                          color: activeTheme.primaryAccent,
                        ),
                      ),
                      Container(
                        width: 190,
                        height: 190,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: activeTheme.cardBackground,
                          border: Border.all(
                            color: activeTheme.primaryAccent,
                            width: 2,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$_counter',
                              style: TextStyle(
                                fontSize: 52,
                                fontWeight: FontWeight.bold,
                                color: activeTheme.primaryAccent,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'ÇEKMEK İÇİN DOKUN',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: activeTheme.subtitleColor,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),

              // Çift Hızlı Sıfırlama Butonları (Sayacı Sıfırla (0) & Tümünü Sıfırla (0 & Toplam: 0))
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: Icon(
                        Icons.rotate_left_rounded,
                        color: activeTheme.primaryAccent,
                        size: 16,
                      ),
                      label: Text(
                        'Sayacı Sıfırla (0)',
                        style: TextStyle(
                          color: activeTheme.primaryAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        side: BorderSide(
                          color: activeTheme.primaryAccent.withValues(
                            alpha: 0.6,
                          ),
                          width: 1.4,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _resetCounterOnly,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(
                        Icons.delete_forever_rounded,
                        color: Colors.redAccent,
                        size: 16,
                      ),
                      label: const Text(
                        'Tümünü Sıfırla (0)',
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        side: const BorderSide(
                          color: Colors.redAccent,
                          width: 1.4,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _resetAllStats,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Hedef Durumu
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Hedefe Ulaşıldı Mı? ',
                    style: TextStyle(
                      color: activeTheme.subtitleColor,
                      fontSize: 12,
                    ),
                  ),
                  Icon(
                    _counter >= _target
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: _counter >= _target
                        ? Colors.greenAccent
                        : activeTheme.subtitleColor,
                    size: 18,
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
