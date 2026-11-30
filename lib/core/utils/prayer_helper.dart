import '../../features/prayer_times/prayer_times_model.dart';

class NextPrayerInfo {
  final String name;
  final Duration remaining;
  final int targetEpochMillis;
  NextPrayerInfo(this.name, this.remaining, this.targetEpochMillis);
}

class _PrayerDateTime {
  final String name;
  final DateTime dateTime;
  _PrayerDateTime(this.name, this.dateTime);
}

NextPrayerInfo getNextPrayer(PrayerTimesModel vakitler) {
  final locationNow = DateTime.now().toUtc().add(Duration(hours: vakitler.timezoneOffset));
  
  DateTime parseTime(String timeStr, {bool tomorrow = false}) {
    final parts = timeStr.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    return DateTime(locationNow.year, locationNow.month, locationNow.day + (tomorrow ? 1 : 0), hour, minute);
  }

  final imsak = parseTime(vakitler.imsak);
  final gunes = parseTime(vakitler.gunes);
  final ogle = parseTime(vakitler.ogle);
  final ikindi = parseTime(vakitler.ikindi);
  final aksam = parseTime(vakitler.aksam);
  final yatsi = parseTime(vakitler.yatsi);

  final list = [
    _PrayerDateTime('İmsak', imsak),
    _PrayerDateTime('Güneş', gunes),
    _PrayerDateTime('Öğle', ogle),
    _PrayerDateTime('İkindi', ikindi),
    _PrayerDateTime('Akşam', aksam),
    _PrayerDateTime('Yatsı', yatsi),
  ];

  final virtualNow = DateTime(
    locationNow.year,
    locationNow.month,
    locationNow.day,
    locationNow.hour,
    locationNow.minute,
    locationNow.second,
  );

  for (final item in list) {
    if (item.dateTime.isAfter(virtualNow)) {
      return NextPrayerInfo(item.name, item.dateTime.difference(virtualNow), item.dateTime.millisecondsSinceEpoch);
    }
  }

  String nextImsakStr = vakitler.imsak;
  if (vakitler.dailyList.length > 1) {
    nextImsakStr = vakitler.dailyList[1].imsak;
  }
  final tomorrowImsak = parseTime(nextImsakStr, tomorrow: true);
  return NextPrayerInfo('İmsak', tomorrowImsak.difference(virtualNow), tomorrowImsak.millisecondsSinceEpoch);
}

String getActivePrayerName(PrayerTimesModel vakitler) {
  final locationNow = DateTime.now().toUtc().add(Duration(hours: vakitler.timezoneOffset));
  
  DateTime parseTime(String timeStr) {
    final parts = timeStr.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    return DateTime(locationNow.year, locationNow.month, locationNow.day, hour, minute);
  }

  final imsak = parseTime(vakitler.imsak);
  final gunes = parseTime(vakitler.gunes);
  final ogle = parseTime(vakitler.ogle);
  final ikindi = parseTime(vakitler.ikindi);
  final aksam = parseTime(vakitler.aksam);
  final yatsi = parseTime(vakitler.yatsi);

  final virtualNow = DateTime(
    locationNow.year,
    locationNow.month,
    locationNow.day,
    locationNow.hour,
    locationNow.minute,
    locationNow.second,
  );

  if (virtualNow.isBefore(imsak)) return 'Yatsı';
  if (virtualNow.isBefore(gunes)) return 'İmsak';
  if (virtualNow.isBefore(ogle)) return 'Güneş';
  if (virtualNow.isBefore(ikindi)) return 'Öğle';
  if (virtualNow.isBefore(aksam)) return 'İkindi';
  if (virtualNow.isBefore(yatsi)) return 'Akşam';
  return 'Yatsı';
}

String formatDuration(Duration d) {
  final hours = d.inHours.toString().padLeft(2, '0');
  final minutes = (d.inMinutes % 60).toString().padLeft(2, '0');
  final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
  return '$hours:$minutes:$seconds';
}

class NafilePrayerInfo {
  final String title;
  final String timeRangeStr;
  final String bestTimeStr;
  final String description;
  final bool isActive;
  final DateTime startTime;
  final DateTime endTime;
  final String iconName;

  NafilePrayerInfo({
    required this.title,
    required this.timeRangeStr,
    required this.bestTimeStr,
    required this.description,
    required this.isActive,
    required this.startTime,
    required this.endTime,
    required this.iconName,
  });
}

