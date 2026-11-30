import 'dart:convert';
import 'dart:io';
import 'package:dio/io.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../daily_content/daily_content_model.dart';
import '../daily_content/daily_content_repository.dart';
import 'prayer_times_model.dart';

class DiyanetServisi {
  final SharedPreferences _prefs;
  final Dio _dio = Dio();
  final String anaAdres = 'https://ezanvakti.emushaf.net';

  DiyanetServisi(this._prefs) {
    _dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        client.badCertificateCallback = (X509Certificate cert, String host, int port) => true;
        return client;
      },
    );
  }

  // --- 1. AŞAMA: Giriş Yap (Proxy API'de gerek yoktur) ---
  Future<void> girisYap() async {
    debugPrint("--> Proxy API kullanıldığı için giriş yapma atlandı.");
  }

  // --- 2. AŞAMA: Namaz Vakitlerini Getir ---
  Future<PrayerTimesModel> vakitleriGetir(String sehirId) async {
    // 1. ÖNCE YEREL ÖNBELLEK KONTROLÜ (API Limitlerini ve IP Engelini Önlemek İçin Cache-First)
    final cachedListData = _prefs.getString('prayer_times_list_$sehirId');
    final cachedData = _prefs.getString('prayer_times_data_$sehirId');
    final cachedTime = _prefs.getString('prayer_times_time_$sehirId');

    if (cachedListData != null) {
      try {
        final decodedList = jsonDecode(cachedListData) as List;
        final simdi = DateTime.now();
        final gun = simdi.day.toString().padLeft(2, '0');
        final ay = simdi.month.toString().padLeft(2, '0');
        final yil = simdi.year.toString();
        final bugunStr = "$gun.$ay.$yil";

        int todayIndex = decodedList.indexWhere(
          (item) => item['MiladiTarihKisa'] == bugunStr || 
                    item['MiladiTarihKisaIso8601'] == bugunStr ||
                    item['gregorianDateShort'] == bugunStr || 
                    item['gregorianDateShortIso8601'] == bugunStr,
        );

        if (todayIndex != -1) {
          final allModels = decodedList.map<PrayerTimesModel>((e) => PrayerTimesModel.fromJson(Map<String, dynamic>.from(e))).toList();
          final fromTodayModels = allModels.sublist(todayIndex);

          final todayMap = Map<String, dynamic>.from(decodedList[todayIndex]);
          debugPrint("--> BAŞARILI: Bugüne ve çoklu günlere ait vakitler yerel önbellekten okundu (API İsteği Atılmadı).");
          return PrayerTimesModel.fromJson(todayMap, dailyList: fromTodayModels);
        }
      } catch (e) {
        debugPrint("!!! Önbellek okuma hatası: $e");
      }
    } else if (cachedData != null && cachedTime != null) {
      try {
        final savedDate = DateTime.parse(cachedTime);
        final simdi = DateTime.now();
        if (savedDate.year == simdi.year && savedDate.month == simdi.month && savedDate.day == simdi.day) {
          final decoded = jsonDecode(cachedData) as Map<String, dynamic>;
          debugPrint("--> BAŞARILI: Bugüne ait tekil vakit yerel önbellekten okundu.");
          return PrayerTimesModel.fromJson(decoded);
        }
      } catch (e) {
        debugPrint("!!! Tekil önbellek okuma hatası: $e");
      }
    }

    try {
      final url = '$anaAdres/vakitler/$sehirId';
      debugPrint("--> Vakitler sunucudan çekiliyor: $url...");
      
      final response = await _dio.get(
        url,
        options: Options(
          validateStatus: (status) => true,
        ),
      );

      debugPrint("--> VAKİT SUNUCUSU KODU: ${response.statusCode}");
      
      if (response.statusCode == 200 && response.data != null) {
        dynamic rawData = response.data;
        if (rawData is String) {
          rawData = jsonDecode(rawData);
        }

        List list = [];
        if (rawData is List) {
          list = rawData;
        } else if (rawData is Map<String, dynamic>) {
          if (rawData['Vakitler'] is List) {
            list = rawData['Vakitler'];
          } else if (rawData['data'] is List) {
            list = rawData['data'];
          } else if (rawData.containsKey('Imsak') || rawData.containsKey('fajr')) {
            // Tek bir vakit objesi dönmüşse
            await _prefs.setString('prayer_times_data_$sehirId', jsonEncode(rawData));
            await _prefs.setString('prayer_times_time_$sehirId', DateTime.now().toIso8601String());
            return PrayerTimesModel.fromJson(Map<String, dynamic>.from(rawData));
          }
        }

        if (list.isNotEmpty) {
          await _prefs.setString('prayer_times_list_$sehirId', jsonEncode(list));
          await _prefs.setString('prayer_times_time_$sehirId', DateTime.now().toIso8601String());

          final simdi = DateTime.now();
          final gun = simdi.day.toString().padLeft(2, '0');
          final ay = simdi.month.toString().padLeft(2, '0');
          final yil = simdi.year.toString();
          final bugunStr = "$gun.$ay.$yil"; // Örn: 02.09.2026

          int todayIndex = list.indexWhere(
            (item) => item['MiladiTarihKisa'] == bugunStr || 
                      item['MiladiTarihKisaIso8601'] == bugunStr ||
                      item['gregorianDateShort'] == bugunStr || 
                      item['gregorianDateShortIso8601'] == bugunStr,
          );

          if (todayIndex == -1) {
            debugPrint("--> UYARI: Bugüne ait vakit listede bulunamadı, ilk gün seçiliyor.");
            todayIndex = 0;
          }

          final allModels = list.map<PrayerTimesModel>((e) => PrayerTimesModel.fromJson(Map<String, dynamic>.from(e))).toList();
          final fromTodayModels = allModels.sublist(todayIndex);

          final targetItem = list[todayIndex];
          final Map<String, dynamic> itemMap = Map<String, dynamic>.from(targetItem);
          await _prefs.setString('prayer_times_data_$sehirId', jsonEncode(itemMap));

          return PrayerTimesModel.fromJson(itemMap, dailyList: fromTodayModels);
        }
      }
    } catch (e) {
      debugPrint("!!! HATA: Vakit getirme esnasında beklenmeyen hata: $e");
    }

    // Önbellek kontrolü (Sunucu hatası durumunda son kaydedilen veriyi kullan)
    debugPrint("--> İnternet veya sunucu hatası, yerel önbellek kontrol ediliyor...");
    if (cachedListData != null) {
      try {
        final decodedList = jsonDecode(cachedListData) as List;
        final simdi = DateTime.now();
        final gun = simdi.day.toString().padLeft(2, '0');
        final ay = simdi.month.toString().padLeft(2, '0');
        final yil = simdi.year.toString();
        final bugunStr = "$gun.$ay.$yil";

        int todayIndex = decodedList.indexWhere(
          (item) => item['MiladiTarihKisa'] == bugunStr || 
                    item['MiladiTarihKisaIso8601'] == bugunStr ||
                    item['gregorianDateShort'] == bugunStr || 
                    item['gregorianDateShortIso8601'] == bugunStr,
        );
        if (todayIndex == -1) todayIndex = 0;

        final allModels = decodedList.map<PrayerTimesModel>((e) => PrayerTimesModel.fromJson(Map<String, dynamic>.from(e))).toList();
        final fromTodayModels = allModels.sublist(todayIndex);
        final todayMap = Map<String, dynamic>.from(decodedList[todayIndex]);
        return PrayerTimesModel.fromJson(todayMap, dailyList: fromTodayModels);
      } catch (e) {
        debugPrint("!!! HATA: Önbellek liste çözümlenemedi: $e");
      }
    }

    if (cachedData != null) {
      try {
        final decoded = jsonDecode(cachedData) as Map<String, dynamic>;
        debugPrint("--> BAŞARILI: Ön bellekten tekil vakit yüklendi.");
        return PrayerTimesModel.fromJson(decoded);
      } catch (e) {
        debugPrint("!!! HATA: Önbellek çözümlenemedi: $e");
      }
    }

    throw Exception("Namaz vakitleri sunucudan veya önbellekten alınamadı.");
  }

  // --- 3. AŞAMA: Günlük İçerikleri (Ayet/Hadis/Dua) Getir ---
  Future<DailyContentModel?> gunlukIcerikGetir() async {
    return DailyContentRepository.getTodayContent();
  }

  // --- 4. AŞAMA: Ülke Listesini Getir ---
  Future<List<Map<String, dynamic>>> ulkeleriGetir() async {
    try {
      final url = '$anaAdres/ulkeler';
      debugPrint("--> Ülkeler çekiliyor: $url...");
      final response = await _dio.get(
        url,
        options: Options(
          validateStatus: (status) => true,
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        dynamic rawData = response.data;
        if (rawData is String) rawData = jsonDecode(rawData);

        List list = [];
        if (rawData is List) {
          list = rawData;
        } else if (rawData is Map<String, dynamic>) {
          if (rawData['Ulkeler'] is List) {
            list = rawData['Ulkeler'];
          } else if (rawData['data'] is List) {
            list = rawData['data'];
          }
        }

        return list.map<Map<String, dynamic>>((e) {
          return {
            'id': (e['UlkeID'] ?? e['id'] ?? '').toString(),
            'name': (e['UlkeAdi'] ?? e['name'] ?? '').toString(),
            'nameEn': (e['UlkeAdiEn'] ?? e['nameEn'] ?? '').toString(),
          };
        }).toList();
      }
    } catch (e) {
      debugPrint("!!! Ülkeleri getirirken hata: $e");
    }
    return [];
  }

  // --- 5. AŞAMA: Şehir Listesini Getir ---
  Future<List<Map<String, dynamic>>> sehirleriGetir(String ulkeId) async {
    try {
      final url = '$anaAdres/sehirler/$ulkeId';
      debugPrint("--> Şehirler çekiliyor: $url...");
      final response = await _dio.get(
        url,
        options: Options(
          validateStatus: (status) => true,
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        dynamic rawData = response.data;
        if (rawData is String) rawData = jsonDecode(rawData);

        List list = [];
        if (rawData is List) {
          list = rawData;
        } else if (rawData is Map<String, dynamic>) {
          if (rawData['Sehirler'] is List) {
            list = rawData['Sehirler'];
          } else if (rawData['data'] is List) {
            list = rawData['data'];
          }
        }

        return list.map<Map<String, dynamic>>((e) {
          return {
            'id': (e['SehirID'] ?? e['id'] ?? '').toString(),
            'name': (e['SehirAdi'] ?? e['name'] ?? '').toString(),
            'nameEn': (e['SehirAdiEn'] ?? e['nameEn'] ?? '').toString(),
          };
        }).toList();
      }
    } catch (e) {
      debugPrint("!!! Şehirleri getirirken hata: $e");
    }
    return [];
  }

  // --- 6. AŞAMA: İlçe Listesini Getir ---
  Future<List<Map<String, dynamic>>> ilceleriGetir(String sehirId) async {
    try {
      final url = '$anaAdres/ilceler/$sehirId';
      debugPrint("--> İlçeler çekiliyor: $url...");
      final response = await _dio.get(
        url,
        options: Options(
          validateStatus: (status) => true,
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        dynamic rawData = response.data;
        if (rawData is String) rawData = jsonDecode(rawData);

        List list = [];
        if (rawData is List) {
          list = rawData;
        } else if (rawData is Map<String, dynamic>) {
          if (rawData['Ilceler'] is List) {
            list = rawData['Ilceler'];
          } else if (rawData['data'] is List) {
            list = rawData['data'];
          }
        }

        return list.map<Map<String, dynamic>>((e) {
          return {
            'id': (e['IlceID'] ?? e['id'] ?? '').toString(),
            'name': (e['IlceAdi'] ?? e['name'] ?? '').toString(),
            'nameEn': (e['IlceAdiEn'] ?? e['nameEn'] ?? '').toString(),
          };
        }).toList();
      }
    } catch (e) {
      debugPrint("!!! İlçeleri getirirken hata: $e");
    }
    return [];
  }
}