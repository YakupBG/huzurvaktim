import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/theme_provider.dart';

class KazaTakipEkrani extends ConsumerStatefulWidget {
  const KazaTakipEkrani({super.key});

  @override
  ConsumerState<KazaTakipEkrani> createState() => _KazaTakipEkraniState();
}

class _KazaTakipEkraniState extends ConsumerState<KazaTakipEkrani> {
  int _sabah = 0;
  int _ogle = 0;
  int _ikindi = 0;
  int _aksam = 0;
  int _yatsi = 0;
  int _vitir = 0;
  int _oruc = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _sabah = prefs.getInt('kaza_sabah') ?? 0;
      _ogle = prefs.getInt('kaza_ogle') ?? 0;
      _ikindi = prefs.getInt('kaza_ikindi') ?? 0;
      _aksam = prefs.getInt('kaza_aksam') ?? 0;
      _yatsi = prefs.getInt('kaza_yatsi') ?? 0;
      _vitir = prefs.getInt('kaza_vitir') ?? 0;
      _oruc = prefs.getInt('kaza_oruc') ?? 0;
    });
  }

  Future<void> _saveData(String key, int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(key, value);
  }

  void _update(String name, int delta) {
    HapticFeedback.lightImpact();
    setState(() {
      switch (name) {
        case 'sabah':
          _sabah = (_sabah + delta).clamp(0, 99999);
          _saveData('kaza_sabah', _sabah);
          break;
        case 'ogle':
          _ogle = (_ogle + delta).clamp(0, 99999);
          _saveData('kaza_ogle', _ogle);
          break;
        case 'ikindi':
          _ikindi = (_ikindi + delta).clamp(0, 99999);
          _saveData('kaza_ikindi', _ikindi);
          break;
        case 'aksam':
          _aksam = (_aksam + delta).clamp(0, 99999);
          _saveData('kaza_aksam', _aksam);
          break;
        case 'yatsi':
          _yatsi = (_yatsi + delta).clamp(0, 99999);
          _saveData('kaza_yatsi', _yatsi);
          break;
        case 'vitir':
          _vitir = (_vitir + delta).clamp(0, 99999);
          _saveData('kaza_vitir', _vitir);
          break;
        case 'oruc':
          _oruc = (_oruc + delta).clamp(0, 99999);
          _saveData('kaza_oruc', _oruc);
          break;
      }
    });
  }

  int get _totalNamaz => _sabah + _ogle + _ikindi + _aksam + _yatsi + _vitir;

  @override
  Widget build(BuildContext context) {
    final activeTheme = ref.watch(themeProvider);

    return Container(
      color: activeTheme.backgroundColor,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            'Kaza Namazı Takibi',
            style: TextStyle(color: activeTheme.textColor, fontWeight: FontWeight.bold, fontSize: 18),
          ),
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(color: activeTheme.textColor),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Özet Kartı
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: activeTheme.cardBackground,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: activeTheme.cardBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        Text(
                          '$_totalNamaz',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: activeTheme.primaryAccent,
                          ),
                        ),
                        Text('Kaza Namazı', style: TextStyle(color: activeTheme.subtitleColor, fontSize: 12)),
                      ],
                    ),
                    Container(width: 1, height: 35, color: activeTheme.cardBorder),
                    Column(
                      children: [
                        Text(
                          '$_oruc',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: activeTheme.secondaryAccent,
                          ),
                        ),
                        Text('Kaza Orucu (Gün)', style: TextStyle(color: activeTheme.subtitleColor, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Namaz Listesi
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _buildKazaRow('Sabah Namazı', _sabah, 'sabah', activeTheme),
                    _buildKazaRow('Öğle Namazı', _ogle, 'ogle', activeTheme),
                    _buildKazaRow('İkindi Namazı', _ikindi, 'ikindi', activeTheme),
                    _buildKazaRow('Akşam Namazı', _aksam, 'aksam', activeTheme),
                    _buildKazaRow('Yatsı Namazı', _yatsi, 'yatsi', activeTheme),
                    _buildKazaRow('Vitir Namazı', _vitir, 'vitir', activeTheme),
                    _buildKazaRow('Kaza Orucu (Gün)', _oruc, 'oruc', activeTheme),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKazaRow(String title, int count, String key, dynamic activeTheme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: activeTheme.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: activeTheme.cardBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: activeTheme.textColor),
            ),
          ),
          // Azalt (-1)
          IconButton(
            icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent, size: 24),
            onPressed: () => _update(key, -1),
          ),
          // Sayı
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: activeTheme.primaryAccent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: activeTheme.primaryAccent,
              ),
            ),
          ),
          // Artır (+1)
          IconButton(
            icon: Icon(Icons.add_circle_outline, color: activeTheme.primaryAccent, size: 24),
            onPressed: () => _update(key, 1),
          ),
        ],
      ),
    );
  }
}
