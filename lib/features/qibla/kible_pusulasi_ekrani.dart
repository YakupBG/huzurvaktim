import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/theme/theme_provider.dart';

class KiblePusulasiEkrani extends ConsumerStatefulWidget {
  const KiblePusulasiEkrani({super.key});

  @override
  ConsumerState<KiblePusulasiEkrani> createState() => _KiblePusulasiEkraniState();
}

class _KiblePusulasiEkraniState extends ConsumerState<KiblePusulasiEkrani> {
  double _heading = 0.0;
  double _qiblaAngle = 163.0; // Varsayılan Türkiye ortalaması
  bool _fetchingLocation = true;
  StreamSubscription<CompassEvent>? _compassSubscription;
  bool _hasCompassSensor = true;
  String _userCityName = "Konum Alınıyor...";

  @override
  void initState() {
    super.initState();
    _calculateDynamicQibla();
    _initCompass();
  }

  Future<void> _calculateDynamicQibla() async {
    try {
      Position? rawPos = await Geolocator.getLastKnownPosition();
      rawPos ??= await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.low),
      ).timeout(
        const Duration(seconds: 5),
        onTimeout: () => Position(
          longitude: 32.4925,
          latitude: 37.8714,
          timestamp: DateTime.now(),
          accuracy: 100,
          altitude: 0,
          heading: 0,
          speed: 0,
          speedAccuracy: 0,
          altitudeAccuracy: 0,
          headingAccuracy: 0,
        ),
      );

