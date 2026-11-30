import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../prayer_times_model.dart';
import 'prayer_time_row.dart';

class FiveDaysPrayerView extends ConsumerStatefulWidget {
  final PrayerTimesModel vakitler;
  final String aktifVakit;
  final VoidCallback onOpenMonthly;

  const FiveDaysPrayerView({
    super.key,
    required this.vakitler,
    required this.aktifVakit,
    required this.onOpenMonthly,
  });

  @override
  ConsumerState<FiveDaysPrayerView> createState() => _FiveDaysPrayerViewState();
}

class _FiveDaysPrayerViewState extends ConsumerState<FiveDaysPrayerView> {
  late final PageController _pageController;
  int _selectedDayIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onDaySelected(int index) {
    if (_selectedDayIndex == index) return;
    setState(() => _selectedDayIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeProvider);
    final fiveDays = widget.vakitler.getFiveDays();

    final currentDayModel = fiveDays.length > _selectedDayIndex
        ? fiveDays[_selectedDayIndex]
        : fiveDays.first;

    final String dayBadgeTitle = currentDayModel.getDayBadgeTitle(_selectedDayIndex);
    final String dateSubtitle = currentDayModel.miladiTarihUzun ?? currentDayModel.miladiTarihKisa ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. ÜST BAŞLIK VE AYLIK VAKİTLER BUTONU
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: theme.primaryAccent.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.calendar_view_day_rounded,
                    color: theme.primaryAccent,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Namaz Vakitleri',
                  style: TextStyle(
                    fontSize: 17.5,
                    fontWeight: FontWeight.bold,
                    color: theme.textColor,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
            InkWell(
              onTap: widget.onOpenMonthly,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: theme.primaryAccent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: theme.primaryAccent.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_month_rounded, color: theme.primaryAccent, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      'Aylık Vakitler',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: theme.primaryAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // 2. 5 GÜNLÜK HIZLI SEÇİM BUTONLARI (Pills)
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: theme.cardBackground,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: theme.cardBorder, width: 1),
          ),
          child: Row(
            children: List.generate(fiveDays.length, (index) {
              final dayModel = fiveDays[index];
              final isSelected = _selectedDayIndex == index;
              final badgeTitle = dayModel.getDayBadgeTitle(index);
              final dateStr = dayModel.getShortDateStr(index);

              return Expanded(
                child: GestureDetector(
                  onTap: () => _onDaySelected(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    decoration: BoxDecoration(
                      color: isSelected ? theme.primaryAccent : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: theme.primaryAccent.withValues(alpha: 0.3),
                                blurRadius: 6,
                                offset: const Offset(0, 1.5),
                              )
                            ]
                          : null,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          badgeTitle,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                            color: isSelected ? theme.onPrimary : theme.textColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 1),
                        Text(
                          dateStr,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
                            color: isSelected
                                ? theme.onPrimary.withValues(alpha: 0.85)
                                : theme.subtitleColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 6),

        // 3. SEÇİLİ GÜN BİLGİ ŞERİDİ VE YÖN OKLARI
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 14,
                  color: _selectedDayIndex > 0
                      ? theme.primaryAccent
                      : theme.subtitleColor.withValues(alpha: 0.3),
                ),
                onPressed: _selectedDayIndex > 0
                    ? () => _onDaySelected(_selectedDayIndex - 1)
                    : null,
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      _selectedDayIndex == 0
                          ? 'Bugünün Vakitleri'
                          : _selectedDayIndex == 1
                              ? 'Yarının Vakitleri (İmsak Vakti Dahil)'
                              : '$dayBadgeTitle Vakitleri',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: theme.primaryAccent,
                      ),
                    ),
                    if (dateSubtitle.isNotEmpty) ...[
                      const SizedBox(height: 1),
                      Text(
                        dateSubtitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: theme.subtitleColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: _selectedDayIndex < fiveDays.length - 1
                      ? theme.primaryAccent
                      : theme.subtitleColor.withValues(alpha: 0.3),
                ),
                onPressed: _selectedDayIndex < fiveDays.length - 1
                    ? () => _onDaySelected(_selectedDayIndex + 1)
                    : null,
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),

        // 4. YATAY KAYDIRMALI VAKİTLER (PageView)
        Builder(
          builder: (context) {
            final textScaler = MediaQuery.textScalerOf(context);
            final double dynamicHeight = textScaler.scale(275.0).clamp(270.0, 330.0);

            return SizedBox(
              height: dynamicHeight,
              child: PageView.builder(
                controller: _pageController,
                physics: const BouncingScrollPhysics(),
                itemCount: fiveDays.length,
                onPageChanged: (index) {
                  setState(() => _selectedDayIndex = index);
                },
                itemBuilder: (context, index) {
                  final dayTimes = fiveDays[index];
                  final isToday = index == 0;

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2.0),
                    child: Column(
                      children: [
                        Expanded(
                          child: PrayerTimeRow(
                            vakitAdi: 'İmsak',
                            saat: dayTimes.imsak,
                            aktifMi: isToday && widget.aktifVakit == 'İmsak',
                          ),
                        ),
                        Expanded(
                          child: PrayerTimeRow(
                            vakitAdi: 'Güneş',
                            saat: dayTimes.gunes,
                            aktifMi: isToday && widget.aktifVakit == 'Güneş',
                          ),
                        ),
                        Expanded(
                          child: PrayerTimeRow(
                            vakitAdi: 'Öğle',
                            saat: dayTimes.ogle,
                            aktifMi: isToday && widget.aktifVakit == 'Öğle',
                          ),
                        ),
                        Expanded(
                          child: PrayerTimeRow(
                            vakitAdi: 'İkindi',
                            saat: dayTimes.ikindi,
                            aktifMi: isToday && widget.aktifVakit == 'İkindi',
                          ),
                        ),
                        Expanded(
                          child: PrayerTimeRow(
                            vakitAdi: 'Akşam',
                            saat: dayTimes.aksam,
                            aktifMi: isToday && widget.aktifVakit == 'Akşam',
                          ),
                        ),
                        Expanded(
                          child: PrayerTimeRow(
                            vakitAdi: 'Yatsı',
                            saat: dayTimes.yatsi,
                            aktifMi: isToday && widget.aktifVakit == 'Yatsı',
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        ),
        const SizedBox(height: 4),

        // 5. SAYFA GÖSTERGE NOKTALARI (Indicators)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(fiveDays.length, (index) {
            final isSelected = _selectedDayIndex == index;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: isSelected ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: isSelected
                    ? theme.primaryAccent
                    : theme.subtitleColor.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
      ],
    );
  }
}
