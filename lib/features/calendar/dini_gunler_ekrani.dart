import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/utils/prayer_helper.dart';
import '../prayer_times/prayer_times_model.dart';
import '../prayer_times/prayer_times_provider.dart';

class DiniGunlerEkrani extends ConsumerStatefulWidget {
  const DiniGunlerEkrani({super.key});

  @override
  ConsumerState<DiniGunlerEkrani> createState() => _DiniGunlerEkraniState();
}

class _DiniGunlerEkraniState extends ConsumerState<DiniGunlerEkrani> {
  bool _showPastEvents = false;

  static const List<String> _trMonths = [
    '',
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

  static String _formatGregorian(DateTime d) => '${d.day} ${_trMonths[d.month]} ${d.year}';

  static Map<String, dynamic> _day({
    required DateTime date,
    required String name,
    required String hijri,
    required String desc,
  }) {
    return {
      'year': date.year,
      'name': name,
      'hijri': hijri,
      'gregorian': _formatGregorian(date),
      'dateObj': date,
      'desc': desc,
    };
  }

  /// T.C. Diyanet İşleri Başkanlığı (vakithesaplama.diyanet.gov.tr) Resmi Dini Günler Listesi (2026 - 2030)
  static final List<Map<String, dynamic>> _diyanetResmiDiniGunler = [
    // ================= 2026 (1447 - 1448 Hicri) =================
    _day(
      date: DateTime(2026, 1, 15),
      name: 'Miraç Kandili',
      hijri: '26 Recep 1447',
      desc: 'Peygamber Efendimizin (s.a.v.) ilahi huzura yükseliş ve namazın farz kılındığı gece.',
    ),
    _day(
      date: DateTime(2026, 2, 2),
      name: 'Berat Kandili',
      hijri: '14 Şaban 1447',
      desc: 'Günahlardan arınma, mağfiret ve berat gecesi.',
    ),
    _day(
      date: DateTime(2026, 2, 19),
      name: 'Ramazan-ı Şerif Başlangıcı',
      hijri: '1 Ramazan 1447',
      desc: 'On bir ayın sultanı mübarek Ramazan oruç ayının ilk günü.',
    ),
    _day(
      date: DateTime(2026, 3, 16),
      name: 'Kadir Gecesi',
      hijri: '26 Ramazan 1447',
      desc: 'Kur’an-ı Kerim’in indirilmeye başlandığı bin aydan daha hayırlı gece.',
    ),
    _day(
      date: DateTime(2026, 3, 19),
      name: 'Ramazan Bayramı Arifesi',
      hijri: '29 Ramazan 1447',
      desc: 'Mübarek Ramazan Bayramı arife günü.',
    ),
    _day(
      date: DateTime(2026, 3, 20),
      name: 'Ramazan Bayramı (1. Gün)',
      hijri: '1 Şevval 1447',
      desc: 'Müslümanların sevinç, kardeşlik ve paylaşma bayramının birinci günü.',
    ),
    _day(
      date: DateTime(2026, 3, 21),
      name: 'Ramazan Bayramı (2. Gün)',
      hijri: '2 Şevval 1447',
      desc: 'Ramazan Bayramının ikinci günü.',
    ),
    _day(
      date: DateTime(2026, 3, 22),
      name: 'Ramazan Bayramı (3. Gün)',
      hijri: '3 Şevval 1447',
      desc: 'Ramazan Bayramının üçüncü günü.',
    ),
    _day(
      date: DateTime(2026, 5, 26),
      name: 'Kurban Bayramı Arifesi',
      hijri: '9 Zilhicce 1447',
      desc: 'Hac ibadetinin rüknü olan vakfe (Arafat) günü ve Kurban Bayramı arifesi.',
    ),
    _day(
      date: DateTime(2026, 5, 27),
      name: 'Kurban Bayramı (1. Gün)',
      hijri: '10 Zilhicce 1447',
      desc: 'Sadakat ve teslimiyetin nişanesi Kurban Bayramının birinci günü.',
    ),
    _day(
      date: DateTime(2026, 5, 28),
      name: 'Kurban Bayramı (2. Gün)',
      hijri: '11 Zilhicce 1447',
      desc: 'Kurban Bayramının ikinci günü.',
    ),
    _day(
      date: DateTime(2026, 5, 29),
      name: 'Kurban Bayramı (3. Gün)',
      hijri: '12 Zilhicce 1447',
      desc: 'Kurban Bayramının üçüncü günü.',
    ),
    _day(
      date: DateTime(2026, 5, 30),
      name: 'Kurban Bayramı (4. Gün)',
      hijri: '13 Zilhicce 1447',
      desc: 'Kurban Bayramının dördüncü günü.',
    ),
    _day(
      date: DateTime(2026, 6, 16),
      name: 'Hicri Yılbaşı (1448)',
      hijri: '1 Muharrem 1448',
      desc: 'Muharrem ayının ve 1448 Hicri senesinin ilk günü.',
    ),
    _day(
      date: DateTime(2026, 6, 25),
      name: 'Aşure Günü',
      hijri: '10 Muharrem 1448',
      desc: 'Muharrem ayının onuncu günü; paylaşma, şükür ve bereket günü.',
    ),
    _day(
      date: DateTime(2026, 8, 24),
      name: 'Mevlid Kandili',
      hijri: '11 Rebiülevvel 1448',
      desc: 'Âlemlere rahmet Hz. Muhammed’in (s.a.v.) dünyayı teşrif gecesi.',
    ),
    _day(
      date: DateTime(2026, 12, 10),
      name: 'Üç Ayların Başlangıcı ve Regaib Kandili',
      hijri: '1 Recep 1448',
      desc: 'Mübarek üç ayların başlangıcı ve Recep ayının ilk Cuma gecesi olan Regaib Kandili.',
    ),

    // ================= 2027 (1448 - 1449 Hicri) =================
    _day(
      date: DateTime(2027, 1, 4),
      name: 'Miraç Kandili',
      hijri: '26 Recep 1448',
      desc: 'Peygamber Efendimizin (s.a.v.) ilahi huzura yükseliş gecesi.',
    ),
    _day(
      date: DateTime(2027, 1, 22),
      name: 'Berat Kandili',
      hijri: '14 Şaban 1448',
      desc: 'Günahlardan arınma, af ve mağfiret gecesi.',
    ),
    _day(
      date: DateTime(2027, 2, 8),
      name: 'Ramazan-ı Şerif Başlangıcı',
      hijri: '1 Ramazan 1448',
      desc: 'On bir ayın sultanı mübarek Ramazan oruç ayının ilk günü.',
    ),
    _day(
      date: DateTime(2027, 3, 5),
      name: 'Kadir Gecesi',
      hijri: '26 Ramazan 1448',
      desc: 'Kur’an-ı Kerim’in indirildiği bin aydan daha hayırlı mübarek gece.',
    ),
    _day(
      date: DateTime(2027, 3, 8),
      name: 'Ramazan Bayramı Arifesi',
      hijri: '29 Ramazan 1448',
      desc: 'Ramazan Bayramı arife günü.',
    ),
    _day(
      date: DateTime(2027, 3, 9),
      name: 'Ramazan Bayramı (1. Gün)',
      hijri: '1 Şevval 1448',
      desc: 'Ramazan Bayramının birinci günü.',
    ),
    _day(
      date: DateTime(2027, 3, 10),
      name: 'Ramazan Bayramı (2. Gün)',
      hijri: '2 Şevval 1448',
      desc: 'Ramazan Bayramının ikinci günü.',
    ),
    _day(
      date: DateTime(2027, 3, 11),
      name: 'Ramazan Bayramı (3. Gün)',
      hijri: '3 Şevval 1448',
      desc: 'Ramazan Bayramının üçüncü günü.',
    ),
    _day(
      date: DateTime(2027, 5, 15),
      name: 'Kurban Bayramı Arifesi',
      hijri: '9 Zilhicce 1448',
      desc: 'Arafat günü ve Kurban Bayramı arifesi.',
    ),
    _day(
      date: DateTime(2027, 5, 16),
      name: 'Kurban Bayramı (1. Gün)',
      hijri: '10 Zilhicce 1448',
      desc: 'Kurban Bayramının birinci günü.',
    ),
    _day(
      date: DateTime(2027, 5, 17),
      name: 'Kurban Bayramı (2. Gün)',
      hijri: '11 Zilhicce 1448',
      desc: 'Kurban Bayramının ikinci günü.',
    ),
    _day(
      date: DateTime(2027, 5, 18),
      name: 'Kurban Bayramı (3. Gün)',
      hijri: '12 Zilhicce 1448',
      desc: 'Kurban Bayramının üçüncü günü.',
    ),
    _day(
      date: DateTime(2027, 5, 19),
      name: 'Kurban Bayramı (4. Gün)',
      hijri: '13 Zilhicce 1448',
      desc: 'Kurban Bayramının dördüncü günü.',
    ),
    _day(
      date: DateTime(2027, 6, 6),
      name: 'Hicri Yılbaşı (1449)',
      hijri: '1 Muharrem 1449',
      desc: 'Yeni Hicri senenin (1449) birinci günü.',
    ),
    _day(
      date: DateTime(2027, 6, 15),
      name: 'Aşure Günü',
      hijri: '10 Muharrem 1449',
      desc: 'Muharrem ayının 10. Aşure günü.',
    ),
    _day(
      date: DateTime(2027, 8, 13),
      name: 'Mevlid Kandili',
      hijri: '11 Rebiülevvel 1449',
      desc: 'Peygamber Efendimizin (s.a.v.) dünyayı teşrif gecesi.',
    ),
    _day(
      date: DateTime(2027, 11, 29),
      name: 'Üç Ayların Başlangıcı',
      hijri: '1 Recep 1449',
      desc: 'Recep, Şaban ve Ramazan aylarını kapsayan mübarek üç ayların başlangıcı.',
    ),
    _day(
      date: DateTime(2027, 12, 2),
      name: 'Regaib Kandili',
      hijri: '4 Recep 1449',
      desc: 'Üç ayların ilk kandil gecesi; rahmet ve mağfiret gecesi.',
    ),
    _day(
      date: DateTime(2027, 12, 24),
      name: 'Miraç Kandili',
      hijri: '26 Recep 1449',
      desc: 'Peygamber Efendimizin (s.a.v.) ilahi huzura yükseliş gecesi.',
    ),

    // ================= 2028 (1449 - 1450 Hicri) =================
    _day(
      date: DateTime(2028, 1, 11),
      name: 'Berat Kandili',
      hijri: '14 Şaban 1449',
      desc: 'Günahlardan arınma ve mağfiret gecesi.',
    ),
    _day(
      date: DateTime(2028, 1, 28),
      name: 'Ramazan-ı Şerif Başlangıcı',
      hijri: '1 Ramazan 1449',
      desc: 'Mübarek Ramazan oruç ayının ilk günü.',
    ),
    _day(
      date: DateTime(2028, 2, 22),
      name: 'Kadir Gecesi',
      hijri: '26 Ramazan 1449',
      desc: 'Bin aydan daha hayırlı mübarek Kadir Gecesi.',
    ),
    _day(
      date: DateTime(2028, 2, 25),
      name: 'Ramazan Bayramı Arifesi',
      hijri: '29 Ramazan 1449',
      desc: 'Ramazan Bayramı arife günü.',
    ),
    _day(
      date: DateTime(2028, 2, 26),
      name: 'Ramazan Bayramı (1. Gün)',
      hijri: '1 Şevval 1449',
      desc: 'Ramazan Bayramının birinci günü.',
    ),
    _day(
      date: DateTime(2028, 2, 27),
      name: 'Ramazan Bayramı (2. Gün)',
      hijri: '2 Şevval 1449',
      desc: 'Ramazan Bayramının ikinci günü.',
    ),
    _day(
      date: DateTime(2028, 2, 28),
      name: 'Ramazan Bayramı (3. Gün)',
      hijri: '3 Şevval 1449',
      desc: 'Ramazan Bayramının üçüncü günü.',
    ),
    _day(
      date: DateTime(2028, 5, 4),
      name: 'Kurban Bayramı Arifesi',
      hijri: '9 Zilhicce 1449',
      desc: 'Arafat günü ve Kurban Bayramı arifesi.',
    ),
    _day(
      date: DateTime(2028, 5, 5),
      name: 'Kurban Bayramı (1. Gün)',
      hijri: '10 Zilhicce 1449',
      desc: 'Kurban Bayramının birinci günü.',
    ),
    _day(
      date: DateTime(2028, 5, 6),
      name: 'Kurban Bayramı (2. Gün)',
      hijri: '11 Zilhicce 1449',
      desc: 'Kurban Bayramının ikinci günü.',
    ),
    _day(
      date: DateTime(2028, 5, 7),
      name: 'Kurban Bayramı (3. Gün)',
      hijri: '12 Zilhicce 1449',
      desc: 'Kurban Bayramının üçüncü günü.',
    ),
    _day(
      date: DateTime(2028, 5, 8),
      name: 'Kurban Bayramı (4. Gün)',
      hijri: '13 Zilhicce 1449',
      desc: 'Kurban Bayramının dördüncü günü.',
    ),
    _day(
      date: DateTime(2028, 5, 25),
      name: 'Hicri Yılbaşı (1450)',
      hijri: '1 Muharrem 1450',
      desc: 'Yeni Hicri senenin (1450) birinci günü.',
    ),
    _day(
      date: DateTime(2028, 6, 3),
      name: 'Aşure Günü',
      hijri: '10 Muharrem 1450',
      desc: 'Muharrem ayının 10. Aşure günü.',
    ),
    _day(
      date: DateTime(2028, 8, 2),
      name: 'Mevlid Kandili',
      hijri: '11 Rebiülevvel 1450',
      desc: 'Peygamber Efendimizin (s.a.v.) dünyayı teşrif gecesi.',
    ),
    _day(
      date: DateTime(2028, 11, 18),
      name: 'Üç Ayların Başlangıcı',
      hijri: '1 Recep 1450',
      desc: 'Mübarek üç ayların başlangıcı.',
    ),
    _day(
      date: DateTime(2028, 11, 23),
      name: 'Regaib Kandili',
      hijri: '6 Recep 1450',
      desc: 'Recep ayının ilk Cuma gecesi olan Regaib Kandili.',
    ),
    _day(
      date: DateTime(2028, 12, 13),
      name: 'Miraç Kandili',
      hijri: '26 Recep 1450',
      desc: 'Peygamber Efendimizin (s.a.v.) ilahi huzura yükseliş gecesi.',
    ),
    _day(
      date: DateTime(2028, 12, 30),
      name: 'Berat Kandili',
      hijri: '14 Şaban 1450',
      desc: 'Günahlardan arınma, af ve mağfiret gecesi.',
    ),

    // ================= 2029 (1450 - 1451 Hicri) =================
    _day(
      date: DateTime(2029, 1, 16),
      name: 'Ramazan-ı Şerif Başlangıcı',
      hijri: '1 Ramazan 1450',
      desc: 'Mübarek Ramazan oruç ayının ilk günü.',
    ),
    _day(
      date: DateTime(2029, 2, 10),
      name: 'Kadir Gecesi',
      hijri: '26 Ramazan 1450',
      desc: 'Bin aydan daha hayırlı mübarek Kadir Gecesi.',
    ),
    _day(
      date: DateTime(2029, 2, 13),
      name: 'Ramazan Bayramı Arifesi',
      hijri: '29 Ramazan 1450',
      desc: 'Ramazan Bayramı arife günü.',
    ),
    _day(
      date: DateTime(2029, 2, 14),
      name: 'Ramazan Bayramı (1. Gün)',
      hijri: '1 Şevval 1450',
      desc: 'Ramazan Bayramının birinci günü.',
    ),
    _day(
      date: DateTime(2029, 2, 15),
      name: 'Ramazan Bayramı (2. Gün)',
      hijri: '2 Şevval 1450',
      desc: 'Ramazan Bayramının ikinci günü.',
    ),
    _day(
      date: DateTime(2029, 2, 16),
      name: 'Ramazan Bayramı (3. Gün)',
      hijri: '3 Şevval 1450',
      desc: 'Ramazan Bayramının üçüncü günü.',
    ),
    _day(
      date: DateTime(2029, 4, 23),
      name: 'Kurban Bayramı Arifesi',
      hijri: '9 Zilhicce 1450',
      desc: 'Arafat günü ve Kurban Bayramı arifesi.',
    ),
    _day(
      date: DateTime(2029, 4, 24),
      name: 'Kurban Bayramı (1. Gün)',
      hijri: '10 Zilhicce 1450',
      desc: 'Kurban Bayramının birinci günü.',
    ),
    _day(
      date: DateTime(2029, 4, 25),
      name: 'Kurban Bayramı (2. Gün)',
      hijri: '11 Zilhicce 1450',
      desc: 'Kurban Bayramının ikinci günü.',
    ),
    _day(
      date: DateTime(2029, 4, 26),
      name: 'Kurban Bayramı (3. Gün)',
      hijri: '12 Zilhicce 1450',
      desc: 'Kurban Bayramının üçüncü günü.',
    ),
    _day(
      date: DateTime(2029, 4, 27),
      name: 'Kurban Bayramı (4. Gün)',
      hijri: '13 Zilhicce 1450',
      desc: 'Kurban Bayramının dördüncü günü.',
    ),
    _day(
      date: DateTime(2029, 5, 14),
      name: 'Hicri Yılbaşı (1451)',
      hijri: '1 Muharrem 1451',
      desc: 'Yeni Hicri senenin (1451) birinci günü.',
    ),
    _day(
      date: DateTime(2029, 5, 23),
      name: 'Aşure Günü',
      hijri: '10 Muharrem 1451',
      desc: 'Muharrem ayının 10. Aşure günü.',
    ),
    _day(
      date: DateTime(2029, 7, 23),
      name: 'Mevlid Kandili',
      hijri: '11 Rebiülevvel 1451',
      desc: 'Peygamber Efendimizin (s.a.v.) dünyayı teşrif gecesi.',
    ),
    _day(
      date: DateTime(2029, 11, 7),
      name: 'Üç Ayların Başlangıcı',
      hijri: '1 Recep 1451',
      desc: 'Mübarek üç ayların başlangıcı.',
    ),
    _day(
      date: DateTime(2029, 11, 8),
      name: 'Regaib Kandili',
      hijri: '2 Recep 1451',
      desc: 'Recep ayının ilk Cuma gecesi olan Regaib Kandili.',
    ),
    _day(
      date: DateTime(2029, 12, 2),
      name: 'Miraç Kandili',
      hijri: '26 Recep 1451',
      desc: 'Peygamber Efendimizin (s.a.v.) ilahi huzura yükseliş gecesi.',
    ),
    _day(
      date: DateTime(2029, 12, 20),
      name: 'Berat Kandili',
      hijri: '14 Şaban 1451',
      desc: 'Günahlardan arınma ve mağfiret gecesi.',
    ),

    // ================= 2030 (1451 - 1452 Hicri) =================
    _day(
      date: DateTime(2030, 1, 5),
      name: 'Ramazan-ı Şerif Başlangıcı',
      hijri: '1 Ramazan 1451',
      desc: 'Mübarek Ramazan oruç ayının ilk günü.',
    ),
    _day(
      date: DateTime(2030, 1, 30),
      name: 'Kadir Gecesi',
      hijri: '26 Ramazan 1451',
      desc: 'Bin aydan daha hayırlı mübarek Kadir Gecesi.',
    ),
    _day(
      date: DateTime(2030, 2, 3),
      name: 'Ramazan Bayramı Arifesi',
      hijri: '30 Ramazan 1451',
      desc: 'Ramazan Bayramı arife günü.',
    ),
    _day(
      date: DateTime(2030, 2, 4),
      name: 'Ramazan Bayramı (1. Gün)',
      hijri: '1 Şevval 1451',
      desc: 'Ramazan Bayramının birinci günü.',
    ),
    _day(
      date: DateTime(2030, 2, 5),
      name: 'Ramazan Bayramı (2. Gün)',
      hijri: '2 Şevval 1451',
      desc: 'Ramazan Bayramının ikinci günü.',
    ),
    _day(
      date: DateTime(2030, 2, 6),
      name: 'Ramazan Bayramı (3. Gün)',
      hijri: '3 Şevval 1451',
      desc: 'Ramazan Bayramının üçüncü günü.',
    ),
    _day(
      date: DateTime(2030, 4, 12),
      name: 'Kurban Bayramı Arifesi',
      hijri: '9 Zilhicce 1451',
      desc: 'Arafat günü ve Kurban Bayramı arifesi.',
    ),
    _day(
      date: DateTime(2030, 4, 13),
      name: 'Kurban Bayramı (1. Gün)',
      hijri: '10 Zilhicce 1451',
      desc: 'Kurban Bayramının birinci günü.',
    ),
    _day(
      date: DateTime(2030, 4, 14),
      name: 'Kurban Bayramı (2. Gün)',
      hijri: '11 Zilhicce 1451',
      desc: 'Kurban Bayramının ikinci günü.',
    ),
    _day(
      date: DateTime(2030, 4, 15),
      name: 'Kurban Bayramı (3. Gün)',
      hijri: '12 Zilhicce 1451',
      desc: 'Kurban Bayramının üçüncü günü.',
    ),
    _day(
      date: DateTime(2030, 4, 16),
      name: 'Kurban Bayramı (4. Gün)',
      hijri: '13 Zilhicce 1451',
      desc: 'Kurban Bayramının dördüncü günü.',
    ),
    _day(
      date: DateTime(2030, 5, 3),
      name: 'Hicri Yılbaşı (1452)',
      hijri: '1 Muharrem 1452',
      desc: 'Yeni Hicri senenin (1452) birinci günü.',
    ),
    _day(
      date: DateTime(2030, 5, 12),
      name: 'Aşure Günü',
      hijri: '10 Muharrem 1452',
      desc: 'Muharrem ayının 10. Aşure günü.',
    ),
    _day(
      date: DateTime(2030, 7, 12),
      name: 'Mevlid Kandili',
      hijri: '11 Rebiülevvel 1452',
      desc: 'Peygamber Efendimizin (s.a.v.) dünyayı teşrif gecesi.',
    ),
    _day(
      date: DateTime(2030, 10, 28),
      name: 'Üç Ayların Başlangıcı',
      hijri: '1 Recep 1452',
      desc: 'Mübarek üç ayların başlangıcı.',
    ),
    _day(
      date: DateTime(2030, 10, 31),
      name: 'Regaib Kandili',
      hijri: '4 Recep 1452',
      desc: 'Recep ayının ilk Cuma gecesi olan Regaib Kandili.',
    ),
    _day(
      date: DateTime(2030, 11, 22),
      name: 'Miraç Kandili',
      hijri: '26 Recep 1452',
      desc: 'Peygamber Efendimizin (s.a.v.) ilahi huzura yükseliş gecesi.',
    ),
    _day(
      date: DateTime(2030, 12, 9),
      name: 'Berat Kandili',
      hijri: '14 Şaban 1452',
      desc: 'Günahlardan arınma ve mağfiret gecesi.',
    ),
    _day(
      date: DateTime(2030, 12, 26),
      name: 'Ramazan-ı Şerif Başlangıcı',
      hijri: '1 Ramazan 1452',
      desc: '1452 Hicri yılı Ramazan oruç ayının ilk günü.',
    ),
  ];

  /// 2031 ve sonrası yıllar için Hicri takvimden otomatik dini günler üretir
  /// ve Diyanet'in canlı 30 günlük Hicri takvim akışıyla doğrular.
  static List<Map<String, dynamic>> _buildAllReligiousDays(
    DateTime today,
    PrayerTimesModel? livePrayerTimes,
  ) {
    final List<Map<String, dynamic>> result = List<Map<String, dynamic>>.from(_diyanetResmiDiniGunler);

    // 2030 sonrası bir yıldaysak (veya 2030 sonuna yaklaşıldıysa) gelecek yılı da dinamik üret
    final maxTargetYear = today.year + 1;
    for (int year = 2031; year <= maxTargetYear; year++) {
      result.addAll(_generateForYearByHijri(year));
    }

    // Diyanet'in canlı 30 günlük namaz vakitleri listesindeki HicriTarihUzun verisiyle
    // yaklaşan dini günlerin tarihlerini birebir senkronize et
    if (livePrayerTimes != null && livePrayerTimes.dailyList.isNotEmpty) {
      for (final dayItem in livePrayerTimes.dailyList) {
        final hijriLong = (dayItem.hicriTarihUzun ?? '').trim();
        final gregShort = (dayItem.miladiTarihKisa ?? '').trim();
        if (hijriLong.isEmpty || gregShort.isEmpty) continue;

        final parts = gregShort.split('.');
        if (parts.length != 3) continue;
        final d = int.tryParse(parts[0]);
        final m = int.tryParse(parts[1]);
        final y = int.tryParse(parts[2]);
        if (d == null || m == null || y == null) continue;
        final liveDate = DateTime(y, m, d);

        for (int i = 0; i < result.length; i++) {
          if (result[i]['hijri'].toString().toLowerCase() == hijriLong.toLowerCase()) {
            result[i] = {
              ...result[i],
              'year': liveDate.year,
              'gregorian': _formatGregorian(liveDate),
              'dateObj': liveDate,
            };
          }
        }
      }
    }

    return result;
  }

  static List<Map<String, dynamic>> _generateForYearByHijri(int year) {
    final List<Map<String, dynamic>> generated = [];
    final start = DateTime(year, 1, 1);
    final end = DateTime(year, 12, 31);
    bool regaibAddedForRecep = false;

    for (DateTime d = start; !d.isAfter(end); d = d.add(const Duration(days: 1))) {
      final hStr = getHijriDateString(d); // örn: "1 Recep 1453"
      final tokens = hStr.split(' ');
      if (tokens.length < 3) continue;
      final hDay = int.tryParse(tokens[0]) ?? 0;
      final hMonth = tokens[1];
      final hYear = tokens[2];

      if (hMonth != 'Recep') {
        regaibAddedForRecep = false;
      }

      if (hMonth == 'Recep' && hDay == 1) {
        generated.add(_day(
          date: d,
          name: 'Üç Ayların Başlangıcı',
          hijri: hStr,
          desc: 'Recep, Şaban ve Ramazan aylarını kapsayan mübarek üç ayların başlangıcı.',
        ));
      }
      if (hMonth == 'Recep' && !regaibAddedForRecep && d.weekday == DateTime.thursday && hDay <= 7) {
        regaibAddedForRecep = true;
        generated.add(_day(
          date: d,
          name: 'Regaib Kandili',
          hijri: hStr,
          desc: 'Recep ayının ilk Cuma gecesi olan Regaib Kandili.',
        ));
      }
      if (hMonth == 'Recep' && hDay == 26) {
        generated.add(_day(
          date: d,
          name: 'Miraç Kandili',
          hijri: hStr,
          desc: 'Peygamber Efendimizin (s.a.v.) ilahi huzura yükseliş gecesi.',
        ));
      }
      if (hMonth == 'Şaban' && hDay == 14) {
        generated.add(_day(
          date: d,
          name: 'Berat Kandili',
          hijri: hStr,
          desc: 'Günahlardan arınma ve mağfiret gecesi.',
        ));
      }
      if (hMonth == 'Ramazan' && hDay == 1) {
        generated.add(_day(
          date: d,
          name: 'Ramazan-ı Şerif Başlangıcı',
          hijri: hStr,
          desc: 'Mübarek Ramazan oruç ayının ilk günü.',
        ));
      }
      if (hMonth == 'Ramazan' && hDay == 26) {
        generated.add(_day(
          date: d,
          name: 'Kadir Gecesi',
          hijri: hStr,
          desc: 'Bin aydan daha hayırlı mübarek Kadir Gecesi.',
        ));
      }
      if (hMonth == 'Şevval' && hDay == 1) {
        final arife = d.subtract(const Duration(days: 1));
        if (arife.year == year) {
          generated.add(_day(
            date: arife,
            name: 'Ramazan Bayramı Arifesi',
            hijri: getHijriDateString(arife),
            desc: 'Ramazan Bayramı arife günü.',
          ));
        }
        generated.add(_day(
          date: d,
          name: 'Ramazan Bayramı (1. Gün)',
          hijri: hStr,
          desc: 'Ramazan Bayramının birinci günü.',
        ));
      }
      if (hMonth == 'Şevval' && hDay == 2) {
        generated.add(_day(
          date: d,
          name: 'Ramazan Bayramı (2. Gün)',
          hijri: hStr,
          desc: 'Ramazan Bayramının ikinci günü.',
        ));
      }
      if (hMonth == 'Şevval' && hDay == 3) {
        generated.add(_day(
          date: d,
          name: 'Ramazan Bayramı (3. Gün)',
          hijri: hStr,
          desc: 'Ramazan Bayramının üçüncü günü.',
        ));
      }
      if (hMonth == 'Zilhicce' && hDay == 9) {
        generated.add(_day(
          date: d,
          name: 'Kurban Bayramı Arifesi',
          hijri: hStr,
          desc: 'Arafat günü ve Kurban Bayramı arifesi.',
        ));
      }
      if (hMonth == 'Zilhicce' && hDay >= 10 && hDay <= 13) {
        final gunNo = hDay - 9;
        generated.add(_day(
          date: d,
          name: 'Kurban Bayramı ($gunNo. Gün)',
          hijri: hStr,
          desc: 'Kurban Bayramının $gunNo. günü.',
        ));
      }
      if (hMonth == 'Muharrem' && hDay == 1) {
        generated.add(_day(
          date: d,
          name: 'Hicri Yılbaşı ($hYear)',
          hijri: hStr,
          desc: 'Yeni Hicri senenin ($hYear) birinci günü.',
        ));
      }
      if (hMonth == 'Muharrem' && hDay == 10) {
        generated.add(_day(
          date: d,
          name: 'Aşure Günü',
          hijri: hStr,
          desc: 'Muharrem ayının 10. Aşure günü.',
        ));
      }
      if (hMonth == 'Rebiülevvel' && hDay == 11) {
        generated.add(_day(
          date: d,
          name: 'Mevlid Kandili',
          hijri: hStr,
          desc: 'Peygamber Efendimizin (s.a.v.) dünyayı teşrif gecesi.',
        ));
      }
    }
    return generated;
  }

  @override
  Widget build(BuildContext context) {
    final activeTheme = ref.watch(themeProvider);
    final prayerTimesAsync = ref.watch(prayerTimesProvider);
    final livePrayerTimes = prayerTimesAsync.asData?.value;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tumDiniGunler = _buildAllReligiousDays(today, livePrayerTimes);

    // Gelecek ve Geçmiş günleri ayırıp 30 gün kalanları en başa al
    final upcomingList = <Map<String, dynamic>>[];
    final pastList = <Map<String, dynamic>>[];

    for (var item in tumDiniGunler) {
      final DateTime dateObj = item['dateObj'];
      final diffDays = dateObj.difference(today).inDays;
      if (diffDays >= 0) {
        upcomingList.add(item);
      } else {
        pastList.add(item);
      }
    }

    // Gelecek günleri tarihe göre küçükten büyüğe sırala (En yakın gün/30 gün kalanlar EN BAŞTA)
    upcomingList.sort((a, b) => (a['dateObj'] as DateTime).compareTo(b['dateObj'] as DateTime));
    // Geçmiş günleri en son tarihten en eski tarihe doğru sırala
    pastList.sort((a, b) => (b['dateObj'] as DateTime).compareTo(a['dateObj'] as DateTime));

    return Container(
      color: activeTheme.backgroundColor,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            'Dini Günler ve Geceler',
            style: TextStyle(color: activeTheme.textColor, fontWeight: FontWeight.bold, fontSize: 18),
          ),
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(color: activeTheme.textColor),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          physics: const BouncingScrollPhysics(),
          children: [
            // 1. GELECEK VE 30 GÜN KALAN DİNİ GÜNLER (EN BAŞTA)
            _buildSectionHeader(
              context: context,
              activeTheme: activeTheme,
              title: '⭐ YAKLAŞAN DİNİ GÜN & GECELER (DİYANET)',
              icon: Icons.stars_rounded,
            ),
            const SizedBox(height: 12),

            if (upcomingList.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text('Yaklaşan dini gün kalmadı.', style: TextStyle(color: activeTheme.subtitleColor)),
              )
            else
              ...upcomingList.map((item) => _buildItemCard(context, activeTheme, item, today)),

            const SizedBox(height: 20),

            // 2. GEÇMİŞ DİNİ GÜNLER (DİLEYEN GÖREBİLSİN KONTROLÜ)
            if (pastList.isNotEmpty) ...[
              InkWell(
                onTap: () => setState(() => _showPastEvents = !_showPastEvents),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: activeTheme.cardBackground,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: activeTheme.cardBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _showPastEvents ? Icons.history_toggle_off_rounded : Icons.history_rounded,
                            color: activeTheme.subtitleColor,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '⏮️ GEÇMİŞ DİNİ GÜNLER (${pastList.length})',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                              color: activeTheme.subtitleColor,
                            ),
                          ),
                        ],
                      ),
                      Icon(
                        _showPastEvents ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                        color: activeTheme.subtitleColor,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              if (_showPastEvents)
                ...pastList.map((item) => _buildItemCard(context, activeTheme, item, today, isPast: true)),
            ],
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required BuildContext context,
    required dynamic activeTheme,
    required String title,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: activeTheme.primaryAccent.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: activeTheme.primaryAccent.withValues(alpha: 0.4),
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: activeTheme.primaryAccent, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: activeTheme.primaryAccent,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemCard(
    BuildContext context,
    dynamic activeTheme,
    Map<String, dynamic> item,
    DateTime today, {
    bool isPast = false,
  }) {
    final DateTime dateObj = item['dateObj'];
    final diffDays = dateObj.difference(today).inDays;

    final isToday = diffDays == 0;
    final isWithin30Days = diffDays > 0 && diffDays <= 30;

    String countdownText = '';
    Color badgeColor = activeTheme.primaryAccent;
    Color cardBg = activeTheme.cardBackground;
    Color borderColor = activeTheme.cardBorder;
    Color titleColor = activeTheme.primaryAccent;

    if (isToday) {
      countdownText = '🌟 BUGÜN MÜBAREK GECE/GÜN';
      badgeColor = const Color(0xFFFFD700);
      cardBg = activeTheme.primaryAccent.withValues(alpha: 0.22);
      borderColor = const Color(0xFFFFD700);
      titleColor = activeTheme.textColor;
    } else if (isWithin30Days) {
      countdownText = '🟢 $diffDays GÜN KALDI';
      badgeColor = const Color(0xFF10B981);
      cardBg = activeTheme.primaryAccent.withValues(alpha: 0.12);
      borderColor = activeTheme.primaryAccent;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isPast ? activeTheme.backgroundColor.withValues(alpha: 0.5) : cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isToday ? borderColor : (isWithin30Days ? borderColor : activeTheme.cardBorder),
          width: isToday ? 2.5 : (isWithin30Days ? 1.8 : 1.0),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isToday
                  ? const Color(0xFFFFD700)
                  : (isWithin30Days
                      ? activeTheme.primaryAccent
                      : activeTheme.primaryAccent.withValues(alpha: 0.15)),
              shape: BoxShape.circle,
            ),
            child: Icon(
              item['name'].toString().contains('Kandil')
                  ? Icons.auto_awesome_rounded
                  : item['name'].toString().contains('Bayram')
                      ? Icons.celebration_rounded
                      : Icons.event_available_rounded,
              color: isToday
                  ? Colors.black87
                  : (isWithin30Days ? activeTheme.onPrimary : activeTheme.primaryAccent),
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item['name']!,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isToday ? activeTheme.textColor : titleColor,
                        ),
                      ),
                    ),
                    if (countdownText.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: badgeColor.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: badgeColor),
                        ),
                        child: Text(
                          countdownText,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: isToday ? activeTheme.textColor : badgeColor,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${item['gregorian']}  •  ${item['hijri']}',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: activeTheme.textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item['desc']!,
                  style: TextStyle(fontSize: 11.5, color: activeTheme.subtitleColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
