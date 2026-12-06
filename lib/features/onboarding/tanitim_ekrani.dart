import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/theme_provider.dart';
import '../prayer_times/prayer_times_provider.dart';
import '../prayer_times/presentation/screens/ana_ekran.dart';

class TanitimEkrani extends ConsumerStatefulWidget {
  const TanitimEkrani({super.key});

  static const String prefKey = 'onboarding_completed_v1';

  @override
  ConsumerState<TanitimEkrani> createState() => _TanitimEkraniState();
}

class _TanitimSayfasiVerisi {
  final IconData icon;
  final String baslik;
  final String altBaslik;
  final List<String> maddeler;

  const _TanitimSayfasiVerisi({
    required this.icon,
    required this.baslik,
    required this.altBaslik,
    required this.maddeler,
  });
}

class _TanitimEkraniState extends ConsumerState<TanitimEkrani> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<_TanitimSayfasiVerisi> _sayfalar = [
    _TanitimSayfasiVerisi(
      icon: Icons.mosque_rounded,
      baslik: 'Diyanet Uyumlu Vakitler',
      altBaslik:
          'Türkiye\'nin 81 ili, tüm ilçeleri ve dünya şehirleri için hassas namaz vakitlerini çevrimdışı önbellek desteğiyle takip edin.',
      maddeler: [
        '📍 GPS ile tek dokunuşta otomatik il/ilçe bulma',
        '⏱️ Sıradaki vakte saniye bazlı canlı geri sayım',
        '📅 5 günlük özet ve 30 günlük aylık imsakiye tablosu',
        '☀️ Teheccüd, İşrak (Kuşluk) ve Evvâbîn vakitleri',
      ],
    ),
    _TanitimSayfasiVerisi(
      icon: Icons.watch_rounded,
      baslik: 'Akıllı Saat & 10 Ezan Makamı',
      altBaslik:
          'Derste veya toplantıda telefonunuzdan hiç ses çıkmadan yalnızca akıllı saatinize titreşimli vakit bildirimi alın.',
      maddeler: [
        '⌚ Sadece Saat (Tel Sessiz), Sadece Tel veya İkisi Birden modu',
        '🎵 Saba, Rast, Hicaz, Segâh, İstanbul, Mekke ve Medine makamları',
        '🔔 Vakit çıkmadan önce hatırlatma, Cuma ve Sahur alarmları',
        '📁 İnternetsiz yerleşik ezanlar veya telefondan özel ses seçimi',
      ],
    ),
    _TanitimSayfasiVerisi(
      icon: Icons.explore_rounded,
      baslik: 'Kıble, Zikirmatik & Takvim',
      altBaslik:
          'Günlük ibadetlerinizi kolaylaştıran hassas kıble pusulası, gerçek tesbih sesli zikirmatik ve dini günler rehberi.',
      maddeler: [
        '🕋 Kâbe yönüyle tam hizalandığında titreşimli pusula onayı',
        '📿 Gerçek tesbih tanesi ve imame sesli akıllı zikirmatik',
        '➕ Arapça/Türkçe hazır tesbihatlar ve özel zikir ekleme',
        '🌙 2026–2030 resmi kandil, üç aylar ve bayram takvimi',
      ],
    ),
    _TanitimSayfasiVerisi(
      icon: Icons.widgets_rounded,
      baslik: 'Widget\'lar & 366 Gün İçerik',
      altBaslik:
          'Uygulamayı açmadan ana ekrandan vakitleri görün; her gün yenilenen manevi içeriklerle gününüze huzur katın.',
      maddeler: [
        '📱 2x1, 4x1 ve 4x2 boyutlarında 3 farklı ana ekran widget\'ı',
        '📖 366 gün tekrar etmeyen Günün Ayeti, Hadisi, Duası ve Sözü',
        '🎨 Namaz vaktine göre otomatik dönüşen dinamik temalar',
        '📤 Tek dokunuşla şık sosyal medya paylaşım kartları',
      ],
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _tamamlaVeGec() async {
    HapticFeedback.lightImpact();
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(TanitimEkrani.prefKey, true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (context, animation, secondaryAnimation) => const AnaEkran(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  void _sonrakiSayfa() {
    HapticFeedback.selectionClick();
    if (_currentPage < _sayfalar.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    } else {
      _tamamlaVeGec();
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeTheme = ref.watch(themeProvider);
    final bool sonSayfa = _currentPage == _sayfalar.length - 1;

    return Scaffold(
      backgroundColor: activeTheme.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Üst Bar: Logo + Atla Butonu
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          'assets/images/app_icon.png',
                          width: 28,
                          height: 28,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Icon(
                            Icons.mosque_rounded,
                            size: 24,
                            color: activeTheme.primaryAccent,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Huzur Vaktim',
                        style: TextStyle(
                          color: activeTheme.textColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: _tamamlaVeGec,
                    child: Text(
                      'Atla',
                      style: TextStyle(
                        color: activeTheme.subtitleColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Kaydırılabilir Tanıtım Sayfaları
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _sayfalar.length,
                onPageChanged: (idx) {
                  setState(() {
                    _currentPage = idx;
                  });
                },
                itemBuilder: (context, index) {
                  final item = _sayfalar[index];
                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 12),
                        // İkon Rozeti
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: activeTheme.primaryAccent.withValues(alpha: 0.14),
                            border: Border.all(
                              color: activeTheme.primaryAccent.withValues(alpha: 0.55),
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            item.icon,
                            size: 46,
                            color: activeTheme.primaryAccent,
                          ),
                        ),
                        const SizedBox(height: 22),

                        // Başlık
                        Text(
                          item.baslik,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: activeTheme.primaryAccent,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Açıklama
                        Text(
                          item.altBaslik,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.45,
                            color: activeTheme.subtitleColor,
                          ),
                        ),
                        const SizedBox(height: 22),

                        // Özellikler Kartı (M3 24px Köşe Yuvarlatmalı)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: activeTheme.cardBackground,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: activeTheme.cardBorder, width: 1.2),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: item.maddeler.map((madde) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 6),
                                child: Text(
                                  madde,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    height: 1.35,
                                    fontWeight: FontWeight.w600,
                                    color: activeTheme.textColor,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Alt Bar: Sayfa Noktaları + İleri / Başla Butonu
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_sayfalar.length, (idx) {
                      final aktif = idx == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 8,
                        width: aktif ? 26 : 8,
                        decoration: BoxDecoration(
                          color: aktif
                              ? activeTheme.primaryAccent
                              : activeTheme.subtitleColor.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: _sonrakiSayfa,
                    icon: Icon(
                      sonSayfa ? Icons.check_circle_outline_rounded : Icons.arrow_forward_rounded,
                      color: activeTheme.onPrimary,
                    ),
                    label: Text(
                      sonSayfa ? 'Huzur Vaktim\'e Başla' : 'Devam Et',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.bold,
                        color: activeTheme.onPrimary,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: activeTheme.primaryAccent,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
