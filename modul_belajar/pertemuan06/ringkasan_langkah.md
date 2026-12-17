# Panduan Ringkasan Langkah Pembuatan Proyek (Pertemuan 06)

Panduan praktis urutan langkah pembuatan proyek **Testing & Integrasi Fitur Perangkat Keras (Hardware Features)** mulai dari konfigurasi dependensi, izin Android, pembuatan service, halaman UI, hingga penulisan automated test (Unit Test & Widget Test).

---

## Tahap 0: Persiapan Dependensi (`pubspec.yaml`)
Tambahkan paket-paket berikut di `pubspec.yaml`:
```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  permission_handler: ^13.0.2  # Runtime Permissions
  image_picker: ^1.2.4         # Kamera & Galeri
  geolocator: ^14.1.2          # Geolocation GPS
  sensors_plus: ^7.1.1         # Sensor Akselerometer & Giroskop

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0
```
Jalankan di terminal:
```bash
flutter pub get
```

---

## Tahap 1: Konfigurasi Izin Android (`android/app/src/main/AndroidManifest.xml`)
Tambahkan deklarasi izin hardware sebelum tag `<application>`:
```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- Izin Perangkat Keras Pertemuan 06 -->
    <uses-permission android:name="android.permission.CAMERA" />
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" android:maxSdkVersion="32" />
    <uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />

    <application ...>
```

---

## Tahap 2: Pembuatan Struktur Folder Proyek

```bash
mkdir -p lib/pertemuan06/{pages,services,utils}
mkdir -p test/pertemuan_06/{unit_test,widget_test}
```

---

## Tahap 3: Urutan Pembuatan Berkas Bebas Error (Zero-Error Sequence)

### 1. Lapisan Utilitas (Pure Logic untuk Unit Test)
* `lib/pertemuan06/utils/geo_calculator.dart`  
  *Fungsi:* Logika murni perhitungan jarak bumi (Haversine Formula), format koordinat DMS, dan evaluasi akurasi satelit GPS.

### 2. Lapisan Layanan Perangkat Keras (Hardware Services)
* `lib/pertemuan06/services/permission_service.dart`  
  *Fungsi:* Service pengecekan status izin, pemanggilan request dialog, dan pembukaan App Settings.
* `lib/pertemuan06/services/camera_service.dart`  
  *Fungsi:* Service interaksi hardware kamera dan pemilihan foto dari galeri.
* `lib/pertemuan06/services/location_service.dart`  
  *Fungsi:* Service pembacaan satelit GPS, koordinat latitude & longitude, serta jarak ke titik referensi.
* `lib/pertemuan06/services/sensor_service.dart`  
  *Fungsi:* Service stream data sensor akselerometer dan giroskop.

### 3. Lapisan Antarmuka Pengguna (Pages / UI)
* `lib/pertemuan06/pages/permission_page.dart` (Halaman demo Runtime Permissions)
* `lib/pertemuan06/pages/camera_page.dart` (Halaman demo Akses Kamera & Galeri)
* `lib/pertemuan06/pages/location_page.dart` (Halaman demo Geolocation GPS)
* `lib/pertemuan06/pages/sensor_page.dart` (Halaman demo Sensor & Visualisasi Waterpas)
* `lib/pertemuan06/pages/home_page.dart` (Dashboard navigasi menu utama)

### 4. Entry Point Aplikasi
* `lib/pertemuan06/main.dart`  
  *Fungsi:* Inisialisasi widget binding dan menjalankan MaterialApp dengan tema modern.

---

## Tahap 4: Pembuatan Automated Testing

### 1. Unit Test (`test/pertemuan_06/unit_test/`)
* `geo_calculator_test.dart` (Menguji akurasi kalkulasi jarak Monas ke HI, formula haversine, dan format teks)
* `permission_service_test.dart` (Menguji helper pemetaan label status izin dan fungsi `isGranted`)

### 2. Widget Test (`test/pertemuan_06/widget_test/`)
* `home_page_test.dart` (Menguji render judul AppBar, keberadaan 5 kartu fitur menu, interaksi dialog tap, dan dismiss)

---

## Tahap 5: Menjalankan Pengujian & Aplikasi

1. **Jalankan Unit Test dan Widget Test**:
   ```bash
   flutter test test/pertemuan_06/
   ```

2. **Jalankan Aplikasi di Emulator / Perangkat Fisik**:
   ```bash
   flutter run -t lib/pertemuan06/main.dart
   ```
