import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/utils/prayer_helper.dart';
import '../../prayer_times_model.dart';
import 'nafile_namazlar_card.dart';

class CountdownCard extends ConsumerStatefulWidget {
  final PrayerTimesModel vakitler;
  const CountdownCard({super.key, required this.vakitler});

  @override
  ConsumerState<CountdownCard> createState() => _CountdownCardState();
}

class _CountdownCardState extends ConsumerState<CountdownCard> {
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _getGregorianDateStr() {
    final now = DateTime.now();
    final months = [
      'Ocak',
      'Şubat',
      'Mart',
      'Nisan',
      'Mayıs',
      'Haziran',
      'Temmuz',
      'Ağustos',
      'Eylül',
      'Ekim',
      'Kasım',
      'Aralık',
    ];
    return '${now.day} ${months[now.month - 1]} ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    final info = getNextPrayer(widget.vakitler);
    final formattedTime = formatDuration(info.remaining);
    final theme = ref.watch(themeProvider);

    final nafileList = getNafilePrayers(widget.vakitler);
    final activeNafile = nafileList.cast<NafilePrayerInfo?>().firstWhere(
      (n) => n?.isActive == true,
      orElse: () => null,
    );

    return Container(
      decoration: BoxDecoration(
        color: theme.cardBackground,
        borderRadius: BorderRadius.circular(20), // M3 rounded-2xl
        border: Border.all(color: theme.cardBorder, width: 1.0),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 18.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.access_time_filled_rounded,
                  color: theme.primaryAccent,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  '${info.name.toUpperCase()} VAKTİNE KALAN',
                  style: TextStyle(
                    color: theme.primaryAccent,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.8,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              formattedTime,
              style: TextStyle(
                color: theme.textColor,
                fontSize: 44,
                fontWeight: FontWeight.bold,
                letterSpacing: 2.0,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: theme.primaryAccent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '📅 ${_getGregorianDateStr()}  •  ${(widget.vakitler.hicriTarihUzun != null && widget.vakitler.hicriTarihUzun!.trim().isNotEmpty) ? widget.vakitler.hicriTarihUzun! : getHijriDateString(DateTime.now())} (Hicri)',
                style: TextStyle(
                  color: theme.primaryAccent,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 10),
            InkWell(
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => Container(
                    height: MediaQuery.of(context).size.height * 0.75,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.cardBackground,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                      border: Border.all(color: theme.cardBorder),
                    ),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: NafileNamazlarCard(vakitler: widget.vakitler),
                    ),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: activeNafile != null
                      ? theme.primaryAccent.withValues(alpha: 0.18)
                      : theme.cardBackground.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: activeNafile != null
                        ? theme.primaryAccent.withValues(alpha: 0.6)
                        : theme.cardBorder,
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      color: theme.primaryAccent,
                      size: 15,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        activeNafile != null
                            ? '🔴 Şu An Vakti: ${activeNafile.title} (${activeNafile.timeRangeStr})'
                            : '✨ Sünnet Nafile Namazlar (Teheccüd, Kuşluk, Evvâbîn)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: theme.primaryAccent,
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: theme.primaryAccent,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
