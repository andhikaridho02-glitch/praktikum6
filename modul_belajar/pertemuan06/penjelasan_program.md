# Modul Belajar Pertemuan 06: Testing & Integrasi Fitur Perangkat Keras (Hardware Features)

Dokumen ini berisi panduan dan penjelasan komprehensif mengenai integrasi fitur perangkat keras (*Hardware Features*), penanganan izin saat aplikasi berjalan (*Runtime Permissions*), serta metodologi pengujian otomatis (*Unit Test & Widget Test*) pada ekosistem Flutter.

---

## 1. Pendahuluan

Aplikasi mobile modern tidak hanya menampilkan data statis atau grafik antarmuka, tetapi juga berinteraksi secara mendalam dengan komponen fisik (*hardware*) dari smartphone, seperti:
1. **Lensa Kamera**: Memotret dokumen, profil, barcode, atau video.
2. **Chip GPS (Global Positioning System)**: Melacak posisi pengguna untuk navigasi, presensi berbasis lokasi, dan geotagging.
3. **Sensor Gerak (Inertial Sensors)**: Mendeteksi orientasi, goyangan (*shake*), dan kemiringan perangkat.

Namun, akses terhadap perangkat keras ini menyangkut privasi dan konsumsi daya baterai, sehingga sistem operasi (Android & iOS) mewajibkan penerapan **Runtime Permissions**. Selain itu, agar kode interaksi perangkat keras dan logika bisnis bebas dari bug, pengembang wajib menerapkan **Automated Testing**.

---

## 2. Manajemen Izin Perangkat Keras (Runtime Permissions)

### Mengapa Perlu Runtime Permissions?
Dahulu (Android 5 ke bawah), izin hanya diminta sekali saat pengguna mengunduh aplikasi dari Google Play Store (*Install-time permissions*). Sejak **Android 6.0 (API 23)** dan diperketat di **Android 13 (API 33)**, izin sensitif harus diminta **saat fitur tersebut sedang ingin digunakan oleh pengguna** (*Runtime Permissions*).

### Siklus Status Izin (`PermissionStatus`):
1. **`denied`**: Pengguna belum memberikan izin atau pernah menolak sekali. Aplikasi masih boleh memunculkan dialog permintaan izin kembali.
2. **`granted`**: Izin telah disetujui, fitur hardware dapat langsung diakses.
3. **`permanentlyDenied`**: Pengguna memilih opsi *"Don't ask again"* / sistem menolak permanen. Dialog sistem tidak akan muncul lagi. Satu-satunya cara mengaktifkannya adalah mengarahkan pengguna ke menu **Pengaturan Aplikasi (App Settings)** menggunakan `openAppSettings()`.

---

## 3. Akses Kamera & Galeri (`image_picker`)

Paket `image_picker` bekerja dengan menjembatani Flutter ke Intent kamera dan Photo Picker bawaan OS:
* **`ImageSource.camera`**: Membuka kamera fisik untuk memotret secara langsung.
* **`ImageSource.gallery`**: Membuka penyimpanan media untuk memilih foto yang sudah ada.

Hasil pemotretan dikembalikan sebagai objek **`XFile`**, yang menyediakan:
* `path`: Alamat lokasi file sementara di memori perangkat.
* `name`: Nama berkas gambar.
* `length()`: Ukuran berkas dalam bytes.

---

## 4. Geolocation (GPS) & Perhitungan Jarak (Haversine Formula)

### Cara Kerja GPS di Smartphone:
1. Ponsel berkomunikasi dengan minimal 4 satelit GPS untuk menentukan koordinat tiga dimensi:
   - **Latitude (Lintang)**: -90° (Kutub Selatan) sampai +90° (Kutub Utara).
   - **Longitude (Bujur)**: -180° sampai +180° relatif terhadap garis Meridian Greenwich.
   - **Altitude (Ketinggian)**: Jarak di atas permukaan laut (meter dpl).
   - **Accuracy**: Estimasi radius ketidakpastian posisi (dalam meter).

### Rumus Haversine:
Permukaan bumi berbentuk bola lengkung (*sphere*), sehingga jarak dua koordinat tidak bisa dihitung dengan rumus Pythagoras datar biasa. Rumus **Haversine** menghitung jarak lingkaran besar (*great-circle distance*):

$$\Delta \text{lat} = \text{lat}_2 - \text{lat}_1$$
$$\Delta \text{lon} = \text{lon}_2 - \text{lon}_1$$
$$a = \sin^2\left(\frac{\Delta \text{lat}}{2}\right) + \cos(\text{lat}_1) \cdot \cos(\text{lat}_2) \cdot \sin^2\left(\frac{\Delta \text{lon}}{2}\right)$$
$$c = 2 \cdot \text{atan2}\left(\sqrt{a}, \sqrt{1-a}\right)$$
$$d = R \cdot c \quad (R = 6.371.000\text{ meter})$$

Fungsi ini diimplementasikan di `lib/pertemuan06/utils/geo_calculator.dart` dan menjadi kandidat sempurna untuk **Unit Testing**!

---

## 5. Sensor Perangkat (Akselerometer & Giroskop)

Smartphone dilengkapi chip MEMS (*Micro-Electro-Mechanical Systems*):
1. **Akselerometer (`accelerometerEvents`)**: Mengukur percepatan linear termasuk gravitasi bumi ($g \approx 9.8\text{ m/s}^2$).
   - **Sumbu X**: Sisi kiri/kanan perangkat.
   - **Sumbu Y**: Sisi atas/bawah perangkat.
   - **Sumbu Z**: Sisi depan/belakang layar perangkat.
   *Penerapan:* Pada modul ini, data akselerometer digunakan untuk membuat visualisasi **Waterpas (Spirit Level)** di mana gelembung cairan bergerak mengikuti kemiringan gravitasi.
2. **Giroskop (`gyroscopeEvents`)**: Mengukur kecepatan sudut rotasi perangkat (rad/s) pada sumbu Pitch, Roll, dan Yaw.

---

## 6. Metodologi Pengujian Otomatis (Automated Testing)

Piramida pengujian di Flutter terbagi atas 3 tingkatan:

```
          / \
         /   \      Integration Tests (Menguji seluruh aplikasi di emulator)
        /-----\
       /       \    Widget Tests (Menguji komponen UI & interaksi layar)
      /---------\
     /           \  Unit Tests (Menguji fungsi logika matematika / algoritma murni)
    /-------------\
```

### A. Unit Testing (`test/pertemuan_06/unit_test/`)
* **Tujuan**: Menguji fungsi logika tunggal secara cepat tanpa merender UI.
* **Contoh di Pertemuan 06**:
  - Menguji `GeoCalculator.calculateDistance()` apakah jarak Monas ke Bundaran HI terhitung sekitar 2.2 km.
  - Menguji `GeoCalculator.formatDistance()` (misal: 450 meter menghasilkan `'450 m'`, 2500 meter menghasilkan `'2.50 km'`).

### B. Widget Testing (`test/pertemuan_06/widget_test/`)
* **Tujuan**: Menguji apakah elemen antarmuka (Widget) berhasil dirender, dapat menerima sentuhan (*tap*), dan merespon interaksi dengan benar.
* **Contoh di Pertemuan 06**:
  - Menggunakan `tester.pumpWidget()` untuk merender `HomePage`.
  - Menggunakan `expect(find.text(...), findsOneWidget)` untuk memastikan judul dan menu muncul.
  - Mensimulasikan klik tombol (*tap*) dan memverifikasi dialog muncul di layar menggunakan `tester.pumpAndSettle()`.
