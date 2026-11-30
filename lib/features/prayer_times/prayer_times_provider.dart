import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'prayer_times_service.dart';
import 'prayer_times_model.dart';
import '../daily_content/daily_content_model.dart';
import '../../core/utils/widget_helper.dart';

// 0. SharedPreferences Sağlayıcısı
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError("Bu provider 'main.dart' içinde override edilmelidir.");
});

// 1. Yeni Nesil Hafıza Kutusu (Editör hatalarını önlemek için Notifier kullanıyoruz)
class SeciliSehirId extends Notifier<String> {
  @override
  String build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getString('secili_sehir_id') ?? '9676'; // Diyanet'in Konya için kullandığı güncel ilçe ID'si
  }

  Future<void> idDegistir(String yeniId) async {
    state = yeniId;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString('secili_sehir_id', yeniId);
  }
}

// 1.1 Hafıza kutusunun istasyonu
final seciliSehirIdProvider = NotifierProvider<SeciliSehirId, String>(() {
  return SeciliSehirId();
});

class SeciliSehirAdi extends Notifier<String> {
  @override
  String build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getString('secili_sehir_adi') ?? 'Konya';
  }

  Future<void> nameDegistir(String yeniAdi) async {
    state = yeniAdi;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString('secili_sehir_adi', yeniAdi);
  }
}

final seciliSehirAdiProvider = NotifierProvider<SeciliSehirAdi, String>(() {
  return SeciliSehirAdi();
});

// 2. Diyanet Kuryemizi önbellek ile birlikte sisteme tanıtıyoruz
final diyanetServiceProvider = Provider<DiyanetServisi>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return DiyanetServisi(prefs);
});

// 3. Vakitleri çeken asıl istasyon
final prayerTimesProvider = FutureProvider<PrayerTimesModel>((ref) async {
  final servis = ref.watch(diyanetServiceProvider);
  final sehirId = ref.watch(seciliSehirIdProvider);
  final sehirAdi = ref.watch(seciliSehirAdiProvider);
  
  final vakitler = await servis.vakitleriGetir(sehirId);
  
  // Widget'ı güncelle
  WidgetHelper.updatePrayerWidget(cityName: sehirAdi, vakitler: vakitler);
  
  // Alarmları arka planda tekrar kur
  try {
    const MethodChannel('com.huzurvaktim.ezanvakitleri/ringtone').invokeMethod('scheduleAlarms');
  } catch (e) {
    debugPrint('Alarm güncelleme hatası (Diyanet): $e');
  }
  
  return vakitler;
});

// 4. Günlük içerikleri (Ayet, Hadis, Dua) çeken istasyon
final dailyContentProvider = FutureProvider<DailyContentModel?>((ref) async {
  final servis = ref.watch(diyanetServiceProvider);
  final icerik = await servis.gunlukIcerikGetir();
  if (icerik != null) {
    WidgetHelper.updateDailyContentWidget(icerik);
  }
  return icerik;
});