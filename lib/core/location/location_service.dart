import 'package:geolocator/geolocator.dart';

import 'package:vibora/core/errors/app_exception.dart';

/// Permission state reported cleanly to UI layers.
enum DeviceLocationAccess { granted, denied, deniedForever, serviceDisabled }

/// Result of an explicit, user-triggered permission & coordinate request.
class LocationCheckResult {
  const LocationCheckResult({
    required this.access,
    this.latitude,
    this.longitude,
  });

  final DeviceLocationAccess access;
  final double? latitude;
  final double? longitude;
}

/// Thin wrapper around [Geolocator] for on-demand permission checks and live
/// GPS coordinates.
///
/// Never tracks users in the background and never synthesizes mock coordinates.
class LocationService {
  const LocationService();

  /// Requests location permission only when explicitly triggered by the user,
  /// returning the approximate current position if granted.
  Future<LocationCheckResult> requestAndGetPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return const LocationCheckResult(
        access: DeviceLocationAccess.serviceDisabled,
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      return const LocationCheckResult(access: DeviceLocationAccess.denied);
    }

    if (permission == LocationPermission.deniedForever) {
      return const LocationCheckResult(
        access: DeviceLocationAccess.deniedForever,
      );
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
      ),
    );
    return LocationCheckResult(
      access: DeviceLocationAccess.granted,
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }

  /// Convenience method retained for strict error-throwing call sites.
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
