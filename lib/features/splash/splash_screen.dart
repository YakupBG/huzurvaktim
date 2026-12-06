import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/theme_provider.dart';
import '../onboarding/tanitim_ekrani.dart';
import '../prayer_times/prayer_times_provider.dart';
import '../prayer_times/presentation/screens/ana_ekran.dart';

class HuzurVaktimSplashScreen extends ConsumerStatefulWidget {
  const HuzurVaktimSplashScreen({super.key});

  @override
  ConsumerState<HuzurVaktimSplashScreen> createState() => _HuzurVaktimSplashScreenState();
}

class _HuzurVaktimSplashScreenState extends ConsumerState<HuzurVaktimSplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _scaleAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutBack),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeIn),
    );

    _animController.forward();

    // 2.5 saniye sonra ilk açılışsa TanitimEkrani'na, değilse doğrudan AnaEkran'a geçiş yap
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) {
        final prefs = ref.read(sharedPreferencesProvider);
        final tanitimTamamlandi = prefs.getBool(TanitimEkrani.prefKey) ?? false;
        final hedefEkran = tanitimTamamlandi ? const AnaEkran() : const TanitimEkrani();

        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 600),
            pageBuilder: (context, animation, secondaryAnimation) => hedefEkran,
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeTheme = ref.watch(themeProvider);

    return Scaffold(
      backgroundColor: activeTheme.backgroundColor,
      body: Container(
        color: activeTheme.backgroundColor,
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(flex: 2),

                  // Huzur Vaktim Logosu
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: activeTheme.primaryAccent, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: activeTheme.primaryAccent.withValues(alpha: 0.25),
                          blurRadius: 24,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Image.asset(
                        'assets/images/app_icon.png',
                        width: 110,
                        height: 110,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          width: 110,
                          height: 110,
                          color: activeTheme.cardBackground,
                          child: Icon(
                            Icons.mosque_rounded,
                            size: 56,
                            color: activeTheme.primaryAccent,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Uygulama Başlığı
                  Text(
                    'Huzur Vaktim',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: activeTheme.primaryAccent,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Alt Başlık
                  Text(
                    'Ezan Vakitleri',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: activeTheme.textColor,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Slogan Rozeti
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                    decoration: BoxDecoration(
                      color: activeTheme.primaryAccent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: activeTheme.primaryAccent.withValues(alpha: 0.5),
                        width: 1.2,
                      ),
                    ),
                    child: Text(
                      '🕌 Vaktinde İbadet, Kalpte Huzur',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: activeTheme.primaryAccent,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),

                  const Spacer(flex: 3),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
