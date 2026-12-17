# MODUL PRAKTIKUM: PERTEMUAN 06
## Testing & Integrasi Fitur Perangkat Keras (Hardware Features)
**Mata Kuliah:** Pemrograman Mobile Lanjut  
**Platform:** Flutter / Dart (Android & iOS)  

---

## DAFTAR ISI
1. [Tujuan Pembelajaran](#1-tujuan-pembelajaran)
2. [BAB I: Landasan Teori & Konsep Pendukung](#2-bab-i-landasan-teori-konsep-pendukung)
   - [1.1 Pengenalan Akses Hardware & Platform Channels](#11-pengenalan-akses-hardware-platform-channels)
   - [1.2 Mekanisme Runtime Permissions (Android 6.0+ & Android 13+)](#12-mekanisme-runtime-permissions-android-60-android-13)
   - [1.3 Akses Kamera & Galeri Gambar (image_picker)](#13-akses-kamera-galeri-gambar-image_picker)
   - [1.4 Geolocation, Satelit GPS, & Formula Haversine](#14-geolocation-satelit-gps-formula-haversine)
   - [1.5 Sensor Inersia: Akselerometer & Giroskop (sensors_plus)](#15-sensor-inersia-akselerometer-giroskop-sensors_plus)
   - [1.6 Metodologi Pengujian: Unit Test & Widget Test](#16-metodologi-pengujian-unit-test-widget-test)
3. [BAB II: Struktur Proyek & Persiapan Lingkungan](#3-bab-ii-struktur-proyek-persiapan-lingkungan)
   - [2.1 Konfigurasi Dependensi (pubspec.yaml)](#21-konfigurasi-dependensi-pubspecyaml)
   - [2.2 Konfigurasi Izin Native Android (AndroidManifest.xml)](#22-konfigurasi-izin-native-android-androidmanifestxml)
   - [2.3 Konfigurasi Izin Native iOS (Info.plist)](#23-konfigurasi-izin-native-ios-infoplist)
   - [2.4 Struktur Direktori & Hirarki Berkas](#24-struktur-direktori-hirarki-berkas)
   - [2.5 Urutan & Pohon Ketergantungan Pembuatan Berkas](#25-urutan-pohon-ketergantungan-pembuatan-berkas)
4. [BAB III: Langkah Pembuatan Program & Kode Lengkap](#4-bab-iii-langkah-pembuatan-program-kode-lengkap)
   - [3.1 Modul Utilitas Logika: utils/geo_calculator.dart](#31-modul-utilitas-logika-utilsgeo_calculatordart)
   - [3.2 Layanan Perangkat Keras (Services Layer)](#32-layanan-perangkat-keras-services-layer)
     - [3.2.1 services/permission_service.dart](#321-servicespermission_servicedart)
     - [3.2.2 services/camera_service.dart](#322-servicescamera_servicedart)
     - [3.2.3 services/location_service.dart](#323-serviceslocation_servicedart)
     - [3.2.4 services/sensor_service.dart](#324-servicessensor_servicedart)
   - [3.3 Halaman Antarmuka Pengguna (Pages Layer)](#33-halaman-antarmuka-pengguna-pages-layer)
     - [3.3.1 pages/home_page.dart (Dashboard Navigasi Utama)](#331-pageshome_pagedart-dashboard-navigasi-utama)
     - [3.3.2 pages/permission_page.dart (Demo Runtime Permissions)](#332-pagespermission_pagedart-demo-runtime-permissions)
     - [3.3.3 pages/camera_page.dart (Demo Kamera & Galeri Foto)](#333-pagescamera_pagedart-demo-kamera-galeri-foto)
     - [3.3.4 pages/location_page.dart (Demo Geolocation GPS & Jarak)](#334-pageslocation_pagedart-demo-geolocation-gps-jarak)
     - [3.3.5 pages/sensor_page.dart (Demo Sensor & Animasi Waterpas)](#335-pagessensor_pagedart-demo-sensor-animasi-waterpas)
   - [3.4 Titik Masuk Utama: main.dart](#34-titik-masuk-utama-maindart)
   - [3.5 Berkas Pengujian Otomatis (Automated Testing Layer)](#35-berkas-pengujian-otomatis-automated-testing-layer)
     - [3.5.1 test/pertemuan_06/unit_test/geo_calculator_test.dart](#351-testpertemuan_06unit_testgeo_calculator_testdart)
     - [3.5.2 test/pertemuan_06/unit_test/permission_service_test.dart](#352-testpertemuan_06unit_testpermission_service_testdart)
     - [3.5.3 test/pertemuan_06/widget_test/home_page_test.dart](#353-testpertemuan_06widget_testhome_page_testdart)
5. [BAB IV: Penjelasan Alur Kerja Komponen & Arsitektur](#5-bab-iv-penjelasan-alur-kerja-komponen-arsitektur)
   - [4.1 Alur Runtime Permission Lifecycle](#41-alur-runtime-permission-lifecycle)
   - [4.2 Alur Pemrosesan Berkas Gambar (Image Capture & File Stream)](#42-alur-pemrosesan-berkas-gambar-image-capture-file-stream)
   - [4.3 Alur Geolocation & Algoritma Haversine](#43-alur-geolocation-algoritma-haversine)
   - [4.4 Alur Event Stream Sensor & Fisika Waterpas (Spirit Level)](#44-alur-event-stream-sensor-fisika-waterpas-spirit-level)
6. [BAB V: Panduan Pengujian & Menjalankan Program](#6-bab-v-panduan-pengujian-menjalankan-program)
   - [5.1 Menjalankan Automated Test (Unit & Widget Test)](#51-menjalankan-automated-test-unit-widget-test)
   - [5.2 Menjalankan Aplikasi di Emulator atau Perangkat Fisik](#52-menjalankan-aplikasi-di-emulator-atau-perangkat-fisik)
   - [5.3 Tips Pengujian Fitur Hardware di Emulator Android](#53-tips-pengujian-fitur-hardware-di-emulator-android)
7. [BAB VI: Tugas & Latihan Mandiri](#7-bab-vi-tugas-latihan-mandiri)
8. [BAB VII: Kesimpulan & Rangkuman](#8-bab-vii-kesimpulan-rangkuman)

---

## 1. Tujuan Pembelajaran

Setelah menyelesaikan modul praktikum ini, mahasiswa diharapkan mampu:
1. **Memahami & Mengimplementasikan Runtime Permissions**: Mengelola alur permintaan izin dinamis kepada pengguna sistem operasi sesuai standar Android & iOS modern.
2. **Mengintegrasikan Fitur Kamera & Galeri Berkas**: Mengakses modul kamera fisik dan media galeri, mengambil berkas sementara (*cached file*), serta menampilkan informasi metadatanya.
3. **Membaca Satelit Geolocation (GPS) & Menghitung Jarak**: Mengambil koordinat lintang (*latitude*), bujur (*longitude*), dan akurasi GPS, serta menghitung jarak garis lurus bumi menggunakan **Formula Haversine**.
4. **Memanfaatkan Sensor Inersia (Akselerometer & Giroskop)**: Menangkap *real-time stream* percepatan dan kecepatan sudut untuk memetakan orientasi fisik perangkat menjadi visualisasi interaktif alat ukur kerataan tanah (**Waterpas / Spirit Level**).
5. **Menyusun Pengujian Otomatis (Unit Test & Widget Test)**: Mengembangkan kode pengujian logika murni dan hierarki pohon widget (*Widget Tree*) dengan kerangka kerja `flutter_test`.

---

## 2. BAB I: Landasan Teori & Konsep Pendukung

### 1.1 Pengenalan Akses Hardware & Platform Channels
Flutter berjalan di atas mesin virtual (*Flutter Engine*) yang berbasis C++. Kode bisnis yang ditulis dalam Dart tidak dapat secara langsung menyentuh pin perangkat keras kamera, chip antena GPS, atau sensor fisik. 

Untuk berkomunikasi dengan subsistem perangkat keras, Flutter menggunakan mekanisme **Platform Channels** (berupa *MethodChannel* dan *EventChannel*):
- Pesan dari kode Dart dikirim melalui perantara serialisasi biner ke kode native platform (Kotlin/Java pada Android, Swift/Objective-C pada iOS).
- Driver native berinteraksi dengan API sistem operasi untuk menyalakan sensor atau kamera, kemudian mengembalikan hasil tangkapan kembali ke kode Dart.

Pustaka-pustaka resmi seperti `image_picker`, `geolocator`, `sensors_plus`, dan `permission_handler` telah mengemas Platform Channels tersebut ke dalam API berbasis Dart `Future` dan `Stream` yang bersih dan mudah dipanggil.

---

### 1.2 Mekanisme Runtime Permissions (Android 6.0+ & Android 13+)
Pada era awal sistem operasi mobile, aplikasi meminta seluruh hak akses saat pengguna menginstal aplikasi dari toko aplikasi (*Install-time permissions*). Hal ini menimbulkan kerentanan keamanan dan pelanggaran privasi.

Mulai Android 6.0 (API Level 23 / Marshmallow) dan iOS:
1. Izin berbahaya (*Dangerous Permissions* seperti kamera, mikrofon, dan lokasi) **wajib diminta secara runtime** ketika fitur tersebut akan dipakai.
2. Pengguna memiliki hak penuh untuk memilih:
   - **Allow while using the app**: Izin hanya aktif saat aplikasi berada di latar depan (*foreground*).
   - **Only this time**: Izin berlaku satu kali sesi saja.
   - **Don't allow (Denied)**: Izin ditolak.
3. Jika pengguna menolak izin dua kali atau memilih opsi *"Don't ask again"*, status izin berubah menjadi **Permanently Denied**. Pada kondisi ini, sistem operasi memblokir dialog izin pop-up berikutnya. Aplikasi wajib mendeteksi kondisi ini dan mengarahkan pengguna membuka menu Pengaturan Aplikasi (*App Settings*) secara manual.
4. Pada Android 13 (API Level 33+), izin akses penyimpanan umum (`READ_EXTERNAL_STORAGE`) digantikan dengan izin berbasis jenis media yang lebih granular, yaitu `READ_MEDIA_IMAGES` dan `READ_MEDIA_VIDEO`.

---

### 1.3 Akses Kamera & Galeri Gambar (image_picker)
Paket `image_picker` merupakan paket resmi dari tim Flutter (*flutter.dev*) yang menyediakan abstraksi sederhana untuk:
- Membuka aplikasi kamera bawaan perangkat untuk mengambil foto (`ImageSource.camera`).
- Membuka album foto perangkat untuk memilih gambar yang sudah ada (`ImageSource.gallery`).

Hasil pengambilan gambar dikembalikan sebagai objek `XFile` (Cross-Platform File Abstraction). Objek ini menyimpan *path* absolut berkas sementara (*temporary cache*) di dalam media penyimpanan lokal aplikasi, yang kemudian dapat dirender ke antarmuka menggunakan widget `Image.file(File(path))` pada platform mobile atau `Image.network(path)` pada platform web.

---

### 1.4 Geolocation, Satelit GPS, & Formula Haversine
Fitur lokasi pada perangkat mobile bekerja dengan menggabungkan sinyal satelit GNSS (GPS, GLONASS, Galileo), cell tower seluler, dan jaringan Wi-Fi untuk menentukan posisi koordinat bumi:
- **Latitude (Lintang)**: Sudut antara titik koordinat dengan garis khatulistiwa bumi (berkisar antara $-90^\circ$ di Kutub Selatan hingga $+90^\circ$ di Kutub Utara).
- **Longitude (Bujur)**: Sudut timur/barat dari garis meridian utama Greenwich (berkisar antara $-180^\circ$ hingga $+180^\circ$).
- **Accuracy (Radius Ketelitian)**: Nilai toleransi ketepatan posisi dalam satuan meter pada tingkat kepercayaan $68\%$ (1 standar deviasi).

#### Formula Haversine
Untuk menghitung jarak terpendek lingkaran besar (*great-circle distance*) antara dua titik koordinat $(\text{lat}_1, \text{lon}_1)$ dan $(\text{lat}_2, \text{lon}_2)$ pada permukaan bola dengan radius bumi $R = 6.371.000\text{ meter}$, digunakan persamaan matematis:

$$\Delta\text{lat} = \text{rad}(\text{lat}_2 - \text{lat}_1)$$

$$\Delta\text{lon} = \text{rad}(\text{lon}_2 - \text{lon}_1)$$

$$a = \sin^2\left(\frac{\Delta\text{lat}}{2}\right) + \cos(\text{rad}(\text{lat}_1)) \cdot \cos(\text{rad}(\text{lat}_2)) \cdot \sin^2\left(\frac{\Delta\text{lon}}{2}\right)$$

$$c = 2 \cdot \text{atan2}\left(\sqrt{a}, \sqrt{1 - a}\right)$$

$$d = R \cdot c$$

Di mana:
- $\text{rad}(\theta) = \theta \times \frac{\pi}{180}$ adalah fungsi konversi derajat sudut ke radian.
- $d$ adalah jarak dalam satuan meter.

---

### 1.5 Sensor Inersia: Akselerometer & Giroskop (sensors_plus)
Ponsel pintar modern dilengkapi dengan unit sensor gerak *Micro-Electro-Mechanical Systems* (MEMS):

1. **Akselerometer (Accelerometer)**:
   - Mengukur percepatan linear yang dialami perangkat sepanjang tiga sumbu spasial ($X, Y, Z$) dalam satuan meter per detik kuadrat ($\text{m/s}^2$).
   - Sensor ini mencakup percepatan gravitasi bumi ($g \approx 9.81\text{ m/s}^2$).
   - **Sumbu X**: Bernilai positif jika perangkat dimiringkan ke kiri, dan negatif jika ke kanan.
   - **Sumbu Y**: Bernilai positif jika perangkat tegak vertikal (*portrait* menghadap ke atas), dan negatif jika terbalik.
   - **Sumbu Z**: Bernilai $+9.8\text{ m/s}^2$ saat perangkat diletakkan datar di atas meja menghadap ke langit.
   
2. **Giroskop (Gyroscope)**:
   - Mengukur laju rotasi perangkat (kecepatan sudut) di sekeliling ketiga sumbu fisik dalam satuan radian per detik ($\text{rad/s}$).
   - Digunakan untuk mendeteksi putaran: *Pitch* (sumbu X), *Roll* (sumbu Y), dan *Yaw* (sumbu Z).

---

### 1.6 Metodologi Pengujian: Unit Test & Widget Test
Pengujian perangkat lunak otomatis (*Automated Testing*) merupakan pilar utama penjaminan mutu aplikasi:

```
          / \
         /   \         End-to-End / Integration Tests (Lambat, kompleks)
        /-----\
       /       \       Widget Tests (Menguji rendering pohon komponen UI)
      /---------\
     /           \     Unit Tests (Sangat cepat, menguji fungsi/logika murni)
    /-------------\
```

1. **Unit Test**:
   - Menguji unit kode terkecil (fungsi, method, atau kelas) dalam isolasi penuh.
   - Tidak memerlukan rendering grafis atau siklus hidup widget Flutter.
   - Sangat cepat (dieksekusi dalam hitungan milidetik).
   - Contoh pada modul ini: Pengujian akurasi perhitungan `GeoCalculator` dan format label status `PermissionService`.

2. **Widget Test**:
   - Menguji satu komponen antarmuka atau satu layar aplikasi secara terisolasi tanpa membutuhkan perangkat fisik atau emulator sungguhan.
   - Menggunakan objek `WidgetTester` untuk memicu proses *render*, *tap*, *scroll*, dan verifikasi penemuan widget (*finder*) pada pohon widget (*widget tree*).
   - Contoh pada modul ini: Memverifikasi keberadaan tombol menu navigasi dan memastikan dialog pop-up muncul saat kartu menu ditekan.

---

## 3. BAB II: Struktur Proyek & Persiapan Lingkungan

### 2.1 Konfigurasi Dependensi (`pubspec.yaml`)
Pastikan pustaka-pustaka berikut telah terdaftar pada bagian `dependencies` dan `dev_dependencies` di berkas `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8

  # Manajemen Runtime Permissions
  permission_handler: ^13.0.2

  # Akses Kamera Fisik dan Galeri Foto
  image_picker: ^1.2.4

  # Akses Satelit Geolocation & GPS
  geolocator: ^14.1.2

  # Akses Sensor Inersia Akselerometer & Giroskop
  sensors_plus: ^7.1.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0
```

Jalankan perintah berikut di terminal untuk mengunduh paket:
```bash
flutter pub get
```

---

### 2.2 Konfigurasi Izin Native Android (AndroidManifest.xml)
Buka berkas `android/app/src/main/AndroidManifest.xml`, lalu tambahkan deklarasi hak akses berikut tepat di dalam tag `<manifest ...>` sebelum tag `<application>`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <!-- Izin Akses Perangkat Keras Kamera -->
    <uses-permission android:name="android.permission.CAMERA" />

    <!-- Izin Akses Geolocation / GPS -->
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />

    <!-- Izin Membaca Berkas Media Galeri (Android <= 12) -->
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" android:maxSdkVersion="32" />

    <!-- Izin Membaca Berkas Foto Khusus Android 13+ (API 33+) -->
    <uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />

    <application
        ...
```

---

### 2.3 Konfigurasi Izin Native iOS (Info.plist)
Jika aplikasi dijalankan pada sistem operasi iOS, tambahkan deskripsi alasan permintaan izin di dalam tag `<dict>` pada berkas `ios/Runner/Info.plist`:

```xml
<key>NSCameraUsageDescription</key>
<string>Aplikasi membutuhkan izin kamera untuk memotret gambar dokumentasi.</string>

<key>NSPhotoLibraryUsageDescription</key>
<string>Aplikasi membutuhkan izin galeri untuk memilih foto dokumentasi.</string>

<key>NSLocationWhenInUseUsageDescription</key>
<string>Aplikasi membutuhkan izin lokasi untuk membaca koordinat GPS perangkat Anda.</string>
```

---

### 2.4 Struktur Direktori & Hirarki Berkas
Struktur berkas kode program yang dibangun untuk modul praktikum ini tersusun secara modular:

```text
flutter_pemrograman_mobile_lanjut/
├── lib/
│   └── pertemuan06/
│       ├── main.dart                      # Titik masuk aplikasi modul 06
│       ├── pages/                         # Lapisan Antarmuka Pengguna (UI Layer)
│       │   ├── home_page.dart             # Dashboard menu navigasi
│       │   ├── permission_page.dart       # Layar demo Runtime Permissions
│       │   ├── camera_page.dart           # Layar demo akses Kamera & Galeri
│       │   ├── location_page.dart         # Layar demo Geolocation GPS & Jarak
│       │   └── sensor_page.dart           # Layar demo Sensor & Animasi Waterpas
│       ├── services/                      # Lapisan Layanan Hardware (Service Layer)
│       │   ├── camera_service.dart        # Abstraksi pemanggilan image_picker
│       │   ├── location_service.dart      # Abstraksi penanganan geolocator
│       │   ├── permission_service.dart    # Abstraksi permission_handler
│       │   └── sensor_service.dart        # Abstraksi stream sensors_plus
│       └── utils/                         # Lapisan Utilitas Matematika / Logika Murni
│           └── geo_calculator.dart        # Formula Haversine & Formatter
└── test/
    └── pertemuan_06/
        ├── unit_test/                     # Lapisan Pengujian Unit
        │   ├── geo_calculator_test.dart   # Uji matematis formula Haversine
        │   └── permission_service_test.dart# Uji logika helper permission
        └── widget_test/                   # Lapisan Pengujian Widget UI
            └── home_page_test.dart        # Uji rendering antarmuka HomePage
```

---

### 2.5 Urutan & Pohon Ketergantungan Pembuatan Berkas
Untuk menghindari kesalahan impor kode (*"Target of URI doesn't exist"*), susun dan ketik berkas dengan urutan sebagai berikut:

```
1. utils/geo_calculator.dart           (Mandiri, murni Dart)
                │
                ▼
2. services/*.dart                     (Kamera, Lokasi, Izin, Sensor)
                │
                ▼
3. pages/*.dart                        (PermissionPage, CameraPage, LocationPage, SensorPage)
                │
                ▼
4. pages/home_page.dart                (Dashboard yang menghubungkan semua halaman)
                │
                ▼
5. main.dart                           (Entry Point MaterialApp)
                │
                ▼
6. test/pertemuan_06/**/*.dart         (Automated Unit & Widget Tests)
```

---

## 4. BAB III: Langkah Pembuatan Program & Kode Lengkap

---

### 3.1 Modul Utilitas Logika: `utils/geo_calculator.dart`
Berkas ini bertindak sebagai modul logika murni (*Pure Logic Module*) yang tidak terikat dengan widget Flutter. Modul ini bertanggung jawab mengimplementasikan perhitungan matematis Formula Haversine, konversi sudut radian, formatting koordinat DMS, evaluasi akurasi, dan formatting jarak.

*Lokasi Berkas:* `lib/pertemuan06/utils/geo_calculator.dart`

```dart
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

    final a = sin(dLat / 2) * sin(dLat / 2) +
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
```

#### Penjelasan Mendalam Kode `geo_calculator.dart`:
1. **Konstanta `earthRadiusMeters`**: Menggunakan nilai standar $6.371.000\text{ meter}$ ($6.371\text{ km}$) sebagai radius kelengkungan rata-rata bumi.
2. **Method `calculateDistance`**:
   - Mengambil 4 parameter koordinat bertipe `double`: `lat1`, `lon1`, `lat2`, dan `lon2`.
   - Mengonversi selisih lintang (`dLat`) dan selisih bujur (`dLon`) ke satuan radian menggunakan fungsi pembantu private `_toRadians()`.
   - Menerapkan rumus kuadrat setengah tali busur lingkaran besar $a = \sin^2(\Delta\text{lat}/2) + \cos(\text{lat}_1)\cos(\text{lat}_2)\sin^2(\Delta\text{lon}/2)$.
   - Menghitung jarak angular $c = 2 \cdot \text{atan2}(\sqrt{a}, \sqrt{1-a})$.
   - Mengalikan jarak angular $c$ dengan radius bumi untuk mendapatkan jarak riil dalam satuan meter.
3. **Method `formatCoordinate`**: Menghasilkan representasi penulisan kardinal peta yang informatif, seperti `6.2088° S, 106.8456° E` berdasarkan tanda positif/negatif koordinat.
4. **Method `formatDistance`**: Melakukan percabangan dinamis; jika jarak di bawah $1000\text{ meter}$ ditampilkan dalam satuan meter (`m`), sedangkan jika $\ge 1000\text{ meter}$ dikonversi ke satuan kilometer (`km`) dengan dua desimal presisi.
5. **Method `evaluateAccuracy`**: Memberikan label kualitatif yang mudah dipahami pengguna berdasarkan radius ketidakpastian pembacaan satelit GPS ($\le 10\text{m}$ = Tinggi, $\le 30\text{m}$ = Sedang, $> 30\text{m}$ = Rendah).

---

### 3.2 Layanan Perangkat Keras (Services Layer)

Lapisan layanan (*Service Layer*) memisahkan logika pemanggilan pustaka perangkat keras dari kode tampilan antarmuka (UI). Hal ini menjaga kode UI tetap ringkas dan mematuhi prinsip *Separation of Concerns*.

#### 3.2.1 `services/permission_service.dart`
Layanan ini mengelola permintaan dan pengecekan izin aplikasi secara dinamis.

*Lokasi Berkas:* `lib/pertemuan06/services/permission_service.dart`

```dart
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
    return status == PermissionStatus.granted || status == PermissionStatus.limited;
  }
}
```

#### Penjelasan Mendalam Kode `permission_service.dart`:
1. **`checkStatus(Permission permission)`**: Memanggil properti `.status` asinkron untuk mengetahui apakah izin saat ini berstatus `granted`, `denied`, atau lainnya tanpa memunculkan dialog pop-up ke layar.
2. **`requestPermission(Permission permission)`**: Memicu dialog perizinan native sistem operasi Android/iOS. Mengembalikan status baru yang dipilih oleh pengguna.
3. **`openSettings()`**: Memanggil fungsi `openAppSettings()` dari paket `permission_handler` untuk mengalihkan pengguna secara langsung ke halaman konfigurasi izin aplikasi pada pengaturan sistem operasi.
4. **`getStatusLabel(PermissionStatus status)`**: Method statis murni yang mengonversi kode enum `PermissionStatus` ke dalam string teks bahasa Indonesia yang mudah dimengerti mahasiswa.
5. **`isGranted(PermissionStatus status)`**: Helper statis yang memeriksa apakah suatu izin dianggap aktif (mencakup status `granted` dan `limited` yang umum pada iOS).

---

#### 3.2.2 `services/camera_service.dart`
Layanan ini mengenkapsulasi paket `image_picker` untuk memotret gambar baru atau memilih berkas foto yang tersimpan di memori perangkat.

*Lokasi Berkas:* `lib/pertemuan06/services/camera_service.dart`

```dart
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
```

#### Penjelasan Mendalam Kode `camera_service.dart`:
1. **Dependency Injection pada Konstruktor**: Konstruktor menerima parameter opsional `{ImagePicker? picker}`. Pola ini memudahkan pengujian unit (*mocking*) pada fase pengujian otomatis tanpa mengaitkan ke objek native fisik.
2. **Konfigurasi Kompresi & Resolusi**:
   - `maxWidth: 1920` dan `maxHeight: 1080`: Membatasi ukuran resolusi citra maksimal Full HD agar berkas foto tidak menghabiskan kapasitas RAM perangkat.
   - `imageQuality: 85`: Melakukan kompresi lossy JPEG pada tingkat kualitas $85\%$ untuk efisiensi penyimpanan dan transmisi jaringan.
3. **`takePhoto()`**: Menjalankan kamera native menggunakan `ImageSource.camera`. Jika pengguna membatalkan proses pemotretan, method mengembalikan nilai `null`.
4. **`pickImageFromGallery()`**: Membuka antarmuka pemilihan dokumen/foto perangkat menggunakan `ImageSource.gallery`.
5. **Penanganan Kesalahan (*Error Handling*)**: Setiap blok dibungkus dalam `try-catch` dan melempar pesan kesalahan yang deskriptif jika terjadi penolakan izin atau kegagalan driver kamera.

---

#### 3.2.3 `services/location_service.dart`
Layanan ini menangani komunikasi dengan modul GPS perangkat melalui pustaka `geolocator`.

*Lokasi Berkas:* `lib/pertemuan06/services/location_service.dart`

```dart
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
      throw Exception('Layanan GPS (Location Service) di perangkat sedang nonaktif.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Izin akses lokasi ditolak oleh pengguna.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Izin lokasi ditolak permanen. Buka pengaturan untuk mengizinkan.');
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
```

#### Penjelasan Mendalam Kode `location_service.dart`:
1. **Titik Acuan Referensi (`referenceLat`, `referenceLon`, `referenceName`)**: Menyimpan koordinat statis (dalam contoh ini adalah Monumen Nasional, Jakarta: $-6.175392^\circ, 106.827153^\circ$) sebagai pembanding untuk demonstrasi kalkulasi jarak garis lurus.
2. **`isLocationServiceEnabled()`**: Memeriksa apakah switch GPS utama pada bar notifikasi perangkat dalam keadaan hidup.
3. **`handlePermission()`**: Mengimplementasikan prosedur verifikasi izin standar `geolocator`:
   - Mengecek ketersediaan switch hardware GPS (`isLocationServiceEnabled`).
   - Mengecek izin aplikasi (`checkPermission`).
   - Menampilkan pop-up izin jika status masih ditolak (`requestPermission`).
   - Melempar eksepsi terstruktur jika izin ditolak biasa atau ditolak secara permanen (`deniedForever`).
4. **`getCurrentLocation()`**: Mengambil posisi terkini (`Position`) menggunakan akurasi tinggi (`LocationAccuracy.high`) dengan batas waktu tunggu (*timeout*) maksimal 10 detik.
5. **`calculateDistanceToReference(Position userPosition)`**: Menghubungkan posisi pengguna yang didapat dari modul GPS ke formula Haversine di `GeoCalculator`.

---

#### 3.2.4 `services/sensor_service.dart`
Layanan ini menyediakan antarmuka aliran data (*Reactive Streams*) untuk sensor inersia perangkat.

*Lokasi Berkas:* `lib/pertemuan06/services/sensor_service.dart`

```dart
import 'package:sensors_plus/sensors_plus.dart';

/// Service untuk menangani sensor hardware (Akselerometer & Giroskop).
class SensorService {
  /// Stream data akselerometer termasuk gravitasi bumi (m/s²)
  Stream<AccelerometerEvent> get accelerometerEvents {
    return SensorsPlatform.instance.accelerometerEventStream();
  }

  /// Stream data akselerometer pengguna tanpa komponen gravitasi
  Stream<UserAccelerometerEvent> get userAccelerometerEvents {
    return SensorsPlatform.instance.userAccelerometerEventStream();
  }

  /// Stream data giroskop (kecepatan sudut rotasi rad/s)
  Stream<GyroscopeEvent> get gyroscopeEvents {
    return SensorsPlatform.instance.gyroscopeEventStream();
  }
}
```

#### Penjelasan Mendalam Kode `sensor_service.dart`:
1. **Pola Getter Stream**: Menyediakan aliran data berkelanjutan (*Continuous Stream*) secara langsung melalui singleton `SensorsPlatform.instance`.
2. **`accelerometerEvents`**: Mengalirkan objek `AccelerometerEvent` yang memuat koordinat $(x, y, z)$ beserta gaya gravitasi bumi ($9.8\text{ m/s}^2$). Sangat ideal untuk mendeteksi arah kemiringan fisik ponsel.
3. **`userAccelerometerEvents`**: Mengalirkan objek percepatan murni yang diakibatkan oleh gerakan tangan pengguna setelah nilai gaya gravitasi dieliminasi oleh filter internal sistem operasi.
4. **`gyroscopeEvents`**: Mengalirkan objek `GyroscopeEvent` yang memuat kecepatan sudut rotasi perangkat di sekitar sumbu fisik dalam satuan radian per detik.

---

### 3.3 Halaman Antarmuka Pengguna (Pages Layer)

---

#### 3.3.1 `pages/home_page.dart` (Dashboard Navigasi Utama)
Halaman ini menyajikan antarmuka beranda dengan kartu-kartu menu modern yang mengarahkan pengguna ke setiap modul praktikum hardware dan pengujian.

*Lokasi Berkas:* `lib/pertemuan06/pages/home_page.dart`

```dart
import 'package:flutter/material.dart';
import 'permission_page.dart';
import 'camera_page.dart';
import 'location_page.dart';
import 'sensor_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pertemuan 06: Hardware & Testing'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Banner Pengantar
          Card(
            elevation: 0,
            color: Colors.indigo.shade50,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Colors.indigo.shade100),
            ),
            child: const Padding(
              padding: EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.developer_board, color: Colors.indigo, size: 28),
                      SizedBox(width: 10),
                      Text(
                        'Integrasi Fitur Perangkat Keras',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Modul ini mendemonstrasikan akses perangkat keras (Hardware Features), manajemen izin runtime (Permissions), serta pengujian otomatis (Unit & Widget Test).',
                    style: TextStyle(fontSize: 13, color: Colors.black87),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          const Text(
            'PILIH MODUL PRAKTIKUM:',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 12),

          // Menu 1: Runtime Permissions
          _buildFeatureCard(
            context,
            icon: Icons.security,
            iconColor: Colors.deepPurple,
            title: '1. Runtime Permissions',
            subtitle: 'Pemeriksaan status izin, dialog permintaan izin runtime, dan akses ke Pengaturan Aplikasi.',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PermissionPage()),
              );
            },
          ),
          const SizedBox(height: 12),

          // Menu 2: Akses Kamera & Galeri
          _buildFeatureCard(
            context,
            icon: Icons.camera_alt,
            iconColor: Colors.blue,
            title: '2. Akses Kamera & Galeri',
            subtitle: 'Mengambil foto dari kamera fisik, memilih gambar dari galeri, dan menampilkan detail berkas.',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CameraPage()),
              );
            },
          ),
          const SizedBox(height: 12),

          // Menu 3: Geolocation (GPS)
          _buildFeatureCard(
            context,
            icon: Icons.location_on,
            iconColor: Colors.red,
            title: '3. Geolocation (GPS)',
            subtitle: 'Membaca titik koordinat satelit GPS, radius akurasi, dan menghitung jarak geografis.',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LocationPage()),
              );
            },
          ),
          const SizedBox(height: 12),

          // Menu 4: Sensor Perangkat
          _buildFeatureCard(
            context,
            icon: Icons.screen_rotation,
            iconColor: Colors.teal,
            title: '4. Sensor Akselerometer & Giroskop',
            subtitle: 'Stream sensor orientasi fisik dan visualisasi animasi waterpas (spirit level).',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SensorPage()),
              );
            },
          ),
          const SizedBox(height: 16),

          // Menu 5: Unit & Widget Test Info
          Card(
            elevation: 1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: const CircleAvatar(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                child: Icon(Icons.rule),
              ),
              title: const Text(
                '5. Unit & Widget Testing',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text(
                'Pengujian otomatis logika & komponen UI. Klik untuk info pengujian.',
                style: TextStyle(fontSize: 12),
              ),
              trailing: const Icon(Icons.info_outline, color: Colors.green),
              onTap: () => _showTestingDialog(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: iconColor.withValues(alpha: 0.15),
                child: Icon(icon, color: iconColor, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.black38),
            ],
          ),
        ),
      ),
    );
  }

  void _showTestingDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text('Unit & Widget Test'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Modul ini dilengkapi dengan berkas pengujian otomatis:',
              style: TextStyle(fontSize: 13),
            ),
            SizedBox(height: 8),
            Text('• test/pertemuan_06/unit_test/ (Formula Haversine & Formatter)'),
            Text('• test/pertemuan_06/widget_test/ (Render UI & Menu Navigasi)'),
            SizedBox(height: 12),
            Text(
              'Jalankan pengujian melalui terminal:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            SizedBox(height: 4),
            SelectableText(
              'flutter test test/pertemuan_06/',
              style: TextStyle(
                fontFamily: 'monospace',
                backgroundColor: Colors.black12,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}
```

#### Penjelasan Mendalam Kode `home_page.dart`:
1. **Struktur `StatelessWidget`**: Beranda bertindak sebagai dashboard navigasi murni (*presentation router*) sehingga cukup menggunakan `StatelessWidget` tanpa kebutuhan manajemen state lokal yang kompleks.
2. **Helper Method `_buildFeatureCard(...)`**: Menerapkan konsep *Don't Repeat Yourself (DRY)* untuk membangun item menu kartu yang seragam lengkap dengan ikon berwarna, judul, deskripsi fitur, efek sentuhan riak (`InkWell`), dan panah navigasi.
3. **Rute Navigasi `Navigator.push`**: Menggunakan `MaterialPageRoute` untuk memindahkan pengguna ke halaman masing-masing fitur (`PermissionPage`, `CameraPage`, `LocationPage`, `SensorPage`).
4. **Dialog Pengujian `_showTestingDialog(...)`**: Menampilkan pop-up dialog interaktif berisi petunjuk perintah terminal untuk menjalankan uji otomatis yang dapat disalin langsung oleh mahasiswa.

---

#### 3.3.2 `pages/permission_page.dart` (Demo Runtime Permissions)
Halaman ini mendemonstrasikan antarmuka interaktif untuk memeriksa status izin secara *real-time*, meminta izin runtime kepada pengguna, serta menangani kondisi penolakan permanen.

*Lokasi Berkas:* `lib/pertemuan06/pages/permission_page.dart`

```dart
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/permission_service.dart';

class PermissionPage extends StatefulWidget {
  const PermissionPage({super.key});

  @override
  State<PermissionPage> createState() => _PermissionPageState();
}

class _PermissionPageState extends State<PermissionPage> {
  final PermissionService _service = PermissionService();

  PermissionStatus _cameraStatus = PermissionStatus.denied;
  PermissionStatus _locationStatus = PermissionStatus.denied;
  PermissionStatus _storageStatus = PermissionStatus.denied;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _refreshStatuses();
  }

  Future<void> _refreshStatuses() async {
    setState(() => _isLoading = true);
    final cam = await _service.checkStatus(Permission.camera);
    final loc = await _service.checkStatus(Permission.location);
    final storage = await _service.checkStatus(Permission.photos);

    setState(() {
      _cameraStatus = cam;
      _locationStatus = loc;
      _storageStatus = storage;
      _isLoading = false;
    });
  }

  Future<void> _request(Permission permission) async {
    final status = await _service.requestPermission(permission);
    await _refreshStatuses();

    if (mounted) {
      if (status == PermissionStatus.permanentlyDenied) {
        _showPermanentlyDeniedDialog();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Status Izin: ${PermissionService.getStatusLabel(status)}',
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void _showPermanentlyDeniedDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Izin Ditolak Permanen'),
        content: const Text(
          'Izin ini telah ditolak secara permanen oleh sistem. Anda perlu membukanya secara manual di menu Pengaturan Aplikasi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _service.openSettings();
            },
            child: const Text('Buka Pengaturan'),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(PermissionStatus status) {
    if (PermissionService.isGranted(status)) return Colors.green;
    if (status == PermissionStatus.permanentlyDenied) return Colors.red;
    return Colors.orange;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Runtime Permissions'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Perbarui Status',
            onPressed: _refreshStatuses,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refreshStatuses,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    elevation: 0,
                    color: Colors.blue.shade50,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.blue.shade200),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Icon(Icons.security, color: Colors.blue, size: 32),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Runtime Permissions meminta persetujuan pengguna saat fitur perangkat keras dibutuhkan, menjaga privasi dan keamanan sistem.',
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildPermissionCard(
                    title: 'Izin Kamera (Camera)',
                    subtitle: 'Dibutuhkan untuk memotret atau merekam video langsung.',
                    icon: Icons.camera_alt_outlined,
                    status: _cameraStatus,
                    onTapRequest: () => _request(Permission.camera),
                  ),
                  const SizedBox(height: 12),
                  _buildPermissionCard(
                    title: 'Izin Lokasi (GPS)',
                    subtitle: 'Dibutuhkan untuk membaca koordinat lintang & bujur perangkat.',
                    icon: Icons.location_on_outlined,
                    status: _locationStatus,
                    onTapRequest: () => _request(Permission.location),
                  ),
                  const SizedBox(height: 12),
                  _buildPermissionCard(
                    title: 'Izin Media / Foto (Storage)',
                    subtitle: 'Dibutuhkan untuk membaca atau memilih gambar dari galeri.',
                    icon: Icons.photo_library_outlined,
                    status: _storageStatus,
                    onTapRequest: () => _request(Permission.photos),
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: () => _service.openSettings(),
                    icon: const Icon(Icons.settings),
                    label: const Text('Buka Pengaturan Aplikasi (App Settings)'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildPermissionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required PermissionStatus status,
    required VoidCallback onTapRequest,
  }) {
    final color = _getStatusColor(status);
    final isGranted = PermissionService.isGranted(status);

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withValues(alpha: 0.15),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Chip(
                  label: Text(
                    PermissionService.getStatusLabel(status),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  backgroundColor: color.withValues(alpha: 0.1),
                  side: BorderSide(color: color.withValues(alpha: 0.3)),
                ),
                ElevatedButton.icon(
                  onPressed: isGranted ? null : onTapRequest,
                  icon: Icon(isGranted ? Icons.check : Icons.lock_open, size: 16),
                  label: Text(isGranted ? 'Sudah Aktif' : 'Minta Izin'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isGranted ? Colors.grey.shade300 : Colors.indigo,
                    foregroundColor: isGranted ? Colors.black54 : Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
```

#### Penjelasan Mendalam Kode `permission_page.dart`:
1. **Siklus Hidup `initState` & Sinkronisasi Asinkron**: Method `initState()` secara otomatis memanggil `_refreshStatuses()` saat halaman pertama kali dirender untuk memeriksa status izin tiga fitur utama: `Permission.camera`, `Permission.location`, dan `Permission.photos`.
2. **Indikator Loading & `RefreshIndicator`**: Variabel boolean `_isLoading` mengendalikan rendering `CircularProgressIndicator`. Pengguna juga dapat menarik layar ke bawah (*pull-to-refresh*) untuk memperbarui status izin secara manual.
3. **Penanganan `permanentlyDenied`**: Pada method `_request()`, jika sistem mengembalikan status ditolak permanen, aplikasi memanggil `_showPermanentlyDeniedDialog()` yang menampilkan tombol untuk langsung mengarahkan pengguna ke pengaturan perangkat melalui `_service.openSettings()`.
4. **Indikator Visual Dinamis**: Method `_getStatusColor()` dan widget `Chip` membedakan status izin dengan warna hijau untuk aktif (*granted*), oranye untuk ditolak sementara (*denied*), dan merah untuk ditolak permanen (*permanently denied*).
5. **Tombol Kontekstual**: Tombol 'Minta Izin' dinonaktifkan (`onPressed: null`) jika izin sudah berstatus aktif, mencegah pemanggilan dialog yang sia-sia.

---

#### 3.3.3 `pages/camera_page.dart` (Demo Kamera & Galeri Foto)
Halaman ini menyediakan fitur interaktif untuk membuka kamera fisik, memotret foto, memilih gambar dari galeri, menampilkan pratinjau (*preview*), serta menyajikan data metadata berkas gambar.

*Lokasi Berkas:* `lib/pertemuan06/pages/camera_page.dart`

```dart
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/camera_service.dart';

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  final CameraService _cameraService = CameraService();
  XFile? _imageFile;
  int? _fileSizeBytes;
  bool _isLoading = false;

  Future<void> _takePhoto() async {
    setState(() => _isLoading = true);
    try {
      final photo = await _cameraService.takePhoto();
      if (photo != null) {
        final length = await photo.length();
        setState(() {
          _imageFile = photo;
          _fileSizeBytes = length;
        });
      }
    } catch (e) {
      _showErrorSnackBar(e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _pickGallery() async {
    setState(() => _isLoading = true);
    try {
      final image = await _cameraService.pickImageFromGallery();
      if (image != null) {
        final length = await image.length();
        setState(() {
          _imageFile = image;
          _fileSizeBytes = length;
        });
      }
    } catch (e) {
      _showErrorSnackBar(e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message.replaceAll('Exception: ', '')),
        backgroundColor: Colors.red,
      ),
    );
  }

  String _formatFileSize(int? bytes) {
    if (bytes == null) return '-';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Akses Kamera & Galeri'),
        actions: [
          if (_imageFile != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Hapus Gambar',
              onPressed: () {
                setState(() {
                  _imageFile = null;
                  _fileSizeBytes = null;
                });
              },
            ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('Memproses gambar...'),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Area Tombol Aksi
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _takePhoto,
                          icon: const Icon(Icons.camera_alt),
                          label: const Text('Buka Kamera'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            backgroundColor: Colors.indigo,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickGallery,
                          icon: const Icon(Icons.photo_library),
                          label: const Text('Buka Galeri'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Area Pratinjau Gambar
                  if (_imageFile == null)
                    Container(
                      height: 320,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade300, width: 2),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.image_outlined, size: 72, color: Colors.grey.shade400),
                          const SizedBox(height: 12),
                          Text(
                            'Belum ada gambar yang diambil',
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Gunakan tombol di atas untuk memotret dengan kamera',
                            style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: AspectRatio(
                        aspectRatio: 4 / 3,
                        child: kIsWeb
                            ? Image.network(_imageFile!.path, fit: BoxFit.cover)
                            : Image.file(File(_imageFile!.path), fit: BoxFit.cover),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      elevation: 1,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Informasi Berkas Gambar:',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            const Divider(height: 16),
                            _buildInfoRow('Nama Berkas', _imageFile!.name),
                            _buildInfoRow('Ukuran File', _formatFileSize(_fileSizeBytes)),
                            _buildInfoRow('MIME Type', _imageFile!.mimeType ?? 'image/jpeg'),
                            _buildInfoRow('Lokasi Path', _imageFile!.path),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Colors.black54),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
```

#### Penjelasan Mendalam Kode `camera_page.dart`:
1. **Penyimpanan State Berkas `_imageFile`**: Menyimpan referensi objek `XFile` yang dikembalikan dari `CameraService`. Ketika berkas berhasil didapatkan, ukuran berkas dihitung secara asinkron menggunakan method `photo.length()` dalam satuan byte.
2. **Kesesuaian Antar-Platform (`kIsWeb`)**: Menangani perbedaan platform secara anggun; jika aplikasi dijalankan pada browser web (`kIsWeb == true`), gambar dirender menggunakan `Image.network(path)`, sedangkan pada Android/iOS menggunakan `Image.file(File(path))`.
3. **Format Ukuran Berkas `_formatFileSize`**: Mengonversi byte mentah ke dalam format satuan yang ramah pengguna (Byte, KB, atau MB).
4. **Tampilan Metadata**: Membaca dan menampilkan nama berkas (`_imageFile!.name`), tipe MIME (`mimeType`), dan letak path absolut di media penyimpanan internal aplikasi.
5. **Tombol Hapus di AppBar**: Tombol ikon tempat sampah hanya muncul secara kondisional (`if (_imageFile != null)`) untuk mereset state dan menghapus pratinjau gambar dari layar.

---

#### 3.3.4 `pages/location_page.dart` (Demo Geolocation GPS & Jarak)
Halaman ini membaca koordinat satelit GPS perangkat secara langsung, menampilkan radius akurasi, dan menghitung jarak garis lurus ke titik lokasi acuan (Monumen Nasional, Jakarta).

*Lokasi Berkas:* `lib/pertemuan06/pages/location_page.dart`

```dart
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/location_service.dart';
import '../utils/geo_calculator.dart';

class LocationPage extends StatefulWidget {
  const LocationPage({super.key});

  @override
  State<LocationPage> createState() => _LocationPageState();
}

class _LocationPageState extends State<LocationPage> {
  final LocationService _locationService = LocationService();
  Position? _currentPosition;
  double? _distanceToRef;
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _fetchLocation() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final pos = await _locationService.getCurrentLocation();
      final dist = _locationService.calculateDistanceToReference(pos);
      setState(() {
        _currentPosition = pos;
        _distanceToRef = dist;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Geolocation (GPS)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            tooltip: 'Perbarui Lokasi',
            onPressed: _isLoading ? null : _fetchLocation,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Tombol Utama Ambil Lokasi
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _fetchLocation,
              icon: _isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.gps_fixed),
              label: Text(_isLoading ? 'Membaca Satelit GPS...' : 'Ambil Koordinat GPS Saat Ini'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),

            // Pesan Error jika terjadi kendala
            if (_errorMessage != null)
              Card(
                color: Colors.red.shade50,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.red.shade200),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Icon(Icons.location_off, color: Colors.red, size: 40),
                      const SizedBox(height: 8),
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => _locationService.openLocationSettings(),
                        icon: const Icon(Icons.settings),
                        label: const Text('Buka Pengaturan Lokasi'),
                      ),
                    ],
                  ),
                ),
              ),

            // Tampilan Posisi Koordinat
            if (_currentPosition != null) ...[
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Koordinat Perangkat',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          Chip(
                            label: Text(
                              GeoCalculator.evaluateAccuracy(_currentPosition!.accuracy),
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                            backgroundColor: Colors.green.shade50,
                            side: BorderSide(color: Colors.green.shade300),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      _buildCoordinateItem(
                        icon: Icons.explore,
                        label: 'Format Standar (DMS)',
                        value: GeoCalculator.formatCoordinate(
                          _currentPosition!.latitude,
                          _currentPosition!.longitude,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildCoordinateItem(
                        icon: Icons.north,
                        label: 'Latitude (Lintang)',
                        value: _currentPosition!.latitude.toStringAsFixed(7),
                      ),
                      const SizedBox(height: 12),
                      _buildCoordinateItem(
                        icon: Icons.east,
                        label: 'Longitude (Bujur)',
                        value: _currentPosition!.longitude.toStringAsFixed(7),
                      ),
                      const SizedBox(height: 12),
                      _buildCoordinateItem(
                        icon: Icons.height,
                        label: 'Ketinggian (Altitude)',
                        value: '${_currentPosition!.altitude.toStringAsFixed(1)} meter dpl',
                      ),
                      const SizedBox(height: 12),
                      _buildCoordinateItem(
                        icon: Icons.radar,
                        label: 'Radius Akurasi GPS',
                        value: '± ${_currentPosition!.accuracy.toStringAsFixed(1)} meter',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Kartu Jarak ke Titik Referensi (Haversine Formula)
              Card(
                elevation: 1,
                color: Colors.indigo.shade50,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: Colors.indigo.shade100),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Kalkulasi Jarak (Haversine Formula)',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.indigo),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Jarak garis lurus dari posisi Anda ke titik acuan:',
                        style: TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                      const Divider(height: 16),
                      Text(
                        LocationService.referenceName,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.straighten, color: Colors.indigo),
                          const SizedBox(width: 8),
                          Text(
                            _distanceToRef != null ? GeoCalculator.formatDistance(_distanceToRef!) : '-',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.indigo,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ] else if (!_isLoading && _errorMessage == null)
              Container(
                height: 260,
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.location_searching, size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 12),
                      Text(
                        'Tekan tombol di atas untuk membaca GPS',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCoordinateItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.black54),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 11, color: Colors.black54)),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          ],
        ),
      ],
    );
  }
}
```

#### Penjelasan Mendalam Kode `location_page.dart`:
1. **Asinkronitas Pembacaan Lokasi `_fetchLocation()`**: Menjalankan alur penangkapan sinyal satelit secara asinkron. Menampilkan indikator loading animasi pada tombol selama satelit mengunci sinyal (*satellite lock*).
2. **Penanganan Kesalahan Visual**: Jika GPS perangkat mati atau izin ditolak pengguna, pesan kesalahan ditangkap dan ditampilkan dalam kartu merah lengkap dengan tombol pintas untuk langsung membuka menu pengaturan lokasi perangkat.
3. **Kartu Informasi Koordinat Terperinci**: Menampilkan informasi lintang (`latitude`), bujur (`longitude`), ketinggian di atas permukaan laut (`altitude`), dan batas radius ketelitian (`accuracy`).
4. **Integrasi Perhitungan Jarak**: Memanggil `GeoCalculator.formatDistance()` untuk menampilkan jarak garis lurus dalam format meter atau kilometer dengan tipografi tebal yang mencolok.

---

#### 3.3.5 `pages/sensor_page.dart` (Demo Sensor & Animasi Waterpas)
Halaman ini membaca sensor akselerometer dan giroskop secara *real-time*, memvisualisasikan data percepatan menjadi simulasi alat pertukangan kerataan permukaan tanah (**Waterpas / Spirit Level**), serta menampilkan grafik indikator ketiga sumbu ruang ($X, Y, Z$).

*Lokasi Berkas:* `lib/pertemuan06/pages/sensor_page.dart`

```dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../services/sensor_service.dart';

class SensorPage extends StatefulWidget {
  const SensorPage({super.key});

  @override
  State<SensorPage> createState() => _SensorPageState();
}

class _SensorPageState extends State<SensorPage> {
  final SensorService _sensorService = SensorService();

  StreamSubscription<AccelerometerEvent>? _accelSubscription;
  StreamSubscription<GyroscopeEvent>? _gyroSubscription;

  double _accelX = 0.0;
  double _accelY = 0.0;
  double _accelZ = 0.0;

  double _gyroX = 0.0;
  double _gyroY = 0.0;
  double _gyroZ = 0.0;

  bool _isListening = true;

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  void _startListening() {
    _accelSubscription = _sensorService.accelerometerEvents.listen((event) {
      if (!mounted) return;
      setState(() {
        _accelX = event.x;
        _accelY = event.y;
        _accelZ = event.z;
      });
    });

    _gyroSubscription = _sensorService.gyroscopeEvents.listen((event) {
      if (!mounted) return;
      setState(() {
        _gyroX = event.x;
        _gyroY = event.y;
        _gyroZ = event.z;
      });
    });
  }

  void _toggleListening() {
    setState(() {
      if (_isListening) {
        _accelSubscription?.pause();
        _gyroSubscription?.pause();
        _isListening = false;
      } else {
        _accelSubscription?.resume();
        _gyroSubscription?.resume();
        _isListening = true;
      }
    });
  }

  @override
  void dispose() {
    _accelSubscription?.cancel();
    _gyroSubscription?.cancel();
    super.dispose();
  }

  String _getTiltDescription() {
    if (_accelX.abs() < 1.0 && _accelY.abs() < 1.0 && _accelZ > 8.0) {
      return 'Perangkat Datar di Meja (Flat)';
    } else if (_accelX > 2.0) {
      return 'Miring ke Sisi Kiri';
    } else if (_accelX < -2.0) {
      return 'Miring ke Sisi Kanan';
    } else if (_accelY > 5.0) {
      return 'Perangkat Dipegang Tegak (Portrait)';
    } else if (_accelY < -5.0) {
      return 'Perangkat Posisi Terbalik';
    }
    return 'Kemiringan Dinamis';
  }

  @override
  Widget build(BuildContext context) {
    // Menghitung posisi gelembung spirit level (Waterpas)
    // Sumbu X memiringkan horizontal, sumbu Y memiringkan vertikal
    final double maxOffset = 55.0;
    final double bubbleX = (-_accelX * 6.0).clamp(-maxOffset, maxOffset);
    final double bubbleY = (_accelY * 6.0).clamp(-maxOffset, maxOffset);
    final bool isLevel = (_accelX.abs() < 0.6) && (_accelY.abs() < 0.6);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sensor Hardware'),
        actions: [
          IconButton(
            icon: Icon(_isListening ? Icons.pause : Icons.play_arrow),
            tooltip: _isListening ? 'Jeda Sensor' : 'Mulai Sensor',
            onPressed: _toggleListening,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Visualisasi Waterpas / Spirit Level
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text(
                      'Visualisasi Waterpas (Spirit Level)',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _getTiltDescription(),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isLevel ? Colors.green : Colors.indigo,
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Wadah Lingkaran Waterpas
                    Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isLevel ? Colors.green.shade50 : Colors.indigo.shade50,
                        border: Border.all(
                          color: isLevel ? Colors.green : Colors.indigo.shade300,
                          width: 3,
                        ),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Titik Tengah Target
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.black26, width: 1.5),
                            ),
                          ),
                          // Garis Silang Pembantu
                          Divider(color: Colors.black12, thickness: 1),
                          VerticalDivider(color: Colors.black12, thickness: 1),
                          // Gelembung Cairan Bergerak
                          Transform.translate(
                            offset: Offset(bubbleX, bubbleY),
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isLevel ? Colors.green : Colors.indigo,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.2),
                                    blurRadius: 4,
                                    offset: const Offset(1, 2),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      isLevel ? '✅ Posisi Datar Sempurna!' : 'Gerakkan ponsel untuk menyeimbangkan gelembung.',
                      style: TextStyle(fontSize: 11, color: isLevel ? Colors.green : Colors.black54),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Nilai Sensor Akselerometer (X, Y, Z)
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.speed, color: Colors.indigo),
                        SizedBox(width: 8),
                        Text(
                          'Akselerometer (Percepatan m/s²)',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ],
                    ),
                    const Divider(height: 16),
                    _buildAxisIndicator('Sumbu X (Kiri - Kanan)', _accelX, Colors.red),
                    _buildAxisIndicator('Sumbu Y (Bawah - Atas)', _accelY, Colors.green),
                    _buildAxisIndicator('Sumbu Z (Depan - Belakang)', _accelZ, Colors.blue),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Nilai Sensor Giroskop (X, Y, Z)
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.rotate_right, color: Colors.teal),
                        SizedBox(width: 8),
                        Text(
                          'Giroskop (Kecepatan Sudut rad/s)',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ],
                    ),
                    const Divider(height: 16),
                    _buildAxisIndicator('Putaran X (Pitch)', _gyroX, Colors.red),
                    _buildAxisIndicator('Putaran Y (Roll)', _gyroY, Colors.green),
                    _buildAxisIndicator('Putaran Z (Yaw)', _gyroZ, Colors.blue),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAxisIndicator(String label, double value, Color barColor) {
    // Normalisasi nilai untuk progress bar (-10 s/d +10)
    final double normalized = ((value + 10.0) / 20.0).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontSize: 12)),
              Text(
                '${value >= 0 ? '+' : ''}${value.toStringAsFixed(2)}',
                style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: normalized,
              minHeight: 6,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
        ],
      ),
    );
  }
}
```

#### Penjelasan Mendalam Kode `sensor_page.dart`:
1. **Manajemen Langganan Stream (`StreamSubscription`)**: Variabel `_accelSubscription` dan `_gyroSubscription` mengikat listener ke event stream. Memanggil `pause()` dan `resume()` melalui tombol AppBar menghemat baterai saat pengujian dijeda.
2. **Pencegahan Kebocoran Memori (`dispose`)**: Pada method `dispose()`, pemanggilan `.cancel()` pada kedua langganan stream **wajib dilakukan** agar listener tidak terus berjalan di latar belakang saat pengguna meninggalkan halaman.
3. **Fisika Translasi Gelembung Waterpas**:
   - Nilai sumbu X dibalik (`-_accelX * 6.0`) karena memiringkan ponsel ke kanan membuat gelembung cairan bergerak ke sisi yang berlawanan secara fisika.
   - Fungsi `.clamp(-maxOffset, maxOffset)` membatasi pergerakan gelembung agar tidak keluar menembus batas wadah lingkaran.
   - Posisi gelembung dianimasikan secara instan menggunakan widget `Transform.translate(offset: Offset(bubbleX, bubbleY))`.
4. **Kondisi Seimbang (`isLevel`)**: Ketika nilai mutlak $|X| < 0.6$ dan $|Y| < 0.6$, wadah berubah warna menjadi hijau terang menandakan permukaan telah datar sempurna.
5. **Normalisasi Indikator Bilah Progress**: Method `_buildAxisIndicator` menormalisasi nilai percepatan dari rentang $[-10, +10]\text{ m/s}^2$ ke rentang $[0.0, 1.0]$ untuk dirender oleh widget `LinearProgressIndicator`.

---

### 3.4 Titik Masuk Utama: `main.dart`
Berkas ini merupakan entry-point aplikasi Flutter yang menginisialisasi binding native dan meluncurkan tema Material 3.

*Lokasi Berkas:* `lib/pertemuan06/main.dart`

```dart
import 'package:flutter/material.dart';
import 'pages/home_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pertemuan 06: Hardware & Testing',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.light,
        ),
      ),
      home: const HomePage(),
    );
  }
}
```

#### Penjelasan Mendalam Kode `main.dart`:
1. **`WidgetsFlutterBinding.ensureInitialized()`**: Baris ini wajib dipanggil sebelum menjalankan `runApp` jika aplikasi berinteraksi dengan plugin perangkat keras native (*Platform Channels*) saat startup.
2. **Material 3 Theme**: Mengaktifkan sistem desain modern Google Material 3 (`useMaterial3: true`) dengan palet warna terharmonisasi dari warna dasar indigo (`seedColor: Colors.indigo`).
3. **`home: const HomePage()`**: Menjadikan dashboard modul praktikum sebagai rute utama aplikasi.

---

### 3.5 Berkas Pengujian Otomatis (Automated Testing Layer)

---

#### 3.5.1 `test/pertemuan_06/unit_test/geo_calculator_test.dart`
Pengujian unit untuk memverifikasi keakuratan algoritma Haversine, konversi format koordinat, format satuan jarak, dan evaluasi akurasi GPS tanpa ketergantungan antarmuka grafis.

*Lokasi Berkas:* `test/pertemuan_06/unit_test/geo_calculator_test.dart`

```dart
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
```

#### Penjelasan Mendalam Kode `geo_calculator_test.dart`:
1. **Fungsi `group(...)`**: Mengelompokkan rangkaian skenario pengujian unit yang berhubungan ke dalam satu suite pengujian bernama `Unit Test: GeoCalculator`.
2. **Matcher `greaterThan` & `lessThan`**: Menguji nilai estimasi jarak antara Monas dan Bundaran HI Jakarta untuk memastikan hasil perhitungan berada dalam rentang toleransi matematis yang valid ($2.000\text{m} - 2.500\text{m}$).
3. **Matcher `closeTo(expected, delta)`**: Menguji kondisi batas ketika titik koordinat asal dan tujuan identik. Komparasi floating-point menggunakan nilai epsilon $0.001$ untuk menghindari isu pembulatan desimal biner.
4. **Matcher `contains` & `equals`**: Memverifikasi teks kardinal arah mata angin ('S' untuk belahan bumi selatan, 'N' untuk utara, 'E' untuk timur) serta format desimal kilometer.

---

#### 3.5.2 `test/pertemuan_06/unit_test/permission_service_test.dart`
Pengujian unit untuk memverifikasi logika helper status izin pada `PermissionService`.

*Lokasi Berkas:* `test/pertemuan_06/unit_test/permission_service_test.dart`

```dart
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
```

#### Penjelasan Mendalam Kode `permission_service_test.dart`:
1. **Uji Mapping Status**: Memastikan string enum dari `permission_handler` berhasil diterjemahkan ke representasi teks yang bersahabat bagi pengguna berbahasa Indonesia.
2. **Uji Logika Boolean `isGranted`**: Memastikan status `granted` dan `limited` menghasilkan nilai kebenaran `true`, sedangkan status lainnya menghasilkan `false`.

---

#### 3.5.3 `test/pertemuan_06/widget_test/home_page_test.dart`
Pengujian widget (*Widget Test*) untuk memverifikasi hierarki pohon antarmuka pada `HomePage`.

*Lokasi Berkas:* `test/pertemuan_06/widget_test/home_page_test.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pemrograman_mobile_lanjut/pertemuan06/pages/home_page.dart';

void main() {
  group('Widget Test: HomePage Dashboard', () {
    testWidgets('1. Merender AppBar dan teks judul dengan benar', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: HomePage()));

      expect(find.text('Pertemuan 06: Hardware & Testing'), findsOneWidget);
      expect(find.byType(AppBar), findsOneWidget);
    });

    testWidgets('2. Menampilkan 4 kartu menu hardware dan 1 menu testing', (
      WidgetTester tester,
    ) async {
      // Set ukuran layar test agar seluruh listview terlihat
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(const MaterialApp(home: HomePage()));

      expect(find.text('1. Runtime Permissions'), findsOneWidget);
      expect(find.text('2. Akses Kamera & Galeri'), findsOneWidget);
      expect(find.text('3. Geolocation (GPS)'), findsOneWidget);
      expect(find.text('4. Sensor Akselerometer & Giroskop'), findsOneWidget);
      expect(find.text('5. Unit & Widget Testing'), findsOneWidget);
    });

    testWidgets('3. Menekan kartu testing memunculkan dialog informasi test', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(const MaterialApp(home: HomePage()));

      // Temukan kartu testing dan tekan
      final testingCardFinder = find.text('5. Unit & Widget Testing');
      expect(testingCardFinder, findsOneWidget);

      await tester.tap(testingCardFinder);
      await tester.pumpAndSettle(); // Tunggu animasi dialog

      // Verifikasi dialog muncul
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('flutter test test/pertemuan_06/'), findsOneWidget);

      // Tekan tombol tutup
      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();

      // Dialog seharusnya hilang
      expect(find.byType(AlertDialog), findsNothing);
    });
  });
}
```

#### Penjelasan Mendalam Kode `home_page_test.dart`:
1. **Objek `WidgetTester` & `tester.pumpWidget(...)`**: Menginisialisasi lingkungan virtual dan merender widget pohon `HomePage` di dalam canvas pengujian memori tanpa membuka jendela emulator.
2. **Manipulasi Ukuran Layar Virtual (`tester.view.physicalSize`)**: Mengatur viewport canvas uji menjadi $800 \times 1600$ piksel agar seluruh item `ListView` masuk ke dalam viewport dan tidak terpotong oleh mekanisme *lazy-loading*.
3. **`addTearDown(...)`**: Memastikan konfigurasi ukuran layar virtual direset kembali setelah pengujian selesai agar tidak mempengaruhi unit tes widget lainnya.
4. **`tester.tap(...)` & `tester.pumpAndSettle()`**: Meniru interaksi ketukan jari pengguna pada widget yang ditargetkan oleh `find.text('5. Unit & Widget Testing')`. Perintah `pumpAndSettle()` memastikan semua frame animasi kemunculan `AlertDialog` telah selesai digambar sebelum asersi dijalankan.
5. **Verifikasi `findsNothing`**: Memastikan setelah tombol 'Tutup' ditekan dan animasi selesai, widget `AlertDialog` benar-benar terhapus dari pohon widget.

---

## 5. BAB IV: Penjelasan Alur Kerja Komponen & Arsitektur

### 4.1 Alur Runtime Permission Lifecycle
```
[Pengguna Buka Menu Fitur]
           │
           ▼
[PermissionService.checkStatus()]
           │
           ├─► Status: Granted ─────────────► [Akses Langsung ke Hardware]
           │
           ├─► Status: Denied ──────────────► [Tampilkan Dialog Izin OS (requestPermission)]
           │                                                │
           │                                 ┌──────────────┴──────────────┐
           │                                 ▼                             ▼
           │                           [Izinkan]                       [Tolak]
           │                                 │                             │
           │                                 ▼                             ▼
           │                      [Akses Hardware Aktif]           [Status Berubah Denied]
           │
           └─► Status: Permanently Denied ──► [Tampilkan AlertDialog Kustom]
                                                            │
                                                            ▼
                                              [Buka App Settings via openSettings()]
```

---

### 4.2 Alur Pemrosesan Berkas Gambar (Image Capture & File Stream)
```
[Tombol Buka Kamera Ditekan]
           │
           ▼
[CameraService.takePhoto()] ──► [Kamera Native Mengambil Foto]
                                            │
                                            ▼
                               [Kompresi: max 1920x1080, quality 85%]
                                            │
                                            ▼
                               [Disimpan ke Temporary Cache File]
                                            │
                                            ▼
                               [Mengembalikan Objek XFile]
                                            │
                                            ├─► [Hitung photo.length() (Bytes)]
                                            ├─► [Render Image.file(File(path))]
                                            └─► [Tampilkan Metadata Path & Ukuran]
```

---

### 4.3 Alur Geolocation & Algoritma Haversine
```
[Pengguna Tekan Ambil Lokasi]
           │
           ▼
[LocationService.isLocationServiceEnabled()] ──► False ──► [Lempar Exception: GPS Mati]
           │ True
           ▼
[LocationService.handlePermission()] ──────────► Denied ─► [Lempar Exception: Izin Ditolak]
           │ Granted
           ▼
[Geolocator.getCurrentPosition()]
  - Akurasi: LocationAccuracy.high
  - Timeout: 10 Detik
           │
           ▼ (Menghasilkan Objek Position: Lat, Lon, Alt, Acc)
           │
           ├─► [GeoCalculator.evaluateAccuracy()] ──► Label Kualitas Sinyal
           ├─► [GeoCalculator.formatCoordinate()] ──► Teks Kardinal DMS (N/S, E/W)
           │
           ▼
[LocationService.calculateDistanceToReference()]
           │
           ▼
[GeoCalculator.calculateDistance()]
  - Konversi Sudut ke Radian (_toRadians)
  - Formula Haversine Bola Bumi (R = 6.371.000 meter)
           │
           ▼
[GeoCalculator.formatDistance()] ──────────────────► Output Teks: "X.XX km" / "XXX m"
```

---

### 4.4 Alur Event Stream Sensor & Fisika Waterpas (Spirit Level)
```
[Sensor Fisik Smartphone (MEMS)]
           │
           ▼
[SensorsPlatform EventChannel]
           │
           ▼
[SensorService.accelerometerEvents] (Stream<AccelerometerEvent>)
           │ (Mengalirkan event berulang kali per detik: event.x, event.y, event.z)
           ▼
[_SensorPageState.listen()]
           │
           ├─► [Kalkulasi bubbleX = clamp(-event.x * 6.0, -55, 55)]
           ├─► [Kalkulasi bubbleY = clamp(event.y * 6.0, -55, 55)]
           ├─► [Evaluasi isLevel = (|x| < 0.6) && (|y| < 0.6)]
           │
           ▼
[Transform.translate(offset: Offset(bubbleX, bubbleY))]
           │
           ▼
[Gelembung Bergerak Menyeimbangkan Titik Pusat Lingkaran Waterpas]
```

---

## 6. BAB V: Panduan Pengujian & Menjalankan Program

### 5.1 Menjalankan Automated Test (Unit & Widget Test)
Seluruh pengujian unit dan pengujian widget yang telah dibuat dapat dieksekusi secara otomatis dari baris perintah terminal proyek:

```bash
flutter test test/pertemuan_06/
```

Untuk menjalankan file pengujian tertentu secara spesifik:
```bash
# Menjalankan Unit Test Formula Geolocation
flutter test test/pertemuan_06/unit_test/geo_calculator_test.dart

# Menjalankan Unit Test Permission Helper
flutter test test/pertemuan_06/unit_test/permission_service_test.dart

# Menjalankan Widget Test Dashboard UI
flutter test test/pertemuan_06/widget_test/home_page_test.dart
```

Output terminal yang diharapkan saat seluruh tes berhasil:
```text
00:01 +10: All tests passed!
```

---

### 5.2 Menjalankan Aplikasi di Emulator atau Perangkat Fisik
Jalankan aplikasi dengan menargetkan berkas `lib/pertemuan06/main.dart`:

```bash
flutter run -t lib/pertemuan06/main.dart
```

Jika memiliki lebih dari satu perangkat yang terhubung, gunakan flag `-d`:
```bash
# Menjalankan pada perangkat fisik Android yang terhubung via USB Debugging
flutter run -t lib/pertemuan06/main.dart -d <device_id>
```

---

### 5.3 Tips Pengujian Fitur Hardware di Emulator Android
Jika mahasiswa tidak menggunakan perangkat fisik smartphone, fitur hardware dapat disimulasikan menggunakan panel kontrol bawaan Android Virtual Device (AVD):

1. **Simulasi Kamera pada Emulator**:
   - Buka menu pengaturan emulator: **Settings > Camera**.
   - Pada opsi *Front Camera* dan *Back Camera*, pilih **VirtualScene** atau **Webcam0** (jika laptop memiliki webcam) agar kamera emulator tidak menampilkan gambar kotak-kotak hitam kosong.
2. **Simulasi Sinyal GPS pada Emulator**:
   - Klik ikon titik tiga horizontal `...` pada bilah alat emulator (*Extended Controls*).
   - Pilih menu **Location**.
   - Masukkan koordinat lintang dan bujur yang diinginkan, kemudian klik tombol **Send** untuk mengirimkan koordinat satelit ke emulator.
3. **Simulasi Sensor Akselerometer pada Emulator**:
   - Pada panel *Extended Controls*, pilih menu **Virtual Sensors**.
   - Gerakkan gambar 3D smartphone dengan mouse untuk memiringkan ponsel ke kiri, kanan, atas, atau bawah. Perhatikan gelembung waterpas pada aplikasi yang akan bergerak secara responsif mengikuti kemiringan virtual.

---

## 7. BAB VI: Tugas & Latihan Mandiri

Mahasiswa diwajibkan menyelesaikan latihan mandiri berikut untuk memperdalam penguasaan materi integrasi hardware dan pengujian:

1. **Tugas 1: Pilihan Kamera Depan (*Selfie*) vs Belakang**:
   - Modifikasi kelas `CameraService` pada berkas `lib/pertemuan06/services/camera_service.dart`.
   - Tambahkan parameter opsi `CameraDevice preferredCameraDevice` pada method `takePhoto({CameraDevice preferredCameraDevice = CameraDevice.rear})`.
   - Perbarui antarmuka `CameraPage` dengan menambahkan tombol pilihan kamera depan atau kamera belakang sebelum tombol pemotretan ditekan.

2. **Tugas 2: Personalisasi Titik Koordinat Kampus Sendiri**:
   - Buka aplikasi Google Maps melalui browser, tentukan gedung kampus Anda masing-masing, dan salin koordinat latitude serta longitude gedung tersebut.
   - Perbarui konstanta `referenceLat`, `referenceLon`, dan `referenceName` pada `LocationService` di `lib/pertemuan06/services/location_service.dart`.
   - Lakukan uji coba pembacaan jarak dari posisi Anda berada saat ini ke lokasi kampus Anda.

3. **Tugas 3: Menambah Skenario Pengujian Unit (Unit Test)**:
   - Buka berkas `test/pertemuan_06/unit_test/geo_calculator_test.dart`.
   - Tambahkan skenario tes baru untuk menguji kondisi ekstrim jarak antar dua kutub bumi:
     - Titik A (Kutub Utara): $\text{Lat} = 90.0, \text{Lon} = 0.0$
     - Titik B (Kutub Selatan): $\text{Lat} = -90.0, \text{Lon} = 0.0$
   - Verifikasi bahwa hasil perhitungan jarak garis lengkung mendekati setengah keliling bumi ($\approx 20.000\text{ km} \pm 200\text{ km}$).

4. **Tugas 4: Indikator Suara / Getaran (*Haptic Feedback*) pada Waterpas**:
   - Pada `pages/sensor_page.dart`, manfaatkan package `flutter/services.dart` (`HapticFeedback.lightImpact()`).
   - Picu getaran halus tepat pada saat posisi perangkat mencapai kerataan sempurna (`isLevel == true`).

---

## 8. BAB VII: Kesimpulan & Rangkuman

1. **Akses Hardware Melalui Abstraksi Platform Channels**: Flutter menjembatani kode Dart ke lapisan hardware native platform (Android/iOS) menggunakan pustaka berstandar industri (`permission_handler`, `image_picker`, `geolocator`, `sensors_plus`).
2. **Kepatuhan Privasi Melalui Runtime Permissions**: Sejak Android 6.0 dan Android 13+, hak akses berbahaya wajib dikelola secara runtime. Pengembang harus siap menangani berbagai status izin, khususnya status `permanentlyDenied` yang mewajibkan panduan menuju menu pengaturan sistem.
3. **Efisiensi Pengambilan Media**: Pengambilan citra melalui `image_picker` wajib mempertimbangkan batasan resolusi (`maxWidth`/`maxHeight`) dan kualitas kompresi (`imageQuality`) guna mencegah konsumsi memori yang berlebihan.
4. **Kalkulasi Geografis Presisi**: Formula Haversine menyediakan sarana matematis yang akurat untuk mengukur jarak lingkaran besar pada permukaan bola bumi dari koordinat satelit GPS.
5. **Sensor Gerak & Visualisasi Reaktif**: Sinyal akselerometer dan giroskop dialirkan dalam bentuk *Reactive Stream*. Pengembang wajib membatalkan langganan stream (`cancel`) pada fase *dispose* untuk mencegah kebocoran memori (*memory leak*).
6. **Penjaminan Mutu Melalui Pengujian Otomatis**: Pemisahan logika murni (*Pure Functions*) ke dalam modul utilitas memungkinkan pengujian *Unit Test* yang sangat cepat dan terisolasi, sementara *Widget Test* menjamin keandalan interaksi pengguna tanpa membutuhkan perangkat emulator fisik yang berat.
