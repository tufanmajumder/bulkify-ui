class CoordinateValidator {
  /// Validates Latitude (-90.0 to 90.0)
  static String? validateLatitude(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Latitude is required';
    }
    final lat = double.tryParse(value.trim());
    if (lat == null) {
      return 'Enter a valid decimal number';
    }
    if (lat < -90.0 || lat > 90.0) {
      return 'Latitude must be between -90 and 90';
    }
    return null; // Valid
  }

  /// Validates Longitude (-180.0 to 180.0)
  static String? validateLongitude(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Longitude is required';
    }
    final lng = double.tryParse(value.trim());
    if (lng == null) {
      return 'Enter a valid decimal number';
    }
    if (lng < -180.0 || lng > 180.0) {
      return 'Longitude must be between -180 and 180';
    }
    return null; // Valid
  }
}
