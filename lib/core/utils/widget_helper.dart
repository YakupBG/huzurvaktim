import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/theme_palette.dart';
import '../../features/prayer_times/prayer_times_model.dart';
import '../../features/daily_content/daily_content_model.dart';
import '../../features/daily_content/daily_content_repository.dart';
import 'prayer_helper.dart';

class WidgetHelper {
  static Future<void> updateWidgetFromCache(SharedPreferences prefs) async {
    if (kIsWeb) return;
    try {
      final sehirId = prefs.getString('secili_sehir_id') ?? '9676';
      final rawSehirAdi = prefs.getString('secili_sehir_adi') ?? 'Konya - Selçuklu';
      final sehirAdi = _formatCityName(rawSehirAdi, prefs);
      final cachedData = prefs.getString('prayer_times_data_$sehirId');
      if (cachedData != null) {
        final decoded = jsonDecode(cachedData) as Map<String, dynamic>;
        final vakitler = PrayerTimesModel.fromJson(decoded);
        await updatePrayerWidget(cityName: sehirAdi, vakitler: vakitler);
      }
    } catch (e) {
      debugPrint('Önbellekten widget güncelleme hatası: $e');
    }
  }

  static Future<void> updateWidgetTheme(AppThemePalette theme) async {
    if (kIsWeb) return;
    try {
      final cardBgHex =
          '#${theme.cardBackground.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';
      final accentHex =
          '#${theme.primaryAccent.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';
      final borderHex =
          '#${theme.cardBorder.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';
      final textHex =
          '#${theme.textColor.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';
      final subtitleHex =
          '#${theme.subtitleColor.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';
      final onPrimaryHex =
          '#${theme.onPrimary.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';

      await HomeWidget.saveWidgetData<String>('theme_card_bg', cardBgHex);
      await HomeWidget.saveWidgetData<String>(
        'theme_primary_accent',
        accentHex,
      );
      await HomeWidget.saveWidgetData<String>('theme_card_border', borderHex);
      await HomeWidget.saveWidgetData<String>('theme_text_color', textHex);
      await HomeWidget.saveWidgetData<String>(
        'theme_subtitle_color',
        subtitleHex,
      );
      await HomeWidget.saveWidgetData<String>('theme_on_primary', onPrimaryHex);
      await HomeWidget.saveWidgetData<String>(
        'theme_is_light',
        theme.isLight ? 'true' : 'false',
      );

      // SharedPreferences yedek kaydı
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('flutter.theme_card_bg', cardBgHex);
      await prefs.setString('flutter.theme_primary_accent', accentHex);
      await prefs.setString('flutter.theme_card_border', borderHex);
      await prefs.setString('flutter.theme_text_color', textHex);
      await prefs.setString('flutter.theme_subtitle_color', subtitleHex);
      await prefs.setString('flutter.theme_on_primary', onPrimaryHex);
      await prefs.setString(
        'flutter.theme_is_light',
        theme.isLight ? 'true' : 'false',
      );

      await _refreshAllWidgets();
    } catch (e) {
      debugPrint('Widget teması güncellenirken hata: $e');
    }
  }

