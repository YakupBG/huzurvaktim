import 'package:flutter/material.dart';

class AppThemePalette {
  final String id;
  final String name;
  final String category; // 'Karanlık (Dark)' veya 'Aydınlık (Light)'
  final Color backgroundColor; // Arka Plan (Mat)
  final Color cardBackground; // Pasif Kartlar / Yüzey
  final Color primaryAccent; // Ana Vurgu Rengi (Primary - Aktif Kart)
  final Color onPrimary; // Vurgu Metinleri (OnPrimary - Aktif Kart İçi)
  final Color textColor; // Ana Metinler
  final Color subtitleColor; // Pasif Metinler
  final Color cardBorder; // Kart kenarlığı
  final bool isLight;

  const AppThemePalette({
    required this.id,
    required this.name,
    required this.category,
    required this.backgroundColor,
    required this.cardBackground,
    required this.primaryAccent,
    required this.onPrimary,
    required this.textColor,
    required this.subtitleColor,
    required this.cardBorder,
    this.isLight = false,
  });

  // Geriye dönük uyumluluk için getter
  List<Color> get gradientBackground => [backgroundColor, backgroundColor];
  Color get primaryContainer => primaryAccent;
  Color get secondaryAccent => primaryAccent;

  static AppThemePalette createCustom({
    required Color primaryColor,
    required bool isDark,
  }) {
    if (isDark) {
      return AppThemePalette(
        id: 'custom_user_theme',
        name: '🎨 Özel Tema (Koyu)',
        category: 'Kullanıcı Tanımlı',
        backgroundColor: const Color(0xFF141416),
        cardBackground: const Color(0xFF1E1E22),
        primaryAccent: primaryColor,
        onPrimary: Colors.white,
        textColor: Colors.white,
        subtitleColor: const Color(0xFF9E9E9E),
        cardBorder: const Color(0xFF2C2C32),
        isLight: false,
      );
    } else {
      return AppThemePalette(
        id: 'custom_user_theme',
        name: '🎨 Özel Tema (Yumuşak Açık)',
        category: 'Kullanıcı Tanımlı',
        backgroundColor: const Color(0xFFEBECEF),
        cardBackground: const Color(0xFFF7F8FA),
        primaryAccent: primaryColor,
        onPrimary: Colors.white,
        textColor: const Color(0xFF0F172A),
        subtitleColor: const Color(0xFF475569),
        cardBorder: const Color(0xFFDCE0E6),
        isLight: true,
      );
    }
  }

  static const List<AppThemePalette> palettes = [
    // --- TEMA 1: "Saf Zümrüt (Yumuşak Açık)" ---
    AppThemePalette(
      id: 'saf_zumrut',
      name: '🌿 Zümrüt Yeşili',
      category: 'Yumuşak Açık',
      backgroundColor: Color(0xFFE8EFEA),
      cardBackground: Color(0xFFF5F9F6),
      primaryAccent: Color(0xFF10B981),
      onPrimary: Color(0xFFFFFFFF),
      textColor: Color(0xFF0F172A),
      subtitleColor: Color(0xFF475569),
      cardBorder: Color(0xFFD2DEC4),
      isLight: true,
    ),

    // --- TEMA 2: "Gök Mavisi (Yumuşak Açık)" ---
    AppThemePalette(
      id: 'gok_mavisi',
      name: '🌤️ Gök Mavisi',
      category: 'Yumuşak Açık',
      backgroundColor: Color(0xFFE6EEF5),
      cardBackground: Color(0xFFF4F8FC),
      primaryAccent: Color(0xFF0284C7),
      onPrimary: Color(0xFFFFFFFF),
      textColor: Color(0xFF0F172A),
      subtitleColor: Color(0xFF475569),
      cardBorder: Color(0xFFD0DFEC),
      isLight: true,
    ),

    // --- TEMA 3: "Sıcak Amber (Yumuşak Açık)" ---
    AppThemePalette(
      id: 'sicak_amber',
      name: '🌅 Sıcak Amber',
      category: 'Yumuşak Açık',
      backgroundColor: Color(0xFFEFECE6),
      cardBackground: Color(0xFFFAF7F2),
      primaryAccent: Color(0xFFD97706),
      onPrimary: Color(0xFFFFFFFF),
      textColor: Color(0xFF1C1917),
      subtitleColor: Color(0xFF57534E),
      cardBorder: Color(0xFFE0DACF),
      isLight: true,
    ),

    // --- TEMA 4: "Slate Tema (Yumuşak Açık)" ---
    AppThemePalette(
      id: 'slate_minimal',
      name: '🐘 Slate Tonları',
      category: 'Yumuşak Açık',
      backgroundColor: Color(0xFFE5E9F0),
      cardBackground: Color(0xFFF2F5F9),
      primaryAccent: Color(0xFF475569),
      onPrimary: Color(0xFFFFFFFF),
      textColor: Color(0xFF0F172A),
      subtitleColor: Color(0xFF475569),
      cardBorder: Color(0xFFD3DCE6),
      isLight: true,
    ),

    // --- TEMA 5: "Tatlı Zeytin (Yumuşak Açık)" ---
    AppThemePalette(
      id: 'tatli_zeytin',
      name: '🍃 Zeytin Yeşili',
      category: 'Yumuşak Açık',
      backgroundColor: Color(0xFFE6ECE7),
      cardBackground: Color(0xFFF3F7F4),
      primaryAccent: Color(0xFF059669),
      onPrimary: Color(0xFFFFFFFF),
      textColor: Color(0xFF0F172A),
      subtitleColor: Color(0xFF475569),
      cardBorder: Color(0xFFCFDBD2),
      isLight: true,
    ),

    // --- TEMA 6: "Mistik Zümrüt (Koyu)" ---
    AppThemePalette(
      id: 'mistik_zumrut',
      name: '🌌 Mistik Zümrüt',
      category: 'Gece Koyu',
      backgroundColor: Color(0xFF121212),
      cardBackground: Color(0xFF1E1E1E),
      primaryAccent: Color(0xFF2A9D8F),
      onPrimary: Color(0xFFE0F2F1),
      textColor: Color(0xFFFFFFFF),
      subtitleColor: Color(0xFF757575),
      cardBorder: Color(0xFF1E1E1E),
    ),
  ];

  static AppThemePalette getById(String id) {
    return palettes.firstWhere(
      (p) => p.id == id,
      orElse: () => palettes[0],
    );
  }
}
