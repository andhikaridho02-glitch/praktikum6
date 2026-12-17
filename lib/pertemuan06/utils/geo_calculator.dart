import 'dart:math';

/// Helper utilitas untuk kalkulasi koordinat geografis.
/// Dirancang sebagai modul logika murni (Pure Logic) yang ideal untuk Unit Test.
class GeoCalculator {
  /// Radius bumi dalam meter
  static const double earthRadiusMeters = 6371000.0;

  /// Menghitung jarak antara dua titik koordinat (Latitude & Longitude)
  /// Menggunakan rumus Haversine (menghasilkan jarak dalam meter).
  static double calculateDistance({
    required double lat1,
    required double lon1,
    required double lat2,
    required double lon2,
  }) {
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);

    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadiusMeters * c;
  }

  /// Mengonversi derajat ke radian
  static double _toRadians(double degree) {
    return degree * (pi / 180.0);
  }

  /// Format teks koordinat yang mudah dibaca (DMS/Readable string)
  static String formatCoordinate(double lat, double lon) {
    final latDir = lat >= 0 ? 'N' : 'S';
    final lonDir = lon >= 0 ? 'E' : 'W';
    return '${lat.abs().toStringAsFixed(4)}° $latDir, ${lon.abs().toStringAsFixed(4)}° $lonDir';
  }

  /// Format jarak dalam meter atau kilometer
  static String formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.toStringAsFixed(0)} m';
    } else {
      final km = meters / 1000.0;
      return '${km.toStringAsFixed(2)} km';
    }
  }

  /// Menilai akurasi GPS (High, Medium, Low)
  static String evaluateAccuracy(double accuracyMeters) {
    if (accuracyMeters <= 10) {
      return 'Sangat Akurat (Tinggi)';
    } else if (accuracyMeters <= 30) {
      return 'Cukup Akurat (Sedang)';
    } else {
      return 'Kurang Akurat (Rendah)';
    }
  }
}
