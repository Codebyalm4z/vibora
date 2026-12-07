import 'package:geolocator/geolocator.dart';

import 'package:vibora/core/errors/app_exception.dart';

/// Thin wrapper around [Geolocator] for permission checks and live GPS access.
///
/// Never synthesizes fallback or mock coordinates when location is unavailable.
class LocationService {
  const LocationService();

  /// Ensures device location services are enabled and permissions are granted,
  /// then returns the current [Position].
  Future<Position> getCurrentPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationException(
        'Location services are disabled on this device.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw const LocationException('Location permission was denied.');
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(
        'Location permission is permanently denied.',
      );
    }

    return Geolocator.getCurrentPosition();
  }
}
