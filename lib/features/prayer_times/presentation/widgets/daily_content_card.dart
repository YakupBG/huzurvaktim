import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../social_share/social_share_dialog.dart';

class DailyContentItemData {
  final String baslik;
  final String icerik;
  final String? osmanlicaIcerik;
  final String kaynak;
  final IconData icon;

  const DailyContentItemData({
    required this.baslik,
    required this.icerik,
    this.osmanlicaIcerik,
    required this.kaynak,
    required this.icon,
  });
}

class DailyContentCarousel extends ConsumerStatefulWidget {
  final List<DailyContentItemData> items;

  const DailyContentCarousel({
    super.key,
    required this.items,
  });

  @override
  ConsumerState<DailyContentCarousel> createState() => _DailyContentCarouselState();
}

class _DailyContentCarouselState extends ConsumerState<DailyContentCarousel> {
  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 1.0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeProvider);
    if (widget.items.isEmpty) return const SizedBox();

    return Column(
      children: [
        // Kaydırmalı Kartlar Alanı
        SizedBox(
          height: 210,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemCount: widget.items.length,
            itemBuilder: (context, index) {
              final item = widget.items[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2.0),
                child: DailyContentCard(
                  baslik: item.baslik,
                  icerik: item.icerik,
                  osmanlicaIcerik: item.osmanlicaIcerik,
                  kaynak: item.kaynak,
                  icon: item.icon,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),

        // Sayfa Gösterge Noktaları (Pill Dots Indicator)
        if (widget.items.length > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(widget.items.length, (index) {
              final isSelected = index == _currentPage;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: isSelected ? 22 : 7,
                height: 7,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: isSelected
                      ? theme.primaryAccent
                      : theme.subtitleColor.withValues(alpha: 0.3),
                ),
              );
            }),
          ),
      ],
    );
  }
}

class DailyContentCard extends ConsumerWidget {
  final String baslik;
  final String icerik;
  final String? osmanlicaIcerik;
  final String kaynak;
  final IconData icon;

  const DailyContentCard({
    super.key,
    required this.baslik,
    required this.icerik,
    this.osmanlicaIcerik,
    required this.kaynak,
    required this.icon,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);

    return Container(
      decoration: BoxDecoration(
        color: theme.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.cardBorder,
          width: 1.0,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Üst Başlık & İkon & Paylaş Butonu
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: theme.primaryAccent.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: theme.primaryAccent, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    baslik,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: theme.primaryAccent,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) => SocialShareDialog(
                          baslik: baslik,
                          icerik: icerik,
                          osmanlicaIcerik: osmanlicaIcerik,
                          kaynak: kaynak,
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(6.0),
                      child: Icon(
                        Icons.share_rounded,
                        color: theme.primaryAccent,
                        size: 19,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // İçerik Metni (Okunaklı Typografik Alan)
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (osmanlicaIcerik != null && osmanlicaIcerik!.isNotEmpty) ...[
                      Align(
                        alignment: Alignment.centerRight,
                        child: Directionality(
                          textDirection: TextDirection.rtl,
                          child: Text(
                            osmanlicaIcerik!,
                            style: TextStyle(
                              fontFamily: 'HusrevHatti',
                              fontSize: 23,
                              height: 1.8,
                              color: theme.primaryAccent,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '“ ',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: theme.primaryAccent.withValues(alpha: 0.6),
                            height: 1.0,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            icerik,
                            style: TextStyle(
                              fontSize: 14.5,
                              height: 1.55,
                              fontWeight: FontWeight.w500,
                              color: theme.textColor,
                              letterSpacing: 0.1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Alt Kaynak Metni
            if (kaynak.isNotEmpty) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.bottomRight,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: theme.primaryAccent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '— $kaynak',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: theme.primaryAccent,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
