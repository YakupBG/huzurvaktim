import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/services/notification_service.dart';
import 'core/theme/theme_provider.dart';
import 'features/prayer_times/prayer_times_provider.dart';
import 'features/splash/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Önbellek servisini başlatıyoruz
  final sharedPrefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPrefs),
      ],
      child: const EzanVaktiUygulamasi(),
    ),
  );

  // Arka plan servislerini uygulama açıldıktan sonra tetikliyoruz (Mobil için)
  NotificationService().init();
  if (!kIsWeb) {
    try {
      await HomeWidget.initiallyLaunchedFromHomeWidget();
    } catch (e) {
      debugPrint("HomeWidget başlatma atlandı: $e");
    }
  }
}

class EzanVaktiUygulamasi extends ConsumerWidget {
  const EzanVaktiUygulamasi({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeTheme = ref.watch(themeProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Huzur Vaktim Ezan Vakitleri',
      theme: ThemeData(
        useMaterial3: true,
        brightness: activeTheme.isLight ? Brightness.light : Brightness.dark,
        scaffoldBackgroundColor: activeTheme.backgroundColor,
        canvasColor: activeTheme.backgroundColor,
        cardColor: activeTheme.cardBackground,
        primaryColor: activeTheme.primaryAccent,
        colorScheme: ColorScheme(
          brightness: activeTheme.isLight ? Brightness.light : Brightness.dark,
          primary: activeTheme.primaryAccent,
          onPrimary: activeTheme.onPrimary,
          secondary: activeTheme.primaryAccent,
          onSecondary: activeTheme.onPrimary,
          error: Colors.redAccent,
          onError: Colors.white,
          surface: activeTheme.cardBackground,
          onSurface: activeTheme.textColor,
        ),
      ),
      home: const HuzurVaktimSplashScreen(),
    );
  }
}
