import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../prayer_times_provider.dart';
import '../../../../core/theme/theme_provider.dart';

class KonumSecimEkrani extends ConsumerStatefulWidget {
  const KonumSecimEkrani({super.key});

  @override
  ConsumerState<KonumSecimEkrani> createState() => _KonumSecimEkraniState();
}

class _KonumSecimEkraniState extends ConsumerState<KonumSecimEkrani> {
  List<Map<String, dynamic>> _countries = [];
  List<Map<String, dynamic>> _cities = [];
  List<Map<String, dynamic>> _districts = [];

  String? _selectedCountryId;
  String? _selectedCountryName;

  String? _selectedCityId;
  String? _selectedCityName;

  String? _selectedDistrictId;
  String? _selectedDistrictName;

  bool _loadingCountries = false;
  bool _loadingCities = false;
  bool _loadingDistricts = false;
  bool _detectingLocation = false;
  bool _autoLocationEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadAutoLocationPref();
    _loadCountries();
  }

  Future<void> _loadAutoLocationPref() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _autoLocationEnabled = prefs.getBool('pref_auto_location') ?? true;
    });
  }

  Future<void> _saveAutoLocationPref(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('pref_auto_location', value);
    if (!mounted) return;
    setState(() {
      _autoLocationEnabled = value;
    });
    if (value) {
      _autoDetectLocation();
    }
  }

  static String _normalizeTurkish(String text) {
    return text
        .trim()
        .replaceAll('İ', 'I')
        .replaceAll('i', 'I')
        .replaceAll('ı', 'I')
        .replaceAll('Ğ', 'G')
        .replaceAll('ğ', 'G')
        .replaceAll('Ü', 'U')
        .replaceAll('ü', 'U')
        .replaceAll('Ş', 'S')
        .replaceAll('ş', 'S')
        .replaceAll('Ö', 'O')
        .replaceAll('ö', 'O')
        .replaceAll('Ç', 'C')
        .replaceAll('ç', 'C')
        .toUpperCase();
  }

  bool _isTurkey(Map<String, dynamic> c) {
    final id = _parseId(c);
    if (id == '2') return true;
    final norm = _normalizeTurkish(_parseName(c));
    final normEn = _normalizeTurkish((c['nameEn'] ?? c['UlkeAdiEn'] ?? '').toString());
    return norm == 'TURKIYE' || norm == 'TURKEY' || normEn == 'TURKIYE' || normEn == 'TURKEY';
  }

  Future<void> _loadCountries() async {
    setState(() => _loadingCountries = true);
    final service = ref.read(diyanetServiceProvider);
    final list = await service.ulkeleriGetir();
    if (!mounted) return;

    list.sort((a, b) {
      final isATurkey = _isTurkey(a);
      final isBTurkey = _isTurkey(b);

      if (isATurkey && !isBTurkey) return -1;
      if (!isATurkey && isBTurkey) return 1;

      return _normalizeTurkish(_parseName(a)).compareTo(_normalizeTurkish(_parseName(b)));
    });

    setState(() {
      _countries = list;
      _loadingCountries = false;
    });

    if (list.isNotEmpty) {
      final turkey = list.firstWhere(
        _isTurkey,
        orElse: () => list.first,
      );

      final turkeyId = _parseId(turkey);
      if (turkeyId.isNotEmpty) {
        setState(() {
          _selectedCountryId = turkeyId;
          _selectedCountryName = _parseName(turkey);
        });
        await _loadCities(turkeyId, restoreSaved: true);
        if (mounted && _autoLocationEnabled) {
          _autoDetectLocation();
        }
      }
    }
  }

  Future<void> _loadCities(String countryId, {bool restoreSaved = false}) async {
    setState(() {
      _loadingCities = true;
      _cities = [];
      _districts = [];
      _selectedCityId = null;
      _selectedCityName = null;
      _selectedDistrictId = null;
      _selectedDistrictName = null;
    });
    final service = ref.read(diyanetServiceProvider);
    final list = await service.sehirleriGetir(countryId);
    if (!mounted) return;

    list.sort((a, b) => _normalizeTurkish(_parseName(a)).compareTo(_normalizeTurkish(_parseName(b))));

    setState(() {
      _cities = list;
      _loadingCities = false;
    });

    if (restoreSaved && list.isNotEmpty) {
      final savedFull = ref.read(seciliSehirAdiProvider);
      final savedDistrictId = ref.read(seciliSehirIdProvider);
      final parts = savedFull.split(' - ');
      final savedCityPart = _normalizeTurkish(parts.first);
      final savedDistPart = parts.length > 1 ? _normalizeTurkish(parts.last) : '';

      Map<String, dynamic>? matchedCity;
      for (final c in list) {
        final cNorm = _normalizeTurkish(_parseName(c));
        if (cNorm == savedCityPart || cNorm.contains(savedCityPart) || savedCityPart.contains(cNorm)) {
          matchedCity = c;
          break;
        }
      }

      if (matchedCity != null) {
        final cityId = _parseId(matchedCity);
        final cityName = _parseName(matchedCity);
        setState(() {
          _selectedCityId = cityId;
          _selectedCityName = cityName;
        });
        await _loadDistricts(cityId);
        if (!mounted || _districts.isEmpty) return;

        Map<String, dynamic>? matchedDist;
        for (final d in _districts) {
          if (_parseId(d) == savedDistrictId) {
            matchedDist = d;
            break;
          }
          final dNorm = _normalizeTurkish(_parseName(d));
          if (savedDistPart.isNotEmpty && (dNorm == savedDistPart || dNorm.contains(savedDistPart))) {
            matchedDist = d;
            break;
          }
        }
        matchedDist ??= _districts.first;
        setState(() {
          _selectedDistrictId = _parseId(matchedDist!);
          _selectedDistrictName = _parseName(matchedDist);
        });
      }
    }
  }

  Future<void> _loadDistricts(String cityId) async {
    setState(() {
      _loadingDistricts = true;
      _districts = [];
      _selectedDistrictId = null;
      _selectedDistrictName = null;
    });
    final service = ref.read(diyanetServiceProvider);
    final list = await service.ilceleriGetir(cityId);
    if (!mounted) return;

    list.sort((a, b) => _parseName(a).compareTo(_parseName(b)));

    setState(() {
      _districts = list;
      _loadingDistricts = false;
    });
  }

  Future<void> _autoDetectLocation() async {
    setState(() => _detectingLocation = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Lütfen cihazınızın konum (GPS) servisini açın.')),
          );
        }
        setState(() => _detectingLocation = false);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Konum izni verilmedi.')),
            );
          }
          setState(() => _detectingLocation = false);
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Konum izni engellenmiş. Cihaz ayarlarından izin verin.')),
          );
        }
        setState(() => _detectingLocation = false);
        return;
      }

      Position? position = await Geolocator.getLastKnownPosition();
      position ??= await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.low),
      ).timeout(
        const Duration(seconds: 8),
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

      List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final detectedCity = (place.administrativeArea ?? place.locality ?? '').replaceAll(' İli', '').replaceAll(' Province', '').trim();
        final detectedDistrict = (place.subAdministrativeArea ?? place.subLocality ?? place.locality ?? '').replaceAll(' İlçesi', '').trim();

        if (_countries.isNotEmpty) {
          final turkey = _countries.firstWhere(
            _isTurkey,
            orElse: () => _countries.first,
          );
          final countryId = _parseId(turkey);
          _selectedCountryId = countryId;
          _selectedCountryName = _parseName(turkey);

          final service = ref.read(diyanetServiceProvider);
          final cities = await service.sehirleriGetir(countryId);
          if (!mounted) return;
          setState(() {
            _cities = cities;
          });

          final normDetectedCity = _normalizeTurkish(detectedCity);
          Map<String, dynamic>? matchedCity;
          if (normDetectedCity.isNotEmpty) {
            for (var c in cities) {
              final cityName = _normalizeTurkish(_parseName(c));
              if (cityName == normDetectedCity ||
                  cityName.contains(normDetectedCity) ||
                  normDetectedCity.contains(cityName)) {
                matchedCity = c;
                break;
              }
            }
          }

          if (matchedCity != null) {
            final cityId = _parseId(matchedCity);
            final cityName = _parseName(matchedCity);
            _selectedCityId = cityId;
            _selectedCityName = cityName;

            final districts = await service.ilceleriGetir(cityId);
            if (!mounted) return;
            setState(() {
              _districts = districts;
            });

            final normDetectedDistrict = _normalizeTurkish(detectedDistrict);
            Map<String, dynamic>? matchedDistrict;
            if (normDetectedDistrict.isNotEmpty) {
              for (var d in districts) {
                final distName = _normalizeTurkish(_parseName(d));
                if (distName == normDetectedDistrict ||
                    distName.contains(normDetectedDistrict) ||
                    normDetectedDistrict.contains(distName)) {
                  matchedDistrict = d;
                  break;
                }
              }
            }

            if (matchedDistrict != null) {
              _selectedDistrictId = _parseId(matchedDistrict);
              _selectedDistrictName = _parseName(matchedDistrict);
            } else if (districts.isNotEmpty) {
              // Merkez ilçeyi veya ilk ilçeyi seç
              final central = districts.firstWhere(
                (d) => _normalizeTurkish(_parseName(d)) == normDetectedCity ||
                    _normalizeTurkish(_parseName(d)).contains('MERKEZ'),
                orElse: () => districts.first,
              );
              _selectedDistrictId = _parseId(central);
              _selectedDistrictName = _parseName(central);
            }

            if (_selectedDistrictId != null && _selectedDistrictId!.isNotEmpty) {
              final fullName = '$_selectedCityName - ${_selectedDistrictName ?? ''}';
              await ref.read(seciliSehirIdProvider.notifier).idDegistir(_selectedDistrictId!);
              await ref.read(seciliSehirAdiProvider.notifier).nameDegistir(fullName);
            }

            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('📍 Otomatik Konum Algılandı: $_selectedCityName - ${_selectedDistrictName ?? ''}'),
                  backgroundColor: ref.read(themeProvider).primaryAccent,
                ),
              );
            }
          }
        }
      }
    } catch (e) {
      debugPrint("Otomatik konum hatası: $e");
      if (mounted) {
        final errorMsg = e.toString().contains('MissingPluginException')
            ? 'Yeni GPS paketi eklendi. Lütfen uygulamayı bir defa tamamen kapatıp (Full Restart) yeniden çalıştırın.'
            : 'Konum tespit edilemedi. Lütfen manuel seçim yapın.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMsg)),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _detectingLocation = false);
      }
    }
  }

  String _parseId(Map<String, dynamic> item) {
    return (item['id'] ?? item['Id'] ?? item['placeId'] ?? item['UlkeID'] ?? item['SehirID'] ?? item['IlceID'] ?? '').toString();
  }

  String _parseName(Map<String, dynamic> item) {
    return (item['name'] ?? item['Name'] ?? item['UlkeAdi'] ?? item['SehirAdi'] ?? item['IlceAdi'] ?? item['nameTurkish'] ?? '').toString();
  }

  void _openSearchableModal({
    required String baslik,
    required List<Map<String, dynamic>> items,
    required String? currentSelectedId,
    required Function(Map<String, dynamic> selected) onSelect,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _AramaliSecimSheet(
          baslik: baslik,
          items: items,
          parseId: _parseId,
          parseName: _parseName,
          selectedId: currentSelectedId,
          onSelect: onSelect,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeTheme = ref.watch(themeProvider);
    final canSave = _selectedDistrictId != null;

    return Container(
      color: activeTheme.backgroundColor,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            'Konum Seçin',
            style: TextStyle(color: activeTheme.textColor, fontWeight: FontWeight.bold, fontSize: 18),
          ),
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: activeTheme.textColor),
        ),
        body: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // OTOMATİK KONUM SWITCHİ & BUTONU KARTI
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: activeTheme.cardBackground,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: activeTheme.cardBorder),
                ),
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Otomatik Konum Güncelleme (GPS)',
                        style: TextStyle(color: activeTheme.textColor, fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      subtitle: Text(
                        'Açık olduğunda gittiğiniz her şehirde vakitler otomatik güncellenir',
                        style: TextStyle(color: activeTheme.subtitleColor, fontSize: 11),
                      ),
                      value: _autoLocationEnabled,
                      activeTrackColor: activeTheme.primaryAccent,
                      onChanged: (val) => _saveAutoLocationPref(val),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: _detectingLocation
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2, color: activeTheme.onPrimary),
                              )
                            : Icon(Icons.my_location_rounded, color: activeTheme.onPrimary, size: 19),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _detectingLocation ? 'GPS ile Konum Aranıyor...' : '📍 Şimdi Konumumu Bul',
                            style: TextStyle(color: activeTheme.onPrimary, fontWeight: FontWeight.bold, fontSize: 13.5),
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: activeTheme.primaryAccent,
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 2,
                        ),
                        onPressed: _detectingLocation ? null : _autoDetectLocation,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              Text(
                'Veya listeden ülke, şehir ve ilçenizi manuel seçebilirsiniz:',
                style: TextStyle(fontSize: 13, color: activeTheme.subtitleColor, height: 1.4),
              ),
              const SizedBox(height: 14),

              _buildSelectorCard(
                label: 'Ülke',
                valueText: _selectedCountryName ?? 'Ülke Seçin',
                icon: Icons.public,
                isLoading: _loadingCountries,
                isEnabled: _countries.isNotEmpty,
                activeTheme: activeTheme,
                onTap: () {
                  _openSearchableModal(
                    baslik: 'Ülke Ara / Seç',
                    items: _countries,
                    currentSelectedId: _selectedCountryId,
                    onSelect: (selected) {
                      final id = _parseId(selected);
                      final name = _parseName(selected);
                      setState(() {
                        _selectedCountryId = id;
                        _selectedCountryName = name;
                      });
                      _loadCities(id);
                    },
                  );
                },
              ),
              const SizedBox(height: 12),

              _buildSelectorCard(
                label: 'Şehir',
                valueText: _selectedCityName ?? (_selectedCountryId == null ? 'Önce Ülke Seçin' : 'Şehir Seçin'),
                icon: Icons.location_city,
                isLoading: _loadingCities,
                isEnabled: _selectedCountryId != null && _cities.isNotEmpty,
                activeTheme: activeTheme,
                onTap: () {
                  _openSearchableModal(
                    baslik: 'Şehir Ara / Seç',
                    items: _cities,
                    currentSelectedId: _selectedCityId,
                    onSelect: (selected) {
                      final id = _parseId(selected);
                      final name = _parseName(selected);
                      setState(() {
                        _selectedCityId = id;
                        _selectedCityName = name;
                      });
                      _loadDistricts(id);
                    },
                  );
                },
              ),
              const SizedBox(height: 12),

              _buildSelectorCard(
                label: 'İlçe',
                valueText: _selectedDistrictName ?? (_selectedCityId == null ? 'Önce Şehir Seçin' : 'İlçe Seçin'),
                icon: Icons.map,
                isLoading: _loadingDistricts,
                isEnabled: _selectedCityId != null && _districts.isNotEmpty,
                activeTheme: activeTheme,
                onTap: () {
                  _openSearchableModal(
                    baslik: 'İlçe Ara / Seç',
                    items: _districts,
                    currentSelectedId: _selectedDistrictId,
                    onSelect: (selected) {
                      final id = _parseId(selected);
                      final name = _parseName(selected);
                      setState(() {
                        _selectedDistrictId = id;
                        _selectedDistrictName = name;
                      });
                    },
                  );
                },
              ),
              const Spacer(),

              Container(
                decoration: BoxDecoration(
                  color: canSave ? activeTheme.primaryAccent : activeTheme.textColor.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: canSave ? Colors.transparent : activeTheme.textColor.withValues(alpha: 0.08),
                  ),
                ),
                child: ElevatedButton(
                  onPressed: canSave
                      ? () async {
                          final id = _selectedDistrictId!;
                          final name = '${_selectedCityName ?? ''} - ${_selectedDistrictName ?? ''}';

                          await ref.read(seciliSehirIdProvider.notifier).idDegistir(id);
                          await ref.read(seciliSehirAdiProvider.notifier).nameDegistir(name);

                          if (context.mounted) {
                            Navigator.pop(context);
                          }
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(
                    'Konumu Kaydet',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: canSave ? activeTheme.onPrimary : activeTheme.subtitleColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectorCard({
    required String label,
    required String valueText,
    required IconData icon,
    required bool isLoading,
    required bool isEnabled,
    required dynamic activeTheme,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: activeTheme.primaryAccent,
            fontSize: 13,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: (isEnabled && !isLoading) ? onTap : null,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: isEnabled
                  ? activeTheme.cardBackground
                  : activeTheme.textColor.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isEnabled
                    ? activeTheme.cardBorder
                    : activeTheme.textColor.withValues(alpha: 0.05),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isEnabled ? activeTheme.primaryAccent : activeTheme.subtitleColor,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    valueText,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: isEnabled && valueText != 'Şehir Seçin' && valueText != 'İlçe Seçin'
                          ? FontWeight.w600
                          : FontWeight.normal,
                      color: isEnabled ? activeTheme.textColor : activeTheme.subtitleColor,
                    ),
                  ),
                ),
                if (isLoading)
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: activeTheme.primaryAccent,
                    ),
                  )
                else
                  Icon(
                    Icons.search_rounded,
                    color: isEnabled ? activeTheme.primaryAccent : activeTheme.subtitleColor,
                    size: 18,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AramaliSecimSheet extends ConsumerStatefulWidget {
  final String baslik;
  final List<Map<String, dynamic>> items;
  final String Function(Map<String, dynamic>) parseId;
  final String Function(Map<String, dynamic>) parseName;
  final String? selectedId;
  final Function(Map<String, dynamic>) onSelect;

  const _AramaliSecimSheet({
    required this.baslik,
    required this.items,
    required this.parseId,
    required this.parseName,
    required this.selectedId,
    required this.onSelect,
  });

  @override
  ConsumerState<_AramaliSecimSheet> createState() => _AramaliSecimSheetState();
}

class _AramaliSecimSheetState extends ConsumerState<_AramaliSecimSheet> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _filteredItems = [];

  @override
  void initState() {
    super.initState();
    _filteredItems = List.from(widget.items);
  }

  void _filter(String query) {
    final q = _KonumSecimEkraniState._normalizeTurkish(query);
    setState(() {
      if (q.isEmpty) {
        _filteredItems = List.from(widget.items);
      } else {
        _filteredItems = widget.items.where((item) {
          final name = _KonumSecimEkraniState._normalizeTurkish(widget.parseName(item));
          return name.contains(q);
        }).toList();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeTheme = ref.watch(themeProvider);

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: activeTheme.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: activeTheme.cardBorder),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: activeTheme.textColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 14),

          Text(
            widget.baslik,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: activeTheme.primaryAccent,
            ),
          ),
          const SizedBox(height: 14),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              style: TextStyle(color: activeTheme.textColor, fontSize: 15),
              onChanged: _filter,
              decoration: InputDecoration(
                hintText: 'Aramak için yazın... (Örn: Amasya)',
                hintStyle: TextStyle(color: activeTheme.subtitleColor),
                prefixIcon: Icon(Icons.search, color: activeTheme.primaryAccent),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear, color: activeTheme.subtitleColor),
                        onPressed: () {
                          _searchController.clear();
                          _filter('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: activeTheme.textColor.withValues(alpha: 0.06),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: activeTheme.cardBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: activeTheme.primaryAccent, width: 1.5),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          Expanded(
            child: _filteredItems.isEmpty
                ? Center(
                    child: Text(
                      'Sonuç bulunamadı',
                      style: TextStyle(color: activeTheme.subtitleColor, fontSize: 14),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    itemCount: _filteredItems.length,
                    itemBuilder: (context, index) {
                      final item = _filteredItems[index];
                      final id = widget.parseId(item);
                      final name = widget.parseName(item);
                      final isSelected = id == widget.selectedId;

                      return ListTile(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        selected: isSelected,
                        selectedTileColor: activeTheme.primaryAccent.withValues(alpha: 0.12),
                        title: Text(
                          name,
                          style: TextStyle(
                            color: isSelected ? activeTheme.primaryAccent : activeTheme.textColor,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            fontSize: 15,
                          ),
                        ),
                        trailing: isSelected
                            ? Icon(Icons.check_circle, color: activeTheme.primaryAccent, size: 20)
                            : null,
                        onTap: () {
                          widget.onSelect(item);
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
