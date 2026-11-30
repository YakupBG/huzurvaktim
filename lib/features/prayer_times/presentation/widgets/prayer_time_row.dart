import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';

class PrayerTimeRow extends ConsumerWidget {
  final String vakitAdi;
  final String saat;
  final bool aktifMi;
  final bool isNafile;
  final IconData? icon;
  final VoidCallback? onTap;

  const PrayerTimeRow({
    super.key,
    required this.vakitAdi,
    required this.saat,
    this.aktifMi = false,
    this.isNafile = false,
    this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    final activeTextColor = theme.onPrimary;

    if (isNafile) {
      final cardColor = aktifMi
          ? theme.primaryAccent.withValues(alpha: 0.18)
          : theme.cardBackground.withValues(alpha: 0.6);
      final borderColor = aktifMi
          ? theme.primaryAccent
          : theme.cardBorder.withValues(alpha: 0.5);

      return AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: borderColor,
                  width: aktifMi ? 1.5 : 0.8,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: aktifMi
                          ? theme.primaryAccent.withValues(alpha: 0.25)
                          : theme.subtitleColor.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon ?? Icons.auto_awesome_rounded,
                      color: aktifMi
                          ? theme.primaryAccent
                          : theme.subtitleColor,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                vakitAdi,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: aktifMi
                                      ? FontWeight.bold
                                      : FontWeight.w600,
                                  color: aktifMi
                                      ? theme.primaryAccent
                                      : theme.textColor,
                                  letterSpacing: 0.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: aktifMi
                                    ? theme.primaryAccent
                                    : theme.subtitleColor.withValues(
                                        alpha: 0.15,
                                      ),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                aktifMi ? '🟢 VAKTİ İÇİNDE' : 'SÜNNET NAFİLE',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: aktifMi
                                      ? theme.onPrimary
                                      : theme.subtitleColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Aralık: $saat',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: aktifMi
                                ? FontWeight.w600
                                : FontWeight.normal,
                            color: aktifMi
                                ? theme.textColor
                                : theme.subtitleColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: aktifMi
                        ? theme.primaryAccent
                        : theme.subtitleColor.withValues(alpha: 0.5),
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.only(bottom: 5),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7.5),
      decoration: BoxDecoration(
        color: aktifMi ? theme.primaryAccent : theme.cardBackground,
        borderRadius: BorderRadius.circular(13), // M3 rounded-xl
        border: Border.all(
          color: aktifMi ? theme.primaryAccent : theme.cardBorder,
          width: 1.0,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              if (aktifMi) ...[
                Container(
                  width: 3.5,
                  height: 18,
                  decoration: BoxDecoration(
                    color: activeTextColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Text(
                vakitAdi,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: aktifMi ? FontWeight.bold : FontWeight.w500,
                  color: aktifMi ? activeTextColor : theme.textColor,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
          Text(
            saat,
            style: TextStyle(
              fontSize: 16.5,
              fontWeight: aktifMi ? FontWeight.bold : FontWeight.w600,
              color: aktifMi ? activeTextColor : theme.subtitleColor,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
