# Custom Rules & Guidelines

## Platform & Code Generation Rules
- **Sadece Mobil Kuralı**: Yalnızca mobil platformlar (`android` ve `ios`) için kod üret. Web ve masaüstü (`web`, `windows`, `linux`, `macos`) platformları için klasör, dosya veya platform kodu (`kIsWeb` vb.) üretme.

## Verification & Execution Rules
- **Release APK Kuralı**: Kesinlikle `debug.apk` çıkarma. APK üretimi veya paketleme gerektiğinde doğrudan `flutter build apk --release` komutu ile Release APK çıkar.
- **Emülatör Çalıştırma**: Her kod değişikliği veya işlem tamamlandıktan sonra Android emülatörünü (`flutter run --release` veya Release APK yükleme/başlatma komutu ile) çalıştırarak yapılan değişiklikleri test et.