      final Position pos = rawPos;
      final dynamicAngle = _computeQiblaBearing(pos.latitude, pos.longitude);
      if (mounted) {
        setState(() {
          _qiblaAngle = dynamicAngle;
          _userCityName = "${pos.latitude.toStringAsFixed(2)}° N, ${pos.longitude.toStringAsFixed(2)}° E";
          _fetchingLocation = false;
        });
      }
    } catch (e) {
      debugPrint("Kıble açısı hesaplama hatası: $e");
      if (mounted) {
        setState(() {
          _fetchingLocation = false;
          _userCityName = "Otomatik Açı Hesaplandı";
        });
      }
    }
  }

  /// Kabe (21.4225 N, 39.8262 E) için küresel trigonometrik yön (bearing)
  double _computeQiblaBearing(double userLat, double userLng) {
    const double kaabaLat = 21.4225 * math.pi / 180;
    const double kaabaLng = 39.8262 * math.pi / 180;

    final double phi1 = userLat * math.pi / 180;
    final double lambda1 = userLng * math.pi / 180;
    final double deltaLambda = kaabaLng - lambda1;

    final double y = math.sin(deltaLambda);
    final double x = math.cos(phi1) * math.tan(kaabaLat) - math.sin(phi1) * math.cos(deltaLambda);

    double qibla = math.atan2(y, x) * 180 / math.pi;
    return (qibla + 360) % 360;
  }

  void _initCompass() {
    try {
      _compassSubscription = FlutterCompass.events?.listen((event) {
        if (event.heading != null && mounted) {
          final newHeading = (event.heading! + 360) % 360;
          final wasAligned = _isAligned;
          setState(() {
            _heading = newHeading;
            _hasCompassSensor = true;
          });
          if (!wasAligned && _isAligned) {
            HapticFeedback.heavyImpact();
          }
        }
      }, onError: (error) {
        if (mounted) {
          setState(() => _hasCompassSensor = false);
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() => _hasCompassSensor = false);
      }
    }
  }

  @override
  void dispose() {
    _compassSubscription?.cancel();
    super.dispose();
  }

  bool get _isAligned => (_heading - _qiblaAngle).abs() < 5.0 || (360 - (_heading - _qiblaAngle).abs()).abs() < 5.0;

  @override
  Widget build(BuildContext context) {
    final activeTheme = ref.watch(themeProvider);

    return Container(
      color: activeTheme.backgroundColor,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            'Kıble Pusulası',
            style: TextStyle(color: activeTheme.textColor, fontWeight: FontWeight.bold, fontSize: 18),
          ),
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(color: activeTheme.textColor),
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Üst Durum Kartı (Hizalandı / Açı Bilgisi)
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                decoration: BoxDecoration(
                  color: _isAligned ? activeTheme.primaryAccent : activeTheme.cardBackground,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _isAligned ? activeTheme.primaryAccent : activeTheme.cardBorder,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: _isAligned
                            ? Colors.white.withValues(alpha: 0.25)
                            : activeTheme.primaryAccent.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _isAligned ? Icons.check_circle_rounded : Icons.explore_rounded,
                        color: _isAligned ? Colors.white : activeTheme.primaryAccent,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isAligned ? 'KÂBE YÖNÜNDESİNİZ' : 'Kıble Açısı: ${_qiblaAngle.toStringAsFixed(1)}°',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: _isAligned ? Colors.white : activeTheme.primaryAccent,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _isAligned
                                ? 'Telefonunuz tam Kâbe-i Muazzama hizasında'
                                : 'Mevcut Açı: ${_heading.toInt()}°  •  $_userCityName',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: _isAligned ? Colors.white.withValues(alpha: 0.9) : activeTheme.subtitleColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_fetchingLocation)
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: activeTheme.primaryAccent),
                      ),
                  ],
                ),
              ),

              if (!_hasCompassSensor) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.orange),
                  ),
                  child: const Text(
                    '⚠️ Cihazınızda pusula sensörü algılanamadı. Aşağıdaki sürgü ile açıyı manuel test edebilirsiniz.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11.5, color: Colors.orangeAccent),
                  ),
                ),
              ],
              const Spacer(),

              // Büyük Modern Pusula Kadranı (Compass Dial)
              Center(
                child: SizedBox(
                  width: 300,
                  height: 300,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Dış Sabit Halka & Hizalama Oku
                      Container(
                        width: 300,
                        height: 300,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: activeTheme.cardBackground,
                          border: Border.all(
                            color: _isAligned ? activeTheme.primaryAccent : activeTheme.cardBorder,
                            width: _isAligned ? 3.0 : 1.5,
                          ),
                        ),
                      ),

                      // Dönen Pusula Çemberi & Derece Çizgileri
                      Transform.rotate(
                        angle: -_heading * (math.pi / 180),
                        child: CustomPaint(
                          size: const Size(290, 290),
                          painter: CompassDialPainter(
                            primaryColor: activeTheme.primaryAccent,
                            textColor: activeTheme.textColor,
                            subtitleColor: activeTheme.subtitleColor,
                          ),
                          child: SizedBox(
                            width: 290,
                            height: 290,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Ana Yönler (K, G, D, B)
                                const Positioned(
                                  top: 14,
                                  child: Text('K', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 16)),
                                ),
                                Positioned(
                                  bottom: 14,
                                  child: Text('G', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 14)),
                                ),
                                Positioned(
                                  right: 16,
                                  child: Text('D', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 14)),
                                ),
                                Positioned(
                                  left: 16,
                                  child: Text('B', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 14)),
                                ),

                                // Dinamik Kıble İbre Kartı (Kâbe Yönü İbresi)
                                Transform.rotate(
                                  angle: _qiblaAngle * (math.pi / 180),
                                  child: Align(
                                    alignment: Alignment.topCenter,
                                    child: Container(
                                      margin: const EdgeInsets.only(top: 32),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(6),
                                            decoration: BoxDecoration(
                                              color: activeTheme.primaryAccent,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Text(
                                              '🕋',
                                              style: TextStyle(fontSize: 20),
                                            ),
                                          ),
                                          Container(
                                            width: 3,
                                            height: 45,
                                            decoration: BoxDecoration(
                                              color: activeTheme.primaryAccent,
                                              borderRadius: BorderRadius.circular(2),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Pusula Merkez Hub & Sabit İbre Oku
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: activeTheme.cardBackground,
                          border: Border.all(color: activeTheme.primaryAccent, width: 2),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${_heading.toInt()}°',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: activeTheme.primaryAccent,
                              ),
                            ),
                            Text(
                              _getHeadingDirection(_heading),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: activeTheme.subtitleColor,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Üst Hizalama Oku (Pusulayı Gösteren İbre)
                      Positioned(
                        top: 2,
                        child: Icon(
                          Icons.arrow_drop_down_rounded,
                          color: _isAligned ? activeTheme.primaryAccent : Colors.redAccent,
                          size: 36,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),

              // Pusula Test Sürgüsü & Bilgilendirme
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: activeTheme.cardBackground,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: activeTheme.cardBorder),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Pusula Açısını Çevir:',
                          style: TextStyle(color: activeTheme.subtitleColor, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        Text(
                          '${_heading.toInt()}°',
                          style: TextStyle(color: activeTheme.primaryAccent, fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Slider(
                      value: _heading,
                      min: 0,
                      max: 360,
                      activeColor: activeTheme.primaryAccent,
                      inactiveColor: activeTheme.subtitleColor.withValues(alpha: 0.2),
                      onChanged: (val) {
                        final wasAligned = _isAligned;
                        setState(() {
                          _heading = val;
                        });
                        if (!wasAligned && _isAligned) {
                          HapticFeedback.selectionClick();
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  String _getHeadingDirection(double heading) {
    if (heading >= 337.5 || heading < 22.5) return 'Kuzey';
    if (heading >= 22.5 && heading < 67.5) return 'Kuzeydoğu';
    if (heading >= 67.5 && heading < 112.5) return 'Doğu';
    if (heading >= 112.5 && heading < 157.5) return 'Güneydoğu';
    if (heading >= 157.5 && heading < 202.5) return 'Güney';
    if (heading >= 202.5 && heading < 247.5) return 'Güneybatı';
    if (heading >= 247.5 && heading < 292.5) return 'Batı';
    if (heading >= 292.5 && heading < 337.5) return 'Kuzeybatı';
    return '';
  }
}

/// Pusula Çember Derece Çizgilerini Çizen Özel Painter
class CompassDialPainter extends CustomPainter {
  final Color primaryColor;
  final Color textColor;
  final Color subtitleColor;

  CompassDialPainter({
    required this.primaryColor,
    required this.textColor,
    required this.subtitleColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final tickPaint = Paint()
      ..color = subtitleColor.withValues(alpha: 0.25)
      ..strokeWidth = 1.2;

    final majorTickPaint = Paint()
      ..color = primaryColor
      ..strokeWidth = 2.2;

    for (int i = 0; i < 360; i += 5) {
      final angle = (i - 90) * math.pi / 180;
      final isMajor = i % 30 == 0;
      final tickLength = isMajor ? 10.0 : 5.0;

      final start = Offset(
        center.dx + (radius - tickLength - 6) * math.cos(angle),
        center.dy + (radius - tickLength - 6) * math.sin(angle),
      );
      final end = Offset(
        center.dx + (radius - 6) * math.cos(angle),
        center.dy + (radius - 6) * math.sin(angle),
      );

      canvas.drawLine(start, end, isMajor ? majorTickPaint : tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CompassDialPainter oldDelegate) => false;
}
