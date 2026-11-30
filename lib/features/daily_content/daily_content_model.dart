class DailyContentModel {
  final int id;
  final String verse;
  final String verseSource;
  final String hadith;
  final String hadithSource;
  final String pray;
  final String praySource;
  final String risaleAphorism;
  final String risaleAphorismOttoman;
  final String risaleSource;

  DailyContentModel({
    required this.id,
    required this.verse,
    required this.verseSource,
    required this.hadith,
    required this.hadithSource,
    required this.pray,
    required this.praySource,
    required this.risaleAphorism,
    required this.risaleAphorismOttoman,
    required this.risaleSource,
  });

  factory DailyContentModel.fromJson(Map<String, dynamic> json) {
    return DailyContentModel(
      id: json['id'] ?? 0,
      verse: json['verse'] ?? "",
      verseSource: json['verseSource'] ?? "",
      hadith: json['hadith'] ?? "",
      hadithSource: json['hadithSource'] ?? "",
      pray: json['pray'] ?? "",
      praySource: json['praySource'] ?? "",
      risaleAphorism: json['risaleAphorism'] ?? "",
      risaleAphorismOttoman: json['risaleAphorismOttoman'] ?? "",
      risaleSource: json['risaleSource'] ?? "",
    );
  }
}
