import 'package:cloud_firestore/cloud_firestore.dart';

class GeocodingService {
  /// Simulates geocoding an address by converting it to a GeoPoint
  /// deterministically so that different addresses yield different map markers
  /// in the Gujarat area for visual demonstration.
  static Future<GeoPoint> geocodeAddress(String address) async {
    // Simulate network latency
    await Future.delayed(const Duration(milliseconds: 500));

    if (address.trim().isEmpty) {
      return const GeoPoint(22.3072, 70.8022); // Default to Rajkot, Gujarat
    }

    // Generate deterministic coordinate offset from the address hash
    final int hash = address.toLowerCase().trim().hashCode.abs();
    
    // Spread the locations slightly within a radius around Rajkot (22.3072, 70.8022)
    final double latOffset = ((hash % 200) - 100) / 2000.0; // -0.05 to +0.05 degrees
    final double lngOffset = (((hash ~/ 200) % 200) - 100) / 2000.0; // -0.05 to +0.05 degrees

    final double lat = 22.3072 + latOffset;
    final double lng = 70.8022 + lngOffset;

    return GeoPoint(lat, lng);
  }
}
