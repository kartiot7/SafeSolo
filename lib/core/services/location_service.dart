import 'package:geolocator/geolocator.dart';

class LocationService {
  /// Ensure location services + permissions are enabled
  static Future<void> ensureLocationReady() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      throw 'Location services are disabled';
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw 'Location permission denied';
    }

    if (permission == LocationPermission.deniedForever) {
      throw 'Location permission permanently denied';
    }
  }

  /// Get single location (used when SOS starts)
  static Future<Position> getCurrentLocation() async {
    await ensureLocationReady();

    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 0,
    );

    return await Geolocator.getCurrentPosition(
      locationSettings: locationSettings,
    );
  }

  /// Live location stream (used during SOS tracking)
  static Stream<Position> getLiveLocationStream() {
    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      distanceFilter: 10, // update every 10 meters
    );

    return Geolocator.getPositionStream(locationSettings: locationSettings);
  }
}