List<NafilePrayerInfo> getNafilePrayers(PrayerTimesModel vakitler) {
  final locationNow = DateTime.now().toUtc().add(Duration(hours: vakitler.timezoneOffset));

  DateTime parseTime(String timeStr, {int dayOffset = 0}) {
    final parts = timeStr.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    return DateTime(locationNow.year, locationNow.month, locationNow.day + dayOffset, hour, minute);
  }

  String formatHM(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  final virtualNow = DateTime(
    locationNow.year,
    locationNow.month,
    locationNow.day,
    locationNow.hour,
    locationNow.minute,
    locationNow.second,
  );

  final imsak = parseTime(vakitler.imsak);
  final gunes = parseTime(vakitler.gunes);
  final ogle = parseTime(vakitler.ogle);
  final aksam = parseTime(vakitler.aksam);
  final yatsi = parseTime(vakitler.yatsi);

  // 1. TEHECCÜD NAMAZI (Tahajjud)
  // Gecenin son 1/3'ü en faziletli zamandır.
  // Gece = Akşam'dan İmsak'a kadar olan süre.
  DateTime nightStart;
  DateTime nightEnd;

  if (virtualNow.isBefore(imsak)) {
    // Gece 00:00 ile İmsak arası
    nightStart = parseTime(vakitler.aksam, dayOffset: -1);
    nightEnd = imsak;
  } else {
    // İmsak'tan sonra gün içindeyiz veya akşamdan sonrayız
    nightStart = aksam;
    nightEnd = parseTime(vakitler.imsak, dayOffset: 1);
  }

  DateTime teheccudStart = (virtualNow.isBefore(imsak))
      ? parseTime(vakitler.yatsi, dayOffset: -1)
      : yatsi;
  DateTime teheccudEnd = nightEnd;

  final totalNightMinutes = nightEnd.difference(nightStart).inMinutes;
  final oneThirdMinutes = (totalNightMinutes / 3).round();
  final bestTeheccudStart = nightEnd.subtract(Duration(minutes: oneThirdMinutes));

  final isTeheccudActive = !virtualNow.isBefore(teheccudStart) && virtualNow.isBefore(teheccudEnd);

  // 2. İŞRAK & KUŞLUK (DUHÂ) NAMAZI
  // Güneş + 45 dk (Kerahet çıkışı) - Öğle - 45 dk (Zeval öncesi)
  final israkStart = gunes.add(const Duration(minutes: 45));
  final israkEnd = ogle.subtract(const Duration(minutes: 45));
  final isIsrakActive = !virtualNow.isBefore(israkStart) && virtualNow.isBefore(israkEnd);

  // 3. EVVÂBÎN NAMAZI
  // Akşam namazı vaktinden Yatsı vaktine kadar kılınan sünnet namaz
  final evvabinStart = aksam;
  final evvabinEnd = yatsi;
  final isEvvabinActive = !virtualNow.isBefore(evvabinStart) && virtualNow.isBefore(evvabinEnd);

  return [
    NafilePrayerInfo(
      title: '🌙 Teheccüd Namazı',
      timeRangeStr: '${formatHM(teheccudStart)} - ${formatHM(teheccudEnd)}',
      bestTimeStr: 'En Faziletli Vakit: ${formatHM(bestTeheccudStart)} - ${formatHM(teheccudEnd)} (Gecenin Son 1/3\'ü)',
      description: 'Peygamber Efendimizin (s.a.v.) gecenin bir kısmında uyuyup uyandıktan sonra kıldığı, farzlardan sonra en faziletli namazdır. En az 2 rekat, en faziletlisi 2\'şer rekat selam vererek 8 rekat kılmaktır (2, 4, 6 veya 8 rekat).',
      isActive: isTeheccudActive,
      startTime: teheccudStart,
      endTime: teheccudEnd,
      iconName: 'nightlight_round',
    ),
    NafilePrayerInfo(
      title: '☀️ İşrak & Kuşluk (Duhâ) Namazı',
      timeRangeStr: '${formatHM(israkStart)} - ${formatHM(israkEnd)}',
      bestTimeStr: 'Kerahet vaktinin çıkmasıyla başlar, zeval öncesine kadar sürer',
      description: 'Güneş yükseldikten sonra kılınan şükür ve rızık bereketi namazıdır (2-8 rekat).',
      isActive: isIsrakActive,
      startTime: israkStart,
      endTime: israkEnd,
      iconName: 'wb_sunny_rounded',
    ),
    NafilePrayerInfo(
      title: '🌆 Evvâbîn Namazı',
      timeRangeStr: '${formatHM(evvabinStart)} - ${formatHM(evvabinEnd)}',
      bestTimeStr: 'Akşam namazı eda edildikten hemen sonra',
      description: 'Allah\'a sığınan ve tövbe edenlerin Akşam ile Yatsı arası kıldığı namazdır (2-6 rekat).',
      isActive: isEvvabinActive,
      startTime: evvabinStart,
      endTime: evvabinEnd,
      iconName: 'wb_twilight_rounded',
    ),
  ];
}

String getHijriDateString(DateTime date) {
  final day = date.day;
  final month = date.month;
  final year = date.year;

  var m = month;
  var y = year;
  if (m < 3) {
    y -= 1;
    m += 12;
  }
  var a = (y / 100).floor();
  var b = 2 - a + (a / 4).floor();
  if (y < 1583) b = 0;

  // Tam sayı Jülyen Günü (öğle vakti baz alınır, .5 floating point kesintisi önlenir)
  var jd = ((365.25 * (y + 4716)).floor() + (30.6001 * (m + 1)).floor() + day + b - 1524).toInt();

  var l = jd - 1948440 + 10632;
  var n = ((l - 1) / 10631).floor();
  l = l - 10631 * n + 354;
  var j = (((10985 - l) / 5316).floor()) * (((50 * l) / 17719).floor()) + (((l / 5670).floor()) * (((43 * l) / 15238).floor()));
  l = l - (((30 - j) / 15).floor()) * (((17719 * j) / 50).floor()) - ((j / 16).floor()) * (((15238 * j) / 43).floor()) + 29;
  var m2 = ((24 * l) / 709).floor();
  var d2 = l - ((709 * m2) / 24).floor();
  var y2 = 30 * n + j - 30;

  final hijriMonths = [
    'Muharrem',
    'Safer',
    'Rebiülevvel',
    'Rebiülahir',
    'Cemaziyelevvel',
    'Cemaziyelahir',
    'Recep',
    'Şaban',
    'Ramazan',
    'Şevval',
    'Zilkade',
    'Zilhicce'
  ];

  var hDay = d2.toInt();
  if (hDay <= 0) hDay = 1;
  final hMonthIdx = (m2.toInt() - 1).clamp(0, 11);
  final hYear = y2.toInt();

  return '$hDay ${hijriMonths[hMonthIdx]} $hYear';
}
