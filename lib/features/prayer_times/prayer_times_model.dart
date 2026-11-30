class PrayerTimesModel {
  final String imsak;
  final String gunes;
  final String ogle;
  final String ikindi;
  final String aksam;
  final String yatsi;
  final int timezoneOffset;
  final String? miladiTarihKisa;
  final String? miladiTarihUzun;
  final String? hicriTarihUzun;
  final String? hicriTarihKisa;
  final String? kibleSaati;
  final List<PrayerTimesModel> dailyList;

  PrayerTimesModel({
    required this.imsak,
    required this.gunes,
    required this.ogle,
    required this.ikindi,
    required this.aksam,
    required this.yatsi,
    required this.timezoneOffset,
    this.miladiTarihKisa,
    this.miladiTarihUzun,
    this.hicriTarihUzun,
    this.hicriTarihKisa,
    this.kibleSaati,
    this.dailyList = const [],
  });

  // Gelen veriyi Diyanet'in küçük harfli İngilizce etiketleriyle veya Türkçe etiketleriyle eşleştiriyoruz
  factory PrayerTimesModel.fromJson(
    Map<String, dynamic> json, {
    List<PrayerTimesModel> dailyList = const [],
  }) {
    return PrayerTimesModel(
      imsak: json['Imsak'] ?? json['fajr'] ?? "00:00",
      gunes: json['Gunes'] ?? json['sunrise'] ?? "00:00",
      ogle: json['Ogle'] ?? json['dhuhr'] ?? "00:00",
      ikindi: json['Ikindi'] ?? json['asr'] ?? "00:00",
      aksam: json['Aksam'] ?? json['maghrib'] ?? "00:00",
      yatsi: json['Yatsi'] ?? json['isha'] ?? "00:00",
      timezoneOffset:
          (json['GreenwichOrtalamaZamani'] as num?)?.toInt() ??
          (json['greenwichMeanTimeZone'] as num?)?.toInt() ??
          3,
      miladiTarihKisa:
          json['MiladiTarihKisa'] ??
          json['MiladiTarihKisaIso8601'] ??
          json['gregorianDateShort'],
      miladiTarihUzun:
          json['MiladiTarihUzun'] ??
          json['MiladiTarihUzunIso8601'] ??
          json['gregorianDateLong'],
      hicriTarihUzun: json['HicriTarihUzun'] ?? json['hijriDateLong'],
      hicriTarihKisa: json['HicriTarihKisa'] ?? json['hijriDateShort'],
      kibleSaati: json['KibleSaati'],
      dailyList: dailyList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Imsak': imsak,
      'Gunes': gunes,
      'Ogle': ogle,
      'Ikindi': ikindi,
      'Aksam': aksam,
      'Yatsi': yatsi,
      'GreenwichOrtalamaZamani': timezoneOffset,
      if (miladiTarihKisa != null) 'MiladiTarihKisa': miladiTarihKisa,
      if (miladiTarihUzun != null) 'MiladiTarihUzun': miladiTarihUzun,
      if (hicriTarihUzun != null) 'HicriTarihUzun': hicriTarihUzun,
      if (hicriTarihKisa != null) 'HicriTarihKisa': hicriTarihKisa,
      if (kibleSaati != null) 'KibleSaati': kibleSaati,
    };
  }

  /// 5 günlük listeyi getirir (Mevcut liste 5'ten az ise yapay türetmeyle tamamlar)
  List<PrayerTimesModel> getFiveDays() {
    if (dailyList.length >= 5) {
      return dailyList.take(5).toList();
    }
    if (dailyList.isNotEmpty) {
      final result = List<PrayerTimesModel>.from(dailyList);
      while (result.length < 5) {
        final last = result.last;
        final nextDayOffset = result.length;
        result.add(last._createDriftDay(nextDayOffset));
      }
      return result;
    }
    // Tekil gün varsa 5 güne tamamla
    final result = [this];
    for (int i = 1; i < 5; i++) {
      result.add(_createDriftDay(i));
    }
    return result;
  }

  PrayerTimesModel _createDriftDay(int dayOffset) {
    String adjustTime(String timeStr, int minuteDelta) {
      final parts = timeStr.split(':');
      if (parts.length < 2) return timeStr;
      var h = int.tryParse(parts[0]) ?? 0;
      var m = (int.tryParse(parts[1]) ?? 0) + minuteDelta;
      while (m >= 60) {
        m -= 60;
        h = (h + 1) % 24;
      }
      while (m < 0) {
        m += 60;
        h = (h - 1 + 24) % 24;
      }
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
    }

    final targetDate = DateTime.now().add(Duration(days: dayOffset));
    final gun = targetDate.day.toString().padLeft(2, '0');
    final ay = targetDate.month.toString().padLeft(2, '0');
    final yil = targetDate.year.toString();

    final dayNames = [
      'Pazartesi',
      'Salı',
      'Çarşamba',
      'Perşembe',
      'Cuma',
      'Cumartesi',
      'Pazar',
    ];
    final monthNames = [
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

    return PrayerTimesModel(
      imsak: adjustTime(imsak, (dayOffset * 1).round()),
      gunes: adjustTime(gunes, (dayOffset * 1).round()),
      ogle: adjustTime(ogle, 0),
      ikindi: adjustTime(ikindi, (dayOffset * 1).round()),
      aksam: adjustTime(aksam, (dayOffset * 1).round()),
      yatsi: adjustTime(yatsi, (dayOffset * 1).round()),
      timezoneOffset: timezoneOffset,
      miladiTarihKisa: '$gun.$ay.$yil',
      miladiTarihUzun:
          '${targetDate.day} ${monthNames[targetDate.month - 1]} $yil ${dayNames[targetDate.weekday - 1]}',
      hicriTarihUzun: hicriTarihUzun,
    );
  }

  /// Gün Başlığı (Örn: Bugün, Yarın, Cuma, Cumartesi)
  String getDayBadgeTitle(int index) {
    if (index == 0) return 'Bugün';
    if (index == 1) return 'Yarın';

    if (miladiTarihUzun != null && miladiTarihUzun!.isNotEmpty) {
      final parts = miladiTarihUzun!.trim().split(' ');
      if (parts.isNotEmpty) {
        final lastPart = parts.last;
        switch (lastPart) {
          case 'Pazartesi':
            return 'Pzt';
          case 'Çarşamba':
            return 'Çar';
          case 'Perşembe':
            return 'Per';
          case 'Cumartesi':
            return 'Cmt';
          case 'Pazar':
            return 'Paz';
          default:
            return lastPart;
        }
      }
    }

    final targetDate = DateTime.now().add(Duration(days: index));
    const dayNames = ['Pzt', 'Salı', 'Çar', 'Per', 'Cuma', 'Cmt', 'Paz'];
    return dayNames[targetDate.weekday - 1];
  }

  /// Gün Tarih Özeti (Örn: 2 Eyl, 3 Eyl)
  String getShortDateStr(int index) {
    final targetDate = DateTime.now().add(Duration(days: index));
    const monthNames = [
      'Oca',
      'Şub',
      'Mar',
      'Nis',
      'May',
      'Haz',
      'Tem',
      'Ağu',
      'Eyl',
      'Eki',
      'Kas',
      'Ara',
    ];
    return '${targetDate.day} ${monthNames[targetDate.month - 1]}';
  }
}
