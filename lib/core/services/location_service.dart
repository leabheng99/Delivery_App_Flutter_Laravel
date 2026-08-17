import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/selected_location.dart';

class LocationService {
  LocationService._();

  static const _keyAddress = 'delivery_address';
  static const _keyLat = 'delivery_lat';
  static const _keyLng = 'delivery_lng';

  /// Center of Phnom Penh (Independence Monument area).
  static const LatLng defaultCenter = LatLng(11.5564, 104.9282);

  /// Bounding box for Phnom Penh delivery zone.
  static const double phnomPenhMinLat = 11.44;
  static const double phnomPenhMaxLat = 11.72;
  static const double phnomPenhMinLng = 104.75;
  static const double phnomPenhMaxLng = 105.08;

  static final ValueNotifier<SelectedLocation?> notifier = ValueNotifier(null);

  static bool isWithinPhnomPenh(double latitude, double longitude) {
    return latitude >= phnomPenhMinLat &&
        latitude <= phnomPenhMaxLat &&
        longitude >= phnomPenhMinLng &&
        longitude <= phnomPenhMaxLng;
  }

  static LatLng clampToPhnomPenh(double latitude, double longitude) {
    return LatLng(
      latitude.clamp(phnomPenhMinLat, phnomPenhMaxLat),
      longitude.clamp(phnomPenhMinLng, phnomPenhMaxLng),
    );
  }

  static SelectedLocation get defaultPhnomPenhLocation => SelectedLocation(
        address: 'Phnom Penh, Cambodia',
        latitude: defaultCenter.latitude,
        longitude: defaultCenter.longitude,
      );

  static Future<SelectedLocation?> loadSavedLocation() async {
    final prefs = await SharedPreferences.getInstance();
    final address = prefs.getString(_keyAddress);
    final lat = prefs.getDouble(_keyLat);
    final lng = prefs.getDouble(_keyLng);

    if (address == null || lat == null || lng == null) return null;

    if (!isWithinPhnomPenh(lat, lng)) {
      await clearSavedLocation();
      return null;
    }

    final location = SelectedLocation(address: address, latitude: lat, longitude: lng);
    notifier.value = location;
    return location;
  }

  static Future<void> clearSavedLocation() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyAddress);
    await prefs.remove(_keyLat);
    await prefs.remove(_keyLng);
    notifier.value = null;
  }

  static Future<void> saveLocation(SelectedLocation location) async {
    if (!isWithinPhnomPenh(location.latitude, location.longitude)) {
      throw LocationOutsidePhnomPenhException();
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyAddress, location.address);
    await prefs.setDouble(_keyLat, location.latitude);
    await prefs.setDouble(_keyLng, location.longitude);
    notifier.value = location;
  }

  static Future<bool> requestPermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) return false;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  static Future<SelectedLocation?> getCurrentLocation() async {
    final hasPermission = await requestPermission();
    if (!hasPermission) return null;

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      if (!isWithinPhnomPenh(position.latitude, position.longitude)) {
        return null;
      }

      final address = await reverseGeocode(position.latitude, position.longitude);
      return SelectedLocation(
        address: address,
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<LocationValidationResult> validateCoordinates(
    double latitude,
    double longitude,
  ) async {
    if (!isWithinPhnomPenh(latitude, longitude)) {
      return LocationValidationResult.invalidOutsideBounds;
    }

    try {
      final placemarks = await placemarkFromCoordinates(
        latitude,
        longitude,
      );

      if (placemarks.isEmpty) {
        return LocationValidationResult.valid;
      }

      final place = placemarks.first;
      if (!_isCambodia(place)) {
        return LocationValidationResult.invalidNotCambodia;
      }

      if (!_isPhnomPenh(place)) {
        return LocationValidationResult.invalidNotPhnomPenh;
      }

      return LocationValidationResult.valid;
    } catch (_) {
      return isWithinPhnomPenh(latitude, longitude)
          ? LocationValidationResult.valid
          : LocationValidationResult.invalidOutsideBounds;
    }
  }

  static Future<String> reverseGeocode(double latitude, double longitude) async {
    try {
      final placemarks = await placemarkFromCoordinates(
        latitude,
        longitude,
      );
      if (placemarks.isNotEmpty) {
        final formatted = _formatPlacemark(placemarks.first);
        if (formatted.isNotEmpty) return formatted;
      }
    } catch (_) {
      // Fall through to coordinates fallback.
    }
    return '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}, Phnom Penh, Cambodia';
  }

  static String _formatPlacemark(Placemark place) {
    final parts = <String>[
      if (place.name != null && place.name!.isNotEmpty && place.name != place.street) place.name!,
      if (place.street != null && place.street!.isNotEmpty) place.street!,
      if (place.subLocality != null && place.subLocality!.isNotEmpty) place.subLocality!,
      if (place.locality != null && place.locality!.isNotEmpty) place.locality!,
      if (place.administrativeArea != null && place.administrativeArea!.isNotEmpty) place.administrativeArea!,
      if (place.country != null && place.country!.isNotEmpty) place.country!,
    ];

    final unique = <String>[];
    for (final part in parts) {
      if (!unique.contains(part)) unique.add(part);
    }
    return unique.join(', ');
  }

  static bool _isCambodia(Placemark place) {
    final country = (place.isoCountryCode ?? place.country ?? '').toLowerCase();
    return country == 'kh' ||
        country.contains('cambodia') ||
        country.contains('kampuchea') ||
        (place.country ?? '').contains('កម្ពុជា');
  }

  static bool _isPhnomPenh(Placemark place) {
    final cityText = [
      place.locality,
      place.subAdministrativeArea,
      place.administrativeArea,
      place.subLocality,
    ].whereType<String>().join(' ').toLowerCase();

    return cityText.contains('phnom penh') ||
        cityText.contains('phnompenh') ||
        cityText.contains('ភ្នំពេញ');
  }
}

class LatLng {
  final double latitude;
  final double longitude;

  const LatLng(this.latitude, this.longitude);
}

enum LocationValidationResult {
  valid,
  invalidOutsideBounds,
  invalidNotCambodia,
  invalidNotPhnomPenh,
}

class LocationOutsidePhnomPenhException implements Exception {}