  static Future<void> updatePrayerWidget({
    required String cityName,
    required PrayerTimesModel vakitler,
  }) async {
    if (kIsWeb) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final formattedCity = _formatCityName(cityName, prefs);
      final now = DateTime.now();
      final hijriStr = (vakitler.hicriTarihUzun?.isNotEmpty == true)
          ? vakitler.hicriTarihUzun!
          : getHijriDateString(now);
      final fullDateStr = '${_getTurkishDateString(now)} - $hijriStr';

      await HomeWidget.saveWidgetData<String>('city', formattedCity);
      await HomeWidget.saveWidgetData<String>('date', 'Bugünün Vakitleri');
      await HomeWidget.saveWidgetData<String>('hijri_date', fullDateStr);
      await HomeWidget.saveWidgetData<String>('imsak', vakitler.imsak);
      await HomeWidget.saveWidgetData<String>('gunes', vakitler.gunes);
      await HomeWidget.saveWidgetData<String>('ogle', vakitler.ogle);
      await HomeWidget.saveWidgetData<String>('ikindi', vakitler.ikindi);
      await HomeWidget.saveWidgetData<String>('aksam', vakitler.aksam);
      await HomeWidget.saveWidgetData<String>('yatsi', vakitler.yatsi);

      final nextInfo = getNextPrayer(vakitler);
      final todayDateStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      await HomeWidget.saveWidgetData<String>('saved_date_str', todayDateStr);
      await HomeWidget.saveWidgetData<String>(
        'next_prayer_name',
        nextInfo.name,
      );
      await HomeWidget.saveWidgetData<String>(
        'next_prayer_remaining',
        _formatWidgetRemaining(nextInfo.remaining),
      );
      await HomeWidget.saveWidgetData<int>(
        'next_prayer_target_epoch',
        nextInfo.targetEpochMillis,
      );

      String nextTime = "--:--";
      if (nextInfo.name == 'İmsak') {
        nextTime = vakitler.imsak;
      } else if (nextInfo.name == 'Güneş') {
        nextTime = vakitler.gunes;
      } else if (nextInfo.name == 'Öğle') {
        nextTime = vakitler.ogle;
      } else if (nextInfo.name == 'İkindi') {
        nextTime = vakitler.ikindi;
      } else if (nextInfo.name == 'Akşam') {
        nextTime = vakitler.aksam;
      } else if (nextInfo.name == 'Yatsı') {
        nextTime = vakitler.yatsi;
      }
      await HomeWidget.saveWidgetData<String>('next_prayer_time', nextTime);

      // Yarının ve çoklu günlerin vakitlerini sakla (Gece 00:00'da widget'ın çevrimdışı otomatik güncel kalması için)
      if (vakitler.dailyList.length > 1) {
        final tomorrow = vakitler.dailyList[1];
        final tomorrowDate = now.add(const Duration(days: 1));
        final tomorrowHijriStr = (tomorrow.hicriTarihUzun?.isNotEmpty == true)
            ? tomorrow.hicriTarihUzun!
            : getHijriDateString(tomorrowDate);
        final tomorrowFullDateStr = '${_getTurkishDateString(tomorrowDate)} - $tomorrowHijriStr';
        
        await HomeWidget.saveWidgetData<String>('tomorrow_imsak', tomorrow.imsak);
        await HomeWidget.saveWidgetData<String>('tomorrow_gunes', tomorrow.gunes);
        await HomeWidget.saveWidgetData<String>('tomorrow_ogle', tomorrow.ogle);
        await HomeWidget.saveWidgetData<String>('tomorrow_ikindi', tomorrow.ikindi);
        await HomeWidget.saveWidgetData<String>('tomorrow_aksam', tomorrow.aksam);
        await HomeWidget.saveWidgetData<String>('tomorrow_yatsi', tomorrow.yatsi);
        await HomeWidget.saveWidgetData<String>('tomorrow_hijri_date', tomorrowFullDateStr);

        final daysJson = jsonEncode(vakitler.dailyList.take(7).map((e) => e.toJson()).toList());
        await HomeWidget.saveWidgetData<String>('prayer_days_json', daysJson);
        await prefs.setString('flutter.prayer_days_json', daysJson);

        await prefs.setString('flutter.tomorrow_imsak', tomorrow.imsak);
        await prefs.setString('flutter.tomorrow_gunes', tomorrow.gunes);
        await prefs.setString('flutter.tomorrow_ogle', tomorrow.ogle);
        await prefs.setString('flutter.tomorrow_ikindi', tomorrow.ikindi);
        await prefs.setString('flutter.tomorrow_aksam', tomorrow.aksam);
        await prefs.setString('flutter.tomorrow_yatsi', tomorrow.yatsi);
        await prefs.setString('flutter.tomorrow_hijri_date', tomorrowFullDateStr);
      }

      // SharedPreferences üzerine de kaydet
      await prefs.setString('flutter.city', formattedCity);
      await prefs.setString('flutter.date', 'Bugünün Vakitleri');
      await prefs.setString('flutter.hijri_date', fullDateStr);
      await prefs.setString('flutter.saved_date_str', todayDateStr);
      await prefs.setString('flutter.imsak', vakitler.imsak);
      await prefs.setString('flutter.gunes', vakitler.gunes);
      await prefs.setString('flutter.ogle', vakitler.ogle);
      await prefs.setString('flutter.ikindi', vakitler.ikindi);
      await prefs.setString('flutter.aksam', vakitler.aksam);
      await prefs.setString('flutter.yatsi', vakitler.yatsi);
      await prefs.setString('flutter.next_prayer_name', nextInfo.name);
      await prefs.setString('flutter.next_prayer_time', nextTime);
      await prefs.setString(
        'flutter.next_prayer_remaining',
        _formatWidgetRemaining(nextInfo.remaining),
      );
      await prefs.setInt('flutter.next_prayer_target_epoch', nextInfo.targetEpochMillis);

      await _refreshAllWidgets();
    } catch (e) {
      debugPrint('Vakit widgetları güncellenirken hata: $e');
    }
  }

  static String _getTurkishDateString(DateTime date) {
    const monthNames = [
      '', 'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'
    ];
    return '${date.day} ${monthNames[date.month]}';
  }

  static String _formatCityName(String cityName, SharedPreferences prefs) {
    if (cityName.contains(' - ')) return cityName;
    final ilce = prefs.getString('secili_ilce_adi');
    if (ilce != null && ilce.isNotEmpty) {
      return '$cityName - $ilce';
    }
    if (cityName.trim().toLowerCase() == 'konya') {
      return 'Konya - Selçuklu';
    }
    return cityName;
  }

  static String _formatWidgetRemaining(Duration d) {
    if (d.isNegative) return '0:00';
    final hours = d.inHours;
    final minutes = d.inMinutes % 60;
    final mStr = minutes.toString().padLeft(2, '0');
    return '$hours:$mStr';
  }

  static Future<void> updateDailyContentWidget(
    DailyContentModel content,
  ) async {
    if (kIsWeb) return;
    try {
      final List<Map<String, String>> items = [];

      if (content.hadith.isNotEmpty) {
        items.add({
          'title': '✨ Günün Hadisi',
          'content': content.hadith,
          'source': content.hadithSource.isNotEmpty ? '— ${content.hadithSource}' : '',
        });
      }
      if (content.verse.isNotEmpty) {
        items.add({
          'title': '📖 Günün Ayeti',
          'content': content.verse,
          'source': content.verseSource.isNotEmpty ? '— ${content.verseSource}' : '',
        });
      }
      if (content.pray.isNotEmpty) {
        items.add({
          'title': '🤲 Günün Duası',
          'content': content.pray,
          'source': content.praySource.isNotEmpty ? '— ${content.praySource}' : '',
        });
      }
      if (content.risaleAphorism.isNotEmpty) {
        items.add({
          'title': '💡 Günün Sözü',
          'content': content.risaleAphorism,
          'source': content.risaleSource.isNotEmpty ? '— ${content.risaleSource}' : '',
        });
      }

      if (items.isEmpty) return;

      final now = DateTime.now();
      final slotIndex = (now.hour ~/ 2) % items.length;
      final selected = items[slotIndex];

      final itemsJson = jsonEncode(items);
      final poolJson = jsonEncode(
        DailyContentRepository.allContents
            .map(
              (c) => {
                'hadith': c.hadith,
                'hadithSource': c.hadithSource,
                'verse': c.verse,
                'verseSource': c.verseSource,
                'pray': c.pray,
                'praySource': c.praySource,
                'risaleAphorism': c.risaleAphorism,
                'risaleSource': c.risaleSource,
              },
            )
            .toList(),
      );

      await HomeWidget.saveWidgetData<String>('daily_items_json', itemsJson);
      await HomeWidget.saveWidgetData<String>('daily_pool_json', poolJson);
      await HomeWidget.saveWidgetData<String>('daily_title', selected['title']!);
      await HomeWidget.saveWidgetData<String>('daily_content', selected['content']!);
      await HomeWidget.saveWidgetData<String>('daily_source', selected['source']!);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('flutter.daily_items_json', itemsJson);
      await prefs.setString('flutter.daily_pool_json', poolJson);
      await prefs.setString('flutter.daily_title', selected['title']!);
      await prefs.setString('flutter.daily_content', selected['content']!);
      await prefs.setString('flutter.daily_source', selected['source']!);

      await _refreshAllWidgets();
    } catch (e) {
      debugPrint('Günün içeriği widgetı güncellenirken hata: $e');
    }
  }

  static Future<void> _refreshAllWidgets() async {
    await HomeWidget.updateWidget(
      name: 'PrayerWidgetProvider',
      androidName: 'PrayerWidgetProvider',
    );
    await HomeWidget.updateWidget(
      name: 'NextPrayerWidgetProvider',
      androidName: 'NextPrayerWidgetProvider',
    );
    await HomeWidget.updateWidget(
      name: 'CombinedWidgetProvider',
      androidName: 'CombinedWidgetProvider',
    );
  }
}
