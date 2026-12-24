import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

enum LocationAccessState {
  grantedBackground,
  grantedForegroundOnly,
  denied,
  deniedForever,
  serviceDisabled,
  unsupported,
}

class LocationAccessResult {
  final LocationAccessState state;
  final String message;

  const LocationAccessResult({
    required this.state,
    required this.message,
  });

  bool get canReadLocation =>
      state == LocationAccessState.grantedBackground ||
      state == LocationAccessState.grantedForegroundOnly;
}

class LocationService {
  Future<LocationAccessResult> checkStatus() async {
    if (kIsWeb) {
      return const LocationAccessResult(
        state: LocationAccessState.unsupported,
        message: 'Background geofencing is supported on Android devices only.',
      );
    }

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationAccessResult(
          state: LocationAccessState.serviceDisabled,
          message: 'Location services (GPS) are turned off on this device.',
        );
      }

      final whenInUse = await Permission.locationWhenInUse.status;
      if (whenInUse.isPermanentlyDenied) {
        return const LocationAccessResult(
          state: LocationAccessState.deniedForever,
          message:
              'Location permission is permanently denied. Enable it in App Settings.',
        );
      }
      if (!whenInUse.isGranted) {
        return const LocationAccessResult(
          state: LocationAccessState.denied,
          message: 'Location permission has not been granted yet.',
        );
      }

      final always = await Permission.locationAlways.status;
      if (always.isGranted) {
        return const LocationAccessResult(
          state: LocationAccessState.grantedBackground,
          message:
              'Allow all the time is granted. Foreground & background geofencing are permitted.',
        );
      }

      return const LocationAccessResult(
        state: LocationAccessState.grantedForegroundOnly,
        message:
            'Foreground location is granted. Allow background location in Settings for alerts while the app is closed.',
      );
    } catch (e) {
      return LocationAccessResult(
        state: LocationAccessState.denied,
        message: 'Could not check location status: $e',
      );
    }
  }

  Future<LocationAccessResult> requestLocationPermissions({
    bool includeBackground = true,
  }) async {
    if (kIsWeb) {
      return const LocationAccessResult(
        state: LocationAccessState.unsupported,
        message: 'Native Android location permissions are not available on web.',
      );
    }

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationAccessResult(
          state: LocationAccessState.serviceDisabled,
          message: 'Please turn on GPS / Location Services first.',
        );
      }

      var whenInUse = await Permission.locationWhenInUse.status;
      if (!whenInUse.isGranted) {
        whenInUse = await Permission.locationWhenInUse.request();
      }

      if (whenInUse.isPermanentlyDenied) {
        return const LocationAccessResult(
          state: LocationAccessState.deniedForever,
          message:
              'Location permission is permanently denied. Open App Settings to allow it.',
        );
      }
      if (!whenInUse.isGranted) {
        return const LocationAccessResult(
          state: LocationAccessState.denied,
          message:
              'Location permission was denied. You can still use manual or preset locations.',
        );
      }

      if (includeBackground) {
        final always = await Permission.locationAlways.request();
        if (always.isGranted) {
          return const LocationAccessResult(
            state: LocationAccessState.grantedBackground,
            message: 'Location permission granted ("Allow all the time").',
          );
        }
        return const LocationAccessResult(
          state: LocationAccessState.grantedForegroundOnly,
          message:
              'While-using-app permission granted. For alerts when closed, choose "Allow all the time" in Android Settings.',
        );
      }

      return const LocationAccessResult(
        state: LocationAccessState.grantedForegroundOnly,
        message: 'Foreground location permission granted.',
      );
    } catch (e) {
      return LocationAccessResult(
        state: LocationAccessState.denied,
        message: 'Location permission request failed: $e',
      );
    }
  }

  Future<Position?> getCurrentPosition() async {
    try {
      final access = await requestLocationPermissions(includeBackground: false);
      if (!access.canReadLocation) return null;

      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );
    } catch (_) {
      return null;
    }
  }

  Stream<Position> positionStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 15,
      ),
    );
  }

  Future<bool> openDeviceAppSettings() async {
    if (kIsWeb) return false;
    return openAppSettings();
  }

  Future<bool> openDeviceLocationSettings() async {
    if (kIsWeb) return false;
    return Geolocator.openLocationSettings();
  }
}
