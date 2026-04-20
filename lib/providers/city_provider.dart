import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../constants/city_locations.dart';

/// Singleton that holds the currently selected city across all screens.
/// On first launch, [initFromGPS] tries to detect the user's city from GPS.
/// Falls back to 'Phnom Penh' if GPS is unavailable or city is not in our list.
class CityProvider extends ChangeNotifier {
  CityProvider._();
  static final CityProvider instance = CityProvider._();

  String _city = 'Phnom Penh';
  bool _isDetecting = false;

  String get city => _city;
  bool get isDetecting => _isDetecting;

  /// Call once from main.dart or your root widget's initState.
  /// Silently falls back — never throws.
  Future<void> initFromGPS() async {
    if (_isDetecting) return;
    _isDetecting = true;
    notifyListeners();

    try {
      // 1. Check location service
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      // 2. Check / request permission
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }

      // 3. Get position (low accuracy is fine for city-level detection)
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
        ),
      ).timeout(const Duration(seconds: 6));

      // 4. Reverse geocode → placemark
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      ).timeout(const Duration(seconds: 6));

      if (placemarks.isEmpty) return;

      // 5. Try to match locality / subAdminArea against our known city list
      final detected = _matchCity(placemarks.first);
      if (detected != null) {
        _city = detected;
        notifyListeners();
      }
    } catch (_) {
      // GPS or geocoding failed — stay on default city
    } finally {
      _isDetecting = false;
      notifyListeners();
    }
  }

  /// Manually change city (e.g. from CityPickerWidget).
  void setCity(String city) {
    _city = city;
    notifyListeners();
  }

  /// Match placemark fields against the keys in kCityLocations.
  /// Tries: locality → subAdministrativeArea → administrativeArea
  String? _matchCity(Placemark placemark) {
    final candidates = [
      placemark.locality,
      placemark.subAdministrativeArea,
      placemark.administrativeArea,
    ].whereType<String>().where((s) => s.isNotEmpty).toList();

    final knownCities = kCityLocations.keys.toList();

    for (final candidate in candidates) {
      // Exact match (case-insensitive)
      final exact = knownCities.firstWhere(
            (c) => c.toLowerCase() == candidate.toLowerCase(),
        orElse: () => '',
      );
      if (exact.isNotEmpty) return exact;

      // Partial match — candidate contains a known city name or vice versa
      final partial = knownCities.firstWhere(
            (c) =>
        candidate.toLowerCase().contains(c.toLowerCase()) ||
            c.toLowerCase().contains(candidate.toLowerCase()),
        orElse: () => '',
      );
      if (partial.isNotEmpty) return partial;
    }

    return null; // no match → caller keeps default
  }
}