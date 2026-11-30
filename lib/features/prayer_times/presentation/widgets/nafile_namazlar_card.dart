import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/utils/prayer_helper.dart';
import '../../prayer_times_model.dart';
import 'bildirim_ayarlari_modal.dart';

class NafileNamazlarCard extends ConsumerWidget {
  final PrayerTimesModel vakitler;

  const NafileNamazlarCard({
    super.key,
    required this.vakitler,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    final nafileList = getNafilePrayers(vakitler);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.primaryAccent.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.auto_awesome_rounded, color: theme.primaryAccent, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Peygamberimizin Sünneti Nafile Namazlar',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: theme.primaryAccent,
                      ),
                    ),
                    Text(
                      'Resûlullah (s.a.v.) efendimizin kılınma aralığı içindeki nafile ibadetleri',
                      style: TextStyle(fontSize: 11, color: theme.subtitleColor),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.alarm_on_rounded, color: theme.primaryAccent, size: 22),
                tooltip: 'Nafile Namaz Alarmları',
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => const BildirimAyarlariModal(),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: theme.textColor.withValues(alpha: 0.1)),
          const SizedBox(height: 12),

          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: nafileList.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final nafile = nafileList[index];
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: nafile.isActive
                      ? theme.primaryAccent.withValues(alpha: 0.12)
                      : theme.gradientBackground.first.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: nafile.isActive ? theme.primaryAccent : theme.cardBorder,
                    width: nafile.isActive ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            nafile.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                              color: nafile.isActive ? theme.primaryAccent : theme.textColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: nafile.isActive
                                ? theme.primaryAccent
                                : theme.subtitleColor.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            nafile.isActive ? '🟢 VAKTİ İÇİNDESİNİZ' : '⏳ Kılınma Aralığı',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                              color: nafile.isActive ? theme.onPrimary : theme.subtitleColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    Row(
                      children: [
                        Icon(Icons.schedule_rounded, size: 14, color: theme.primaryAccent),
                        const SizedBox(width: 5),
                        Text(
                          'Kılınma Aralığı: ${nafile.timeRangeStr}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: theme.textColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),

                    Text(
                      nafile.bestTimeStr,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: theme.primaryAccent,
                      ),
                    ),
                    const SizedBox(height: 4),

                    Text(
                      nafile.description,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: theme.subtitleColor,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
