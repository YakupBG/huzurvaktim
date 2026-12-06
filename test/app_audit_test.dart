import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:huzur_vaktim/core/services/notification_service.dart';
import 'package:huzur_vaktim/core/theme/theme_palette.dart';
import 'package:huzur_vaktim/core/utils/prayer_helper.dart';
import 'package:huzur_vaktim/features/daily_content/daily_content_repository.dart';
import 'package:huzur_vaktim/features/onboarding/tanitim_ekrani.dart';
import 'package:huzur_vaktim/features/prayer_times/prayer_times_model.dart';

void main() {
  group('DailyContentRepository (366 Günlük İçerik Havuzu Testleri)', () {
    test('366 günün tamamında ayet, hadis, dua ve günün sözü dolu olmalı', () {
      expect(DailyContentRepository.allContents.length, 366);
      for (final item in DailyContentRepository.allContents) {
        expect(
          item.verse.trim().isNotEmpty,
          isTrue,
          reason: 'ID ${item.id} ayet boş',
        );
        expect(
          item.verseSource.trim().isNotEmpty,
          isTrue,
          reason: 'ID ${item.id} ayet kaynağı boş',
        );
        expect(
          item.hadith.trim().isNotEmpty,
          isTrue,
          reason: 'ID ${item.id} hadis boş',
        );
        expect(
          item.hadithSource.trim().isNotEmpty,
          isTrue,
          reason: 'ID ${item.id} hadis kaynağı boş',
        );
        expect(
          item.pray.trim().isNotEmpty,
          isTrue,
          reason: 'ID ${item.id} dua boş',
        );
        expect(
          item.praySource.trim().isNotEmpty,
          isTrue,
          reason: 'ID ${item.id} dua kaynağı boş',
        );
        expect(
          item.risaleAphorism.trim().isNotEmpty,
          isTrue,
          reason: 'ID ${item.id} söz boş',
        );
        expect(
          item.risaleSource.trim().isNotEmpty,
          isTrue,
          reason: 'ID ${item.id} söz kaynağı boş',
        );
      }
    });

    test('1 tam yıl (365 gün) boyunca her gün farklı içerik seti gelmeli', () {
      final seenIds = <int>{};
      final seenVerses = <String>{};
      final seenHadiths = <String>{};
      final seenPrayers = <String>{};
      final seenQuotes = <String>{};

      final startDate = DateTime(2026, 1, 1);
      for (int day = 0; day < 365; day++) {
        final date = startDate.add(Duration(days: day));
        final content = DailyContentRepository.getTodayContent(date);
        expect(
          seenIds.add(content.id),
          isTrue,
          reason: 'Gün $day için ID tekrar etti: ${content.id}',
        );
        seenVerses.add(content.verse);
        seenHadiths.add(content.hadith);
        seenPrayers.add(content.pray);
        seenQuotes.add(content.risaleAphorism);
      }

      expect(seenIds.length, 365);
      expect(seenVerses.length, 365);
      expect(seenHadiths.length, 365);
      expect(seenPrayers.length, 365);
      expect(seenQuotes.length, 365);
    });
  });

  group('PrayerTimesModel & PrayerHelper Testleri', () {
    final sampleModel = PrayerTimesModel.fromJson({
      'Imsak': '05:45',
      'Gunes': '07:10',
      'Ogle': '12:45',
      'Ikindi': '15:30',
      'Aksam': '17:50',
      'Yatsi': '19:15',
      'GreenwichOrtalamaZamani': 3,
      'MiladiTarihKisa': '18.11.2026',
      'MiladiTarihUzun': '18 Kasım 2026 Çarşamba',
      'HicriTarihUzun': '8 Cemaziyelahir 1448',
    });

    test('JSON parse ve toJson dönüşümü doğru çalışmalı', () {
      expect(sampleModel.imsak, '05:45');
      expect(sampleModel.yatsi, '19:15');
      expect(sampleModel.hicriTarihUzun, '8 Cemaziyelahir 1448');

      final json = sampleModel.toJson();
      final roundTrip = PrayerTimesModel.fromJson(json);
      expect(roundTrip.imsak, sampleModel.imsak);
      expect(roundTrip.ogle, sampleModel.ogle);
      expect(roundTrip.miladiTarihKisa, sampleModel.miladiTarihKisa);
    });

    test('getFiveDays tekil modelden 5 günlük liste üretebilmeli', () {
      final fiveDays = sampleModel.getFiveDays();
      expect(fiveDays.length, 5);
      expect(fiveDays.first.imsak, '05:45');
    });

    test(
      'getNextPrayer, getActivePrayerName ve getNafilePrayers hatasız çalışmalı',
      () {
        final next = getNextPrayer(sampleModel);
        expect([
          'İmsak',
          'Güneş',
          'Öğle',
          'İkindi',
          'Akşam',
          'Yatsı',
        ], contains(next.name));
        expect(next.targetEpochMillis, greaterThan(0));

        final active = getActivePrayerName(sampleModel);
        expect([
          'İmsak',
          'Güneş',
          'Öğle',
          'İkindi',
          'Akşam',
          'Yatsı',
        ], contains(active));

        final nafileList = getNafilePrayers(sampleModel);
        expect(nafileList.length, 3);
      },
    );

    test('getHijriDateString geçerli Hicri tarih formatı döndürmeli', () {
      final hijri = getHijriDateString(DateTime(2026, 11, 18));
      expect(hijri.split(' ').length, 3);
    });
  });

  group('Tema Paletleri Testi', () {
    test('Tüm temalar geçerli renklerle tanımlanmış olmalı', () {
      expect(AppThemePalette.palettes.isNotEmpty, isTrue);
      for (final palette in AppThemePalette.palettes) {
        expect(palette.name.isNotEmpty, isTrue);
        expect(AppThemePalette.getById(palette.id).id, palette.id);
      }
    });
  });

  group('Uygulama İkonu ve Varlık Testi', () {
    test('Yeni uygulama ikonu ve tesbih ses dosyaları mevcut olmalı', () {
      final iconFile = File('assets/images/app_icon.png');
      expect(iconFile.existsSync(), isTrue);
      expect(iconFile.lengthSync(), greaterThan(1000));

      final taneWav = File('assets/audio/tesbih_tane.wav');
      final imameWav = File('assets/audio/tesbih_imame.wav');
      expect(
        taneWav.existsSync(),
        isTrue,
        reason: 'tesbih_tane.wav bulunamadı',
      );
      expect(
        imameWav.existsSync(),
        isTrue,
        reason: 'tesbih_imame.wav bulunamadı',
      );
      expect(taneWav.lengthSync(), greaterThan(2000));
      expect(imameWav.lengthSync(), greaterThan(5000));
      expect(TanitimEkrani.prefKey, 'onboarding_completed_v1');
    });
  });

  group('10 Yerleşik Ezan Sesi Dosyaları Testi', () {
    test(
      '10 ezan sesinin tamamı assets/audio altında mevcut ve birbirinden farklı olmalı',
      () {
        expect(NotificationService.ezanAudioAssets.length, 10);
        final sizes = <int>{};
        for (final entry in NotificationService.ezanAudioAssets.entries) {
          final file = File('assets/${entry.value}');
          expect(
            file.existsSync(),
            isTrue,
            reason: '${entry.key} (${file.path}) bulunamadı',
          );
          final len = file.lengthSync();
          expect(
            len,
            greaterThan(1000000),
            reason: '${entry.key} dosya boyutu çok küçük: $len',
          );
          sizes.add(len);
        }
        expect(
          sizes.length,
          10,
          reason: '10 ezan dosyasının tamamı birbirinden farklı olmalı',
        );
      },
    );
  });
}
