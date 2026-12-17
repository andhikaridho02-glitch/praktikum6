import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pemrograman_mobile_lanjut/pertemuan06/utils/geo_calculator.dart';

void main() {
  group('Unit Test: GeoCalculator', () {
    test('1. Menghitung jarak Monas ke Bundaran HI (~2.2 km)', () {
      // Koordinat Monas
      const monasLat = -6.175392;
      const monasLon = 106.827153;

      // Koordinat Bundaran HI
      const hiLat = -6.1950;
      const hiLon = 106.8230;

      final distanceMeters = GeoCalculator.calculateDistance(
        lat1: monasLat,
        lon1: monasLon,
        lat2: hiLat,
        lon2: hiLon,
      );

      // Jarak seharusnya sekitar 2100 - 2300 meter
      expect(distanceMeters, greaterThan(2000));
      expect(distanceMeters, lessThan(2500));
    });

    test('2. Menghitung jarak dua titik yang sama menghasilkan 0 meter', () {
      final distance = GeoCalculator.calculateDistance(
        lat1: -6.2000,
        lon1: 106.8000,
        lat2: -6.2000,
        lon2: 106.8000,
      );

      expect(distance, closeTo(0.0, 0.001));
    });

    test('3. Format koordinat ke teks DMS (N/S, E/W)', () {
      final textJakarta = GeoCalculator.formatCoordinate(-6.2088, 106.8456);
      expect(textJakarta, contains('S'));
      expect(textJakarta, contains('E'));

      final textTokyo = GeoCalculator.formatCoordinate(35.6762, 139.6503);
      expect(textTokyo, contains('N'));
      expect(textTokyo, contains('E'));
    });

    test('4. Format jarak dalam meter (< 1000m) dan kilometer (>= 1000m)', () {
      expect(GeoCalculator.formatDistance(450), equals('450 m'));
      expect(GeoCalculator.formatDistance(2500), equals('2.50 km'));
      expect(GeoCalculator.formatDistance(10000), equals('10.00 km'));
    });

    test('5. Evaluasi akurasi radius GPS', () {
      expect(
        GeoCalculator.evaluateAccuracy(5.0),
        equals('Sangat Akurat (Tinggi)'),
      );
      expect(
        GeoCalculator.evaluateAccuracy(15.0),
        equals('Cukup Akurat (Sedang)'),
      );
      expect(
        GeoCalculator.evaluateAccuracy(50.0),
        equals('Kurang Akurat (Rendah)'),
      );
    });
  });
}
