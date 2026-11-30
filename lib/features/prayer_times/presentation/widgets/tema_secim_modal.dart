import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_palette.dart';
import '../../../../core/theme/theme_provider.dart';

class TemaSecimModal extends ConsumerStatefulWidget {
  const TemaSecimModal({super.key});

  @override
  ConsumerState<TemaSecimModal> createState() => _TemaSecimModalState();
}

class _TemaSecimModalState extends ConsumerState<TemaSecimModal> {
  bool _customIsDark = false;
  Color _customColor = const Color(0xFF10B981);

  @override
  void initState() {
    super.initState();
    final activeTheme = ref.read(themeProvider);
    _customIsDark = !activeTheme.isLight;
    _customColor = activeTheme.primaryAccent;
  }

  final List<Color> _userColorOptions = const [
    Color(0xFF10B981), // Emerald
    Color(0xFF0284C7), // Sky Blue
    Color(0xFFD97706), // Amber Gold
    Color(0xFF8B5CF6), // Violet
    Color(0xFFEF4444), // Crimson
    Color(0xFF06B6D4), // Cyan
    Color(0xFFF97316), // Coral
    Color(0xFFEC4899), // Rose
    Color(0xFF475569), // Slate
  ];

  @override
  Widget build(BuildContext context) {
    final activeTheme = ref.watch(themeProvider);
    final allPalettes = AppThemePalette.palettes;

    return Container(
      height: MediaQuery.of(context).size.height * 0.82,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      decoration: BoxDecoration(
        color: activeTheme.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: activeTheme.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
          const SizedBox(height: 16),
          Text(
            'Tema & Görünüm Ayarları',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: activeTheme.primaryAccent,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Göz yormayan mat renk paletleri ve kişisel renk tercihleriniz',
            textAlign: TextAlign.center,
            style: TextStyle(color: activeTheme.subtitleColor, fontSize: 12),
          ),
          const SizedBox(height: 16),

          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. ÖZEL RENK SEÇİCİ BÖLÜMÜ
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: activeTheme.primaryAccent.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: activeTheme.primaryAccent.withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.palette_rounded, color: activeTheme.primaryAccent, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              '🎨 Kendi Temanı Oluştur',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: activeTheme.primaryAccent,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Renk Paleti Düğmeleri
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: _userColorOptions.map((c) {
                            final isSel = _customColor.toARGB32() == c.toARGB32();
                            return GestureDetector(
                              onTap: () {
                                setState(() => _customColor = c);
                                ref.read(themeProvider.notifier).ozelTemaOlustur(c, _customIsDark);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: c,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSel ? activeTheme.textColor : Colors.transparent,
                                    width: isSel ? 3.0 : 0.0,
                                  ),
                                ),
                                child: isSel ? const Icon(Icons.check, color: Colors.white, size: 18) : null,
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),

                        // Arka Plan Modu (Açık / Koyu)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Arka Plan Modu:',
                              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: activeTheme.textColor),
                            ),
                            Row(
                              children: [
                                ChoiceChip(
                                  label: const Text('☀️ Açık', style: TextStyle(fontSize: 11)),
                                  selected: !_customIsDark,
                                  selectedColor: activeTheme.primaryAccent,
                                  onSelected: (val) {
                                    if (val) {
                                      setState(() => _customIsDark = false);
                                      ref.read(themeProvider.notifier).ozelTemaOlustur(_customColor, false);
                                    }
                                  },
                                ),
                                const SizedBox(width: 6),
                                ChoiceChip(
                                  label: const Text('🌙 Koyu', style: TextStyle(fontSize: 11)),
                                  selected: _customIsDark,
                                  selectedColor: activeTheme.primaryAccent,
                                  onSelected: (val) {
                                    if (val) {
                                      setState(() => _customIsDark = true);
                                      ref.read(themeProvider.notifier).ozelTemaOlustur(_customColor, true);
                                    }
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  Text(
                    'Hazır Renk Paletleri',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: activeTheme.textColor),
                  ),
                  const SizedBox(height: 10),

                  // 2. HAZIR PALETLER LİSTESİ
                  ...allPalettes.map((palette) {
                    final isSelected = palette.id == activeTheme.id;

                    return GestureDetector(
                      onTap: () {
                        ref.read(themeProvider.notifier).temaDegistir(palette.id);
                        Navigator.pop(context);
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: palette.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected ? palette.primaryAccent : palette.cardBorder,
                            width: isSelected ? 2.0 : 1.0,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: palette.primaryAccent,
                                border: Border.all(color: palette.textColor.withValues(alpha: 0.3), width: 1.5),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    palette.name,
                                    style: TextStyle(
                                      color: isSelected ? palette.primaryAccent : palette.textColor,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                  Text(
                                    palette.category,
                                    style: TextStyle(
                                      color: palette.subtitleColor,
                                      fontSize: 10.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              Icon(
                                Icons.check_circle_rounded,
                                color: palette.primaryAccent,
                                size: 20,
                              ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
