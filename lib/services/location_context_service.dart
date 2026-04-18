import 'package:geolocator/geolocator.dart';

import '../models/location_context.dart';

class LocationContextService {
  Future<LocationContext?> tryGetCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return null;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
        ),
      ).timeout(const Duration(seconds: 5));

      return LocationContext(
        latitude: double.parse(position.latitude.toStringAsFixed(4)),
        longitude: double.parse(position.longitude.toStringAsFixed(4)),
      );
    } catch (_) {
      return null;
    }
  }
}
