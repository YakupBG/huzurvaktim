import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/theme/theme_provider.dart';
import '../../prayer_times/presentation/screens/konum_secim_ekrani.dart';
import '../../prayer_times/presentation/widgets/bildirim_ayarlari_modal.dart';
import '../../prayer_times/presentation/widgets/tema_secim_modal.dart';

class AyarlarModal extends ConsumerWidget {
  const AyarlarModal({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeTheme = ref.watch(themeProvider);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      decoration: BoxDecoration(
        color: activeTheme.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: activeTheme.cardBorder),
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Tutamaç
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

            // Başlık
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.settings_rounded, color: activeTheme.primaryAccent, size: 22),
                const SizedBox(width: 8),
                Text(
                  'Ayarlar',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: activeTheme.primaryAccent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Huzur Vaktim Ezan Vakitleri Uygulama Yönetimi',
              textAlign: TextAlign.center,
              style: TextStyle(color: activeTheme.subtitleColor, fontSize: 12),
            ),
            const SizedBox(height: 18),

            // 1. Sesli Ezan & Bildirim Ayarları
            _buildSettingsCard(
              activeTheme: activeTheme,
              icon: Icons.notifications_active_rounded,
              title: 'Sesli Ezan & Bildirim Ayarları',
              subtitle: 'Ezan sesleri, vakit hatırlatmaları ve akıllı saat ayarları',
              highlight: true,
              onTap: () {
                Navigator.pop(context);
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => const BildirimAyarlariModal(),
                );
              },
            ),

            // 2. Tema & Görünüm Seçimi
            _buildSettingsCard(
              activeTheme: activeTheme,
              icon: Icons.palette_rounded,
              title: 'Tema & Görünüm Seçimi',
              subtitle: 'Dinamik vakit temaları ve renk paletleri',
              onTap: () {
                Navigator.pop(context);
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => const TemaSecimModal(),
                );
              },
            ),

            // 3. Konum Seçimi
            _buildSettingsCard(
              activeTheme: activeTheme,
              icon: Icons.location_on_rounded,
              title: 'Konum & İlçe Değiştir',
              subtitle: 'GPS ile otomatik konum bulma veya şehir/ilçe seçimi',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const KonumSecimEkrani(),
                  ),
                );
              },
            ),

            // 4. Uygulamayı Paylaş
            _buildSettingsCard(
              activeTheme: activeTheme,
              icon: Icons.share_rounded,
              title: 'Uygulamayı Tavsiye Et',
              subtitle: 'Huzur Vaktim Ezan Vakitleri\'ni sevdiklerinizle paylaşın',
              onTap: () {
                Navigator.pop(context);
                Share.share(
                  '🕌 Huzur Vaktim Ezan Vakitleri ile Diyanet uyumlu namaz vakitlerini, sesli ezan bildirimlerini, kıble pusulasını ve günlük ayet/hadisleri takip edebilirsiniz.',
                );
              },
            ),

            const SizedBox(height: 16),

            // Sürüm Bilgisi
            Center(
              child: Text(
                'Huzur Vaktim Ezan Vakitleri • Sürüm 1.0.0',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: activeTheme.subtitleColor,
                ),
              ),
            ),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsCard({
    required dynamic activeTheme,
    required IconData icon,
    required String title,
    required String subtitle,
    bool highlight = false,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: highlight
            ? activeTheme.primaryAccent.withValues(alpha: 0.10)
            : activeTheme.backgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlight
              ? activeTheme.primaryAccent.withValues(alpha: 0.4)
              : activeTheme.cardBorder,
        ),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        leading: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: activeTheme.primaryAccent.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: activeTheme.primaryAccent, size: 20),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.bold,
            color: activeTheme.textColor,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 11,
            color: activeTheme.subtitleColor,
          ),
        ),
        trailing: Icon(Icons.chevron_right_rounded, color: activeTheme.primaryAccent, size: 20),
        onTap: onTap,
      ),
    );
  }
}
