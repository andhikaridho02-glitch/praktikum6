import 'package:permission_handler/permission_handler.dart';

/// Service untuk mengelola Runtime Permissions.
class PermissionService {
  /// Memeriksa status izin saat ini
  Future<PermissionStatus> checkStatus(Permission permission) async {
    return await permission.status;
  }

  /// Meminta izin secara runtime kepada pengguna
  Future<PermissionStatus> requestPermission(Permission permission) async {
    return await permission.request();
  }

  /// Membuka halaman pengaturan aplikasi jika izin ditolak secara permanen
  Future<bool> openSettings() async {
    return await openAppSettings();
  }

  /// Mengonversi status izin ke label bahasa Indonesia yang ramah pengguna
  static String getStatusLabel(PermissionStatus status) {
    switch (status) {
      case PermissionStatus.granted:
        return 'Diizinkan (Granted)';
      case PermissionStatus.denied:
        return 'Ditolak (Denied)';
      case PermissionStatus.permanentlyDenied:
        return 'Ditolak Permanen (Settings)';
      case PermissionStatus.restricted:
        return 'Dibatasi Sistem (Restricted)';
      case PermissionStatus.limited:
        return 'Terbatas (Limited)';
      case PermissionStatus.provisional:
        return 'Sementara (Provisional)';
    }
  }

  /// Menentukan apakah izin telah aktif / diberikan
  static bool isGranted(PermissionStatus status) {
    return status == PermissionStatus.granted ||
        status == PermissionStatus.limited;
  }
}
