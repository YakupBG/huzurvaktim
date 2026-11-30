import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/theme_provider.dart';

class SocialShareDialog extends ConsumerWidget {
  final String baslik;
  final String icerik;
  final String? osmanlicaIcerik;
  final String kaynak;

  const SocialShareDialog({
    super.key,
    required this.baslik,
    required this.icerik,
    this.osmanlicaIcerik,
    required this.kaynak,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeTheme = ref.watch(themeProvider);

    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: activeTheme.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: activeTheme.cardBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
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

          Row(
            children: [
              Icon(Icons.share_rounded, color: activeTheme.primaryAccent, size: 24),
              const SizedBox(width: 10),
              Text(
                'Sosyal Medyada Paylaş',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: activeTheme.primaryAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: activeTheme.backgroundColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: activeTheme.primaryAccent, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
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
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Huzur Vaktim • $baslik',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: activeTheme.primaryAccent,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                Divider(height: 20, color: activeTheme.textColor.withValues(alpha: 0.24)),
                if (osmanlicaIcerik != null && osmanlicaIcerik!.isNotEmpty) ...[
                  Align(
                    alignment: Alignment.centerRight,
                    child: Directionality(
                      textDirection: TextDirection.rtl,
                      child: Text(
                        osmanlicaIcerik!,
                        style: TextStyle(
                          fontFamily: 'HusrevHatti',
                          fontSize: 22,
                          height: 1.8,
                          color: activeTheme.primaryAccent,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                Text(
                  '"$icerik"',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    fontStyle: FontStyle.italic,
                    color: activeTheme.textColor,
                  ),
                ),
                if (kaynak.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Text(
                      '— $kaynak',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: activeTheme.primaryAccent,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    'Huzur Vaktim Ezan Vakitleri',
                    style: TextStyle(fontSize: 10, color: activeTheme.subtitleColor),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          ElevatedButton.icon(
            icon: Icon(Icons.send_rounded, color: activeTheme.onPrimary),
            label: Text(
              'WhatsApp / Instagram / X ile Paylaş',
              style: TextStyle(color: activeTheme.onPrimary, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: activeTheme.primaryAccent,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () {
              Navigator.pop(context);
              String textToShare = '🕌 Huzur Vaktim • $baslik\n\n';
              if (osmanlicaIcerik != null && osmanlicaIcerik!.isNotEmpty) {
                textToShare += '$osmanlicaIcerik\n\n';
              }
              textToShare += '"$icerik"\n\n— $kaynak\n\nHuzur Vaktim Ezan Vakitleri Uygulamasından Paylaşıldı';
              Share.share(textToShare);
            },
          ),
        ],
      ),
    );
  }
}
