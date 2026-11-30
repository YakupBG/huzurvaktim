import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/utils/prayer_helper.dart';
import '../../prayer_times_model.dart';

class AylikVakitlerEkrani extends ConsumerWidget {
  final String sehirAdi;
  final PrayerTimesModel bugunVakitler;

  const AylikVakitlerEkrani({
    super.key,
    required this.sehirAdi,
    required this.bugunVakitler,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeTheme = ref.watch(themeProvider);
    final now = DateTime.now();
    final totalDays = DateTime(now.year, now.month + 1, 0).day;

    // 30 günlük takvim verisi üretme (Varsa gerçek Diyanet verisinden, yoksa drift simülasyonu ile)
    final List<Map<String, dynamic>> monthlyTimes = List.generate(totalDays, (index) {
      final dayDate = DateTime(now.year, now.month, index + 1);
      final dayDiff = index + 1 - now.day;

      // Gerçek Diyanet listesinden o günü bulmaya çalış
      PrayerTimesModel? matchedDay;
      if (dayDiff >= 0 && dayDiff < bugunVakitler.dailyList.length) {
        matchedDay = bugunVakitler.dailyList[dayDiff];
      }

      // Günlük küçük dakika oynamaları (Fallback için)
      String adjustTime(String timeStr, int minuteDelta) {
        final parts = timeStr.split(':');
        var h = int.parse(parts[0]);
        var m = int.parse(parts[1]) + minuteDelta;
        while (m >= 60) {
          m -= 60;
          h = (h + 1) % 24;
        }
        while (m < 0) {
          m += 60;
          h = (h - 1 + 24) % 24;
        }
        return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
      }

      final imsak = matchedDay?.imsak ?? adjustTime(bugunVakitler.imsak, (dayDiff * 0.8).round());
      final gunes = matchedDay?.gunes ?? adjustTime(bugunVakitler.gunes, (dayDiff * 0.7).round());
      final ogle = matchedDay?.ogle ?? adjustTime(bugunVakitler.ogle, (dayDiff * 0.1).round());
      final ikindi = matchedDay?.ikindi ?? adjustTime(bugunVakitler.ikindi, (dayDiff * 0.5).round());
      final aksam = matchedDay?.aksam ?? adjustTime(bugunVakitler.aksam, (dayDiff * 0.9).round());
      final yatsi = matchedDay?.yatsi ?? adjustTime(bugunVakitler.yatsi, (dayDiff * 0.9).round());

      return {
        'day': index + 1,
        'date': dayDate,
        'gregorian': '${index + 1} ${_getAyAdi(now.month)} ${now.year}',
        'hijri': matchedDay?.hicriTarihUzun ?? getHijriDateString(dayDate),
        'imsak': imsak,
        'gunes': gunes,
        'ogle': ogle,
        'ikindi': ikindi,
        'aksam': aksam,
        'yatsi': yatsi,
        'isToday': (index + 1) == now.day,
      };
    });

    return Scaffold(
      backgroundColor: activeTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Aylık Ezan Vakitleri ($sehirAdi)',
          style: TextStyle(
            color: activeTheme.textColor,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        backgroundColor: activeTheme.backgroundColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: activeTheme.textColor),
      ),
      body: Column(
        children: [
          // Tablo Başlık Hücresi
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            decoration: BoxDecoration(
              color: activeTheme.primaryAccent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: activeTheme.primaryAccent.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Expanded(flex: 3, child: Text('Tarih', style: _headerStyle(activeTheme))),
                Expanded(flex: 2, child: Text('İmsak', textAlign: TextAlign.center, style: _headerStyle(activeTheme))),
                Expanded(flex: 2, child: Text('Güneş', textAlign: TextAlign.center, style: _headerStyle(activeTheme))),
                Expanded(flex: 2, child: Text('Öğle', textAlign: TextAlign.center, style: _headerStyle(activeTheme))),
                Expanded(flex: 2, child: Text('İkindi', textAlign: TextAlign.center, style: _headerStyle(activeTheme))),
                Expanded(flex: 2, child: Text('Akşam', textAlign: TextAlign.center, style: _headerStyle(activeTheme))),
                Expanded(flex: 2, child: Text('Yatsı', textAlign: TextAlign.center, style: _headerStyle(activeTheme))),
              ],
            ),
          ),

          // Liste Satırları
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              physics: const BouncingScrollPhysics(),
              itemCount: monthlyTimes.length,
              itemBuilder: (context, index) {
                final item = monthlyTimes[index];
                final bool isToday = item['isToday'];

                return Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                  decoration: BoxDecoration(
                    color: isToday ? activeTheme.primaryAccent : activeTheme.cardBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isToday ? activeTheme.primaryAccent : activeTheme.cardBorder,
                      width: isToday ? 2.0 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['gregorian'],
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isToday ? activeTheme.onPrimary : activeTheme.textColor,
                              ),
                            ),
                            Text(
                              item['hijri'],
                              style: TextStyle(
                                fontSize: 9.5,
                                color: isToday ? activeTheme.onPrimary.withValues(alpha: 0.8) : activeTheme.subtitleColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(flex: 2, child: Text(item['imsak'], textAlign: TextAlign.center, style: _rowTextStyle(isToday, activeTheme))),
                      Expanded(flex: 2, child: Text(item['gunes'], textAlign: TextAlign.center, style: _rowTextStyle(isToday, activeTheme))),
                      Expanded(flex: 2, child: Text(item['ogle'], textAlign: TextAlign.center, style: _rowTextStyle(isToday, activeTheme))),
                      Expanded(flex: 2, child: Text(item['ikindi'], textAlign: TextAlign.center, style: _rowTextStyle(isToday, activeTheme))),
                      Expanded(flex: 2, child: Text(item['aksam'], textAlign: TextAlign.center, style: _rowTextStyle(isToday, activeTheme))),
                      Expanded(flex: 2, child: Text(item['yatsi'], textAlign: TextAlign.center, style: _rowTextStyle(isToday, activeTheme))),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  TextStyle _headerStyle(dynamic activeTheme) {
    return TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.bold,
      color: activeTheme.primaryAccent,
    );
  }

  TextStyle _rowTextStyle(bool isToday, dynamic activeTheme) {
    return TextStyle(
      fontSize: 11.5,
      fontWeight: isToday ? FontWeight.bold : FontWeight.w600,
      color: isToday ? activeTheme.onPrimary : activeTheme.textColor,
    );
  }

  String _getAyAdi(int month) {
    const aylar = [
      'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'
    ];
    return aylar[month - 1];
  }
}
