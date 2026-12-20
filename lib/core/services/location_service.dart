import 'package:farmfleet/core/config/cities.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

@immutable
class LocationResult {
  const LocationResult({
    required this.lat,
    required this.lng,
    required this.usedFallback,
  });

  final double lat;
  final double lng;
  final bool usedFallback;
}

final locationServiceProvider = Provider<LocationService>((ref) {
  return const LocationService();
});

class LocationService {
  const LocationService();

  /// Attempts to read current GPS coordinates via [Geolocator].
  ///
  /// Gracefully falls back to [fallbackCity]'s centroid (`lat`, `lng`) whenever
  /// location services are disabled, permission is denied/forever-denied, or
  /// lookup times out.
  Future<LocationResult> resolveCoordinates({
    required SupportedCity fallbackCity,
  }) async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return LocationResult(
          lat: fallbackCity.lat,
          lng: fallbackCity.lng,
          usedFallback: true,
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever ||
          permission == LocationPermission.unableToDetermine) {
        return LocationResult(
          lat: fallbackCity.lat,
          lng: fallbackCity.lng,
          usedFallback: true,
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return LocationResult(
        lat: position.latitude,
        lng: position.longitude,
        usedFallback: false,
      );
    } catch (_) {
      return LocationResult(
        lat: fallbackCity.lat,
        lng: fallbackCity.lng,
        usedFallback: true,
      );
    }
  }
}
