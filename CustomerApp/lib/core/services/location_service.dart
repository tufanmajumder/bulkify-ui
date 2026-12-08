import 'package:flutter/services.dart';

/// Service managing device location access and checking hardware GPS status.
class LocationService {
  static const MethodChannel _channel =
      MethodChannel('com.example.customer_app/location');

  static bool? _manualOverride;

  /// Check whether the real device location (GPS / Network location) is ON.
  /// If the user turns OFF location in phone settings or notification shade,
  /// this accurately returns false so that LocationPermissionScreen is displayed.
  static Future<bool> isLocationEnabled() async {
    // If manual override is explicitly provided (e.g. for testing)
    if (_manualOverride != null) {
      return _manualOverride!;
    }

    try {
      final bool? isEnabled =
          await _channel.invokeMethod<bool>('isLocationServiceEnabled');
      if (isEnabled != null) {
        return isEnabled;
      }
    } catch (_) {
      // If MethodChannel isn't compiled into the active running APK yet
      // (or on unsupported platform), default to false so that clicking
      // "Use my current location" opens the Location Permission screen.
      return false;
    }

    return false;
  }

  /// Override status manually for debugging or unit testing
  static void setManualOverride(bool? override) {
    _manualOverride = override;
  }

  /// Reset manual override
  static void reset() {
    _manualOverride = null;
  }
}
