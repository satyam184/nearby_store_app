import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

enum LocationState {
  initial,
  loading,
  success,
  permissionDenied,
  permissionDeniedForever,
  serviceDisabled,
  error,
}

class LocationController extends ChangeNotifier {
  LocationState state = LocationState.initial;

  Position? position;

  String? errorMessage;

  Future<void> getCurrentLocation() async {
    state = LocationState.loading;
    errorMessage = null;

    notifyListeners();

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        state = LocationState.serviceDisabled;
        notifyListeners();
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        state = LocationState.permissionDenied;
        notifyListeners();
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        state = LocationState.permissionDeniedForever;
        notifyListeners();
        return;
      }

      position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      ).timeout(const Duration(seconds: 10));

      state = LocationState.success;
    } catch (e) {
      errorMessage = e.toString();
      state = LocationState.error;
    }

    notifyListeners();
  }

  Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }

  Future<void> openAppSettings() async {
    await Geolocator.openAppSettings();
  }
}
