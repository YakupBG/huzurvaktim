import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/theme_provider.dart';
import '../../../../core/utils/prayer_helper.dart';
import '../../../calendar/dini_gunler_ekrani.dart';
import '../../../dhikr/zikirmatik_ekrani.dart';
import '../../../qibla/kible_pusulasi_ekrani.dart';
import '../../../settings/presentation/ayarlar_modal.dart';
import '../../prayer_times_provider.dart';
import '../widgets/bildirim_ayarlari_modal.dart';
import '../widgets/countdown_card.dart';
import '../widgets/daily_content_card.dart';
import '../widgets/five_days_prayer_view.dart';
import '../widgets/tema_secim_modal.dart';
import 'aylik_vakitler_ekrani.dart';
import 'konum_secim_ekrani.dart';

class AnaEkran extends ConsumerStatefulWidget {
  const AnaEkran({super.key});

  @override
  ConsumerState<AnaEkran> createState() => _AnaEkranState();
}

class _AnaEkranState extends ConsumerState<AnaEkran> with WidgetsBindingObserver {
  int _currentIndex = 0;
  int _lastDay = DateTime.now().day;
  Timer? _dayCheckTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Gece 00:00 geçişinde vakitlerin ve tarihlerin otomatik yenilenmesi için periyodik kontrol
    _dayCheckTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      final currentDay = DateTime.now().day;
      if (currentDay != _lastDay) {
        _lastDay = currentDay;
        ref.invalidate(prayerTimesProvider);
        ref.invalidate(dailyContentProvider);
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _dayCheckTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final currentDay = DateTime.now().day;
      if (currentDay != _lastDay) {
        _lastDay = currentDay;
        ref.invalidate(prayerTimesProvider);
        ref.invalidate(dailyContentProvider);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeTheme = ref.watch(themeProvider);

    final List<Widget> pages = [
      _buildVakitlerTab(context, ref),
      const KiblePusulasiEkrani(),
      const ZikirmatikEkrani(),
      const DiniGunlerEkrani(),
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: activeTheme.backgroundColor,
          border: Border(
            top: BorderSide(color: activeTheme.cardBorder, width: 1),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          selectedItemColor: activeTheme.primaryAccent,
          unselectedItemColor: activeTheme.subtitleColor.withValues(alpha: 0.5),
          selectedFontSize: 10.5,
          unselectedFontSize: 10.5,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.access_time_filled_rounded),
              label: 'Vakitler',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.explore_rounded),
              label: 'Kıble',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.touch_app_rounded),
              label: 'Zikirmatik',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.event_note_rounded),
              label: 'Dini Günler',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVakitlerTab(BuildContext context, WidgetRef ref) {
    final vakitlerState = ref.watch(prayerTimesProvider);
    final dailyContentState = ref.watch(dailyContentProvider);
    final seciliSehirAdi = ref.watch(seciliSehirAdiProvider);
    final activeTheme = ref.watch(themeProvider);

    return Container(
      color: activeTheme.backgroundColor,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(1.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: activeTheme.primaryAccent,
                      width: 1.5,
                    ),
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/app_icon.png',
                      width: 24,
                      height: 24,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Icon(
                        Icons.mosque_rounded,
                        size: 20,
                        color: activeTheme.primaryAccent,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Huzur Vaktim Ezan Vakitleri',
                  style: TextStyle(
                    color: activeTheme.textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 16.5,
                  ),
                ),
              ],
            ),
          ),
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
          actions: [
            IconButton(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              constraints: const BoxConstraints(),
              icon: Icon(
                Icons.notifications_active_outlined,
                color: activeTheme.primaryAccent,
                size: 22,
              ),
              tooltip: 'Sesli Ezan & Bildirim Ayarları',
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => const BildirimAyarlariModal(),
                );
              },
            ),
            IconButton(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              constraints: const BoxConstraints(),
              icon: Icon(
                Icons.palette_outlined,
                color: activeTheme.primaryAccent,
                size: 22,
              ),
              tooltip: 'Tema Seçimi',
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => const TemaSecimModal(),
                );
              },
            ),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const KonumSecimEkrani(),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: activeTheme.primaryAccent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.location_on_rounded,
                      color: activeTheme.primaryAccent,
                      size: 13,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      seciliSehirAdi,
                      style: TextStyle(
                        color: activeTheme.primaryAccent,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              constraints: const BoxConstraints(),
              icon: Icon(
                Icons.settings_outlined,
                color: activeTheme.primaryAccent,
                size: 22,
              ),
              tooltip: 'Ayarlar',
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => const AyarlarModal(),
                );
              },
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: vakitlerState.when(
          data: (vakitler) {
            final String aktifVakit = getActivePrayerName(vakitler);

            WidgetsBinding.instance.addPostFrameCallback((_) {
              ref
                  .read(themeProvider.notifier)
                  .updateThemeForPrayerTime(aktifVakit);
            });

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CountdownCard(vakitler: vakitler),
                    const SizedBox(height: 16),

                    FiveDaysPrayerView(
                      vakitler: vakitler,
                      aktifVakit: aktifVakit,
                      onOpenMonthly: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AylikVakitlerEkrani(
                              sehirAdi: seciliSehirAdi,
                              bugunVakitler: vakitler,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    // Günün İçerikleri Alanı (Yana Kaydırmalı Kartlar Carousel)
                    dailyContentState.when(
                      data: (content) {
                        if (content == null) return const SizedBox();
                        final items = <DailyContentItemData>[];
                        if (content.hadith.isNotEmpty) {
                          items.add(
                            DailyContentItemData(
                              baslik: 'Günün Hadisi',
                              icerik: content.hadith,
                              kaynak: content.hadithSource,
                              icon: Icons.auto_awesome,
                            ),
                          );
                        }
                        if (content.verse.isNotEmpty) {
                          items.add(
                            DailyContentItemData(
                              baslik: 'Günün Ayeti',
                              icerik: content.verse,
                              kaynak: content.verseSource,
                              icon: Icons.menu_book_rounded,
                            ),
                          );
                        }
                        if (content.pray.isNotEmpty) {
                          items.add(
                            DailyContentItemData(
                              baslik: 'Günün Duası',
                              icerik: content.pray,
                              kaynak: content.praySource,
                              icon: Icons.volunteer_activism_rounded,
                            ),
                          );
                        }
                        if (content.risaleAphorism.isNotEmpty) {
                          items.add(
                            DailyContentItemData(
                              baslik: 'Günün Sözü',
                              icerik: content.risaleAphorism,
                              osmanlicaIcerik: content.risaleAphorismOttoman,
                              kaynak: content.risaleSource,
                              icon: Icons.lightbulb_rounded,
                            ),
                          );
                        }

                        if (items.isEmpty) return const SizedBox();
                        return DailyContentCarousel(items: items);
                      },
                      loading: () => Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: CircularProgressIndicator(
                            color: activeTheme.primaryAccent,
                          ),
                        ),
                      ),
                      error: (err, stack) => Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          'Günlük içerik okunamadı: $err',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
          loading: () => Center(
            child: CircularProgressIndicator(color: activeTheme.primaryAccent),
          ),
          error: (err, stack) => Center(
            child: Text(
              'Veri Okunamadı: $err',
              style: TextStyle(color: activeTheme.textColor),
            ),
          ),
        ),
      ),
    );
  }
}
