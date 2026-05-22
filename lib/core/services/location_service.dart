import 'package:geolocator/geolocator.dart';

/// LocationService handles getting the device's current GPS location.
///
/// Clean architecture flow:
///   Provider → LocationService → Geolocator package → Device GPS
class LocationService {
  // ---------------------------------------------------------------------------
  // GET CURRENT LOCATION
  // ---------------------------------------------------------------------------

  /// Gets the device's current location.
  /// Returns a [Position] object with [latitude] and [longitude].
  /// Throws a user-friendly [Exception] if anything goes wrong.
  ///
  /// Usage in Provider:
  ///   final position = await locationService.getCurrentLocation();
  ///   print(position.latitude);  // e.g. 30.0444
  ///   print(position.longitude); // e.g. 31.2357
  Future<Position> getCurrentLocation() async {
    // Step 1: Check if the device's location service (GPS) is turned on
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      // GPS is off — ask the user to turn it on in device settings
      throw Exception(
        'Location services are disabled. Please enable GPS in your device settings.',
      );
    }

    // Step 2: Check what permission the user has given us
    LocationPermission permission = await Geolocator.checkPermission();

    // Step 3: If not granted yet, ask the user for permission
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();

      // User tapped "Deny" on the permission dialog
      if (permission == LocationPermission.denied) {
        throw Exception(
          'Location permission denied. Please allow location access to use this feature.',
        );
      }
    }

    // Step 4: If permanently denied, we cannot ask again — send user to settings
    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Location permission is permanently denied. '
        'Please go to app settings and enable location access.',
      );
    }

    // Step 5: Permission is granted — get the actual position
    try {
      final Position position = await Geolocator.getCurrentPosition(
        // balanced is a good default — not too slow, not too battery-heavy
        desiredAccuracy: LocationAccuracy.medium,
      );

      return position;
    } catch (e) {
      throw Exception('Failed to get location: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // OPEN APP SETTINGS (helper for permanently denied case)
  // ---------------------------------------------------------------------------

  /// Opens the app's permission settings page on the device.
  /// Call this when permission is permanently denied so the user can fix it.
  ///
  /// Usage:
  ///   await locationService.openSettings();
  Future<void> openSettings() async {
    await Geolocator.openAppSettings();
  }
}
