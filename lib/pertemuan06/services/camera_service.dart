import 'package:image_picker/image_picker.dart';

/// Service untuk menangani akses perangkat keras Kamera dan Galeri.
class CameraService {
  final ImagePicker _picker;

  CameraService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  /// Mengambil foto langsung menggunakan Kamera perangkat keras
  Future<XFile?> takePhoto() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      return photo;
    } catch (e) {
      throw Exception('Gagal mengakses kamera: $e');
    }
  }

  /// Memilih foto dari Galeri / Penyimpanan perangkat
  Future<XFile?> pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      return image;
    } catch (e) {
      throw Exception('Gagal memilih gambar dari galeri: $e');
    }
  }
}
