import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_pemrograman_mobile_lanjut/pertemuan06/services/permission_service.dart';

void main() {
  group('Unit Test: PermissionService Helper', () {
    test('1. Validasi konversi label status izin', () {
      expect(
        PermissionService.getStatusLabel(PermissionStatus.granted),
        contains('Diizinkan'),
      );
      expect(
        PermissionService.getStatusLabel(PermissionStatus.denied),
        contains('Ditolak'),
      );
      expect(
        PermissionService.getStatusLabel(PermissionStatus.permanentlyDenied),
        contains('Permanen'),
      );
    });

    test('2. Pemeriksaan kondisi isGranted', () {
      expect(PermissionService.isGranted(PermissionStatus.granted), isTrue);
      expect(PermissionService.isGranted(PermissionStatus.limited), isTrue);
      expect(PermissionService.isGranted(PermissionStatus.denied), isFalse);
      expect(
        PermissionService.isGranted(PermissionStatus.permanentlyDenied),
        isFalse,
      );
    });
  });
}
