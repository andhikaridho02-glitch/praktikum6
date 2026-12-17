import 'package:geolocator/geolocator.dart';
import '../utils/geo_calculator.dart';

/// Service untuk menangani Geolocation (GPS Perangkat).
class LocationService {
  /// Titik acuan kampus / lokasi referensi (Contoh: Monumen Nasional, Jakarta)
  static const double referenceLat = -6.175392;
  static const double referenceLon = 106.827153;
  static const String referenceName = "Monumen Nasional (Monas), Jakarta";

  /// Memeriksa apakah layanan GPS / Location Service aktif di perangkat
  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  /// Memeriksa dan meminta izin lokasi secara berurutan
  Future<LocationPermission> handlePermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception(
        'Layanan GPS (Location Service) di perangkat sedang nonaktif.',
      );
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Izin akses lokasi ditolak oleh pengguna.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Izin lokasi ditolak permanen. Buka pengaturan untuk mengizinkan.',
      );
    }

    return permission;
  }

  /// Mengambil koordinat GPS pengguna saat ini
  Future<Position> getCurrentLocation() async {
    await handlePermission();
    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 10),
      ),
    );
  }

  /// Menghitung jarak dari posisi pengguna ke titik referensi
  double calculateDistanceToReference(Position userPosition) {
    return GeoCalculator.calculateDistance(
      lat1: userPosition.latitude,
      lon1: userPosition.longitude,
      lat2: referenceLat,
      lon2: referenceLon,
    );
  }

  /// Membuka pengaturan lokasi perangkat
  Future<bool> openLocationSettings() async {
    return await Geolocator.openLocationSettings();
  }
}
