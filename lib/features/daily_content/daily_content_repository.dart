import 'daily_content_model.dart';
import 'data/hadiths_data.dart';
import 'data/prayers_data.dart';
import 'data/risale_quotes_data.dart';
import 'data/verses_data.dart';

class DailyContentRepository {
  /// 366 günlük (artık yıllar dahil 1 tam yıl) benzersiz Ayet, Hadis, Dua ve Günün Sözü havuzu.
  static final List<DailyContentModel> allContents = List.unmodifiable(
    List.generate(366, (index) {
      final verse = versesData[index % versesData.length];
      final hadith = hadithsData[index % hadithsData.length];
      final pray = prayersData[index % prayersData.length];
      final risale = risaleQuotesData[index % risaleQuotesData.length];

      return DailyContentModel(
        id: index + 1,
        verse: verse.$1,
        verseSource: verse.$2,
        hadith: hadith.$1,
        hadithSource: hadith.$2,
        pray: pray.$1,
        praySource: pray.$2,
        risaleAphorism: risale.$1,
        risaleAphorismOttoman: risale.$2,
        risaleSource: risale.$3,
      );
    }),
  );

  static DailyContentModel getTodayContent([DateTime? date]) {
    final now = date ?? DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    final dayIndex = dayOfYear.clamp(0, allContents.length - 1) % allContents.length;
    return allContents[dayIndex];
  }
}
