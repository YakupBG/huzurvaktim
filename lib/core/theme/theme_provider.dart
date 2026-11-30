import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/prayer_times/prayer_times_provider.dart';
import '../utils/widget_helper.dart';
import 'theme_palette.dart';

class ThemeNotifier extends Notifier<AppThemePalette> {
  @override
  AppThemePalette build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final savedId = prefs.getString('secili_tema_id') ?? 'saf_zumrut';

    if (savedId == 'custom_user_theme') {
      final colorVal = prefs.getInt('custom_primary_color') ?? 0xFF10B981;
      final isDark = prefs.getBool('custom_is_dark') ?? false;
      final customPalette = AppThemePalette.createCustom(
        primaryColor: Color(colorVal),
        isDark: isDark,
      );
      WidgetHelper.updateWidgetTheme(customPalette);
      return customPalette;
    }

    final initialPalette = AppThemePalette.getById(savedId);
    WidgetHelper.updateWidgetTheme(initialPalette);
    return initialPalette;
  }

  Future<void> temaDegistir(String paletteId) async {
    final newPalette = AppThemePalette.getById(paletteId);
    state = newPalette;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString('secili_tema_id', paletteId);
    await WidgetHelper.updateWidgetTheme(newPalette);
  }

  Future<void> ozelTemaOlustur(Color primaryColor, bool isDark) async {
    final customPalette = AppThemePalette.createCustom(primaryColor: primaryColor, isDark: isDark);
    state = customPalette;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString('secili_tema_id', 'custom_user_theme');
    await prefs.setInt('custom_primary_color', primaryColor.toARGB32());
    await prefs.setBool('custom_is_dark', isDark);
    await WidgetHelper.updateWidgetTheme(customPalette);
  }

  /// Dinamik Vakit Geçiş Yöneticisi (ThemeManager)
  Future<void> updateThemeForPrayerTime(String prayerName) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final isDynamicEnabled = prefs.getBool('pref_dinamik_tema') ?? false;
    if (!isDynamicEnabled) return;

    String targetPaletteId = 'saf_zumrut';
    final name = prayerName.toLowerCase();

    if (name.contains('imsak') || name.contains('güneş') || name.contains('gunes')) {
      targetPaletteId = 'sicak_amber';
    } else if (name.contains('öğle') || name.contains('ogle') || name.contains('ikindi')) {
      targetPaletteId = 'gok_mavisi';
    } else if (name.contains('akşam') || name.contains('aksam') || name.contains('yatsı') || name.contains('yatsi')) {
      targetPaletteId = 'mistik_zumrut';
    }

    if (state.id != targetPaletteId) {
      final newPalette = AppThemePalette.getById(targetPaletteId);
      state = newPalette;
      await WidgetHelper.updateWidgetTheme(newPalette);
    }
  }
}

final themeProvider = NotifierProvider<ThemeNotifier, AppThemePalette>(() {
  return ThemeNotifier();
});
