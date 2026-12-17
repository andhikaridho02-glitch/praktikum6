# Panduan Langkah Pembuatan Project (Pertemuan 05)

Panduan praktis urutan langkah pembuatan proyek **Clean Architecture + BLoC (Dual Data Source: In-Memory List & REST API)** mulai dari penyiapan dependensi, struktur folder terpisah (API & Flutter), hingga urutan pembuatan berkas (*file*) bebas error.

> **Jaminan Alur Bebas Error (*Zero-Error Sequence*):**  
> Urutan di bawah ini disusun berdasarkan pohon ketergantungan (*dependency tree*). Setiap berkas yang dibuat **hanya mengimpor berkas yang sudah selesai dibuat pada langkah sebelumnya**, sehingga tidak akan memunculkan error *"Target of URI doesn't exist"*.

---

## Tahap 0: Persiapan Dependensi (`pubspec.yaml`)
Pastikan pustaka `flutter_bloc`, `equatable`, dan `http` telah terpasang di `pubspec.yaml`:
```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  flutter_bloc: ^8.0.1   # State Management
  equatable: ^2.0.7      # Value Comparison
  http: ^1.5.0           # HTTP Client untuk REST API
```
Jalankan di terminal:
```bash
flutter pub get
```

---

## Tahap 1: Pembuatan Struktur Folder Terpisah

Proyek Pertemuan 05 memisahkan antara **Backend RESTful API** dan **Aplikasi Flutter**:

```bash
mkdir -p lib/pertemuan05_clean_architecture/kampus-api/routes
mkdir -p lib/pertemuan05_clean_architecture/pertemuan05_clean_architecture/{domain/{entities,repositories,usecases},data/{models,data_sources,repositories},presentation/{bloc,pages}}
```

---

## Tahap 2: Urutan Pembuatan Berkas Aplikasi Flutter

### Bagian A: Lapisan Domain (Inti Aturan Bisnis Murni)
1. **Di folder `domain/entities/`**:
   - `mahasiswa.dart`  
     *Keterangan:* Model entitas bisnis murni yang meng-inherit `Equatable` berisi properti `nim`, `nama`, `email`, `prodi`, `ipk`, dan override `props`.
2. **Di folder `domain/repositories/`**:
   - `mahasiswa_repository.dart`  
     *Keterangan:* Kontrak antarmuka (*abstract class*) asinkron (`Future<...>`) yang mendefinisikan operasi CRUD mahasiswa.
3. **Di folder `domain/usecases/`**:
   - `get_all_mahasiswa.dart` (Usecase ambil semua data - asinkron)
   - `add_mahasiswa.dart` (Usecase tambah data - asinkron)
   - `update_mahasiswa.dart` (Usecase perbarui data - asinkron)
   - `delete_mahasiswa.dart` (Usecase hapus data - asinkron)

---

### Bagian B: Lapisan Data (Infrastruktur & Penyimpanan)
4. **Di folder `data/models/`**:
   - `mahasiswa_model.dart`  
     *Keterangan:* Model data yang mewarisi `Mahasiswa` (Entity) dan menangani serialisasi `fromJson` (dengan parsing toleran `num` dan `String`), `toJson`, `fromEntity`, dan `toEntity`.
5. **Di folder `data/data_sources/`**:
   - `mahasiswa_data_source.dart`  
     *Keterangan:* Antarmuka umum data source yang menjadi standar bagi local dan remote data source.
   - `mahasiswa_local_data_source.dart`  
     *Keterangan:* Implementasi penyimpanan data sementara di RAM (`List<MahasiswaModel>`).
   - `mahasiswa_remote_data_source.dart`  
     *Keterangan:* Implementasi pemanggilan HTTP REST API (`http://localhost:3000/api/mahasiswa`) menggunakan paket `http`.
6. **Di folder `data/repositories/`**:
   - `mahasiswa_repository_impl.dart`  
     *Keterangan:* Implementasi kontrak repository yang menerima objek `MahasiswaDataSource` generik melalui konstruktor.

---

### Bagian C: Lapisan Presentasi (State Management BLoC & UI)
7. **Di folder `presentation/bloc/`**:
   - `mahasiswa_event.dart`  
     *Keterangan:* Daftar event BLoC (`LoadMahasiswaEvent`, `AddMahasiswaEvent`, dll.) yang meng-inherit `Equatable`.
   - `mahasiswa_state.dart`  
     *Keterangan:* Daftar state BLoC (`MahasiswaInitial`, `MahasiswaLoading`, `MahasiswaLoaded`, `MahasiswaError`) dengan `Equatable`.
   - `mahasiswa_bloc.dart`  
     *Keterangan:* Logika state management yang menangani event secara asinkron (`async/await`) dan memanggil Use Cases.
8. **Di folder `presentation/pages/`**:
   - `mahasiswa_page.dart`  
     *Keterangan:* Halaman tampilan utama data mahasiswa (layout tetap identik 100% dengan Pertemuan 04).

---

### Bagian D: Titik Masuk Utama (Main App)
9. **Di folder `pertemuan05_clean_architecture/`**:
   - `main.dart`  
     *Keterangan:* Tempat *Dependency Injection* merakit Data Source, Repository, Use Cases, dan BLoC. Tempat mengganti sumber data hanya dengan mengaktifkan baris yang diinginkan.

---

## Tahap 3: Pembuatan Berkas Backend API (`kampus-api/`)

10. **Di folder `kampus-api/`**:
    - `package.json` (Konfigurasi dependensi Node.js: `express`, `cors`, `mysql2`, `body-parser`)
    - `db.js` (Koneksi database MySQL ke database `pmo2024api`)
    - `database.sql` (Skrip pembuatan tabel `mahasiswa` dan data contoh)
    - `routes/mahasiswa.js` (Router endpoint CRUD REST API)
    - `server.js` (Inisialisasi server Express di port `3000`)

---

## Tahap 4: Menjalankan Aplikasi

1. **Jalankan Aplikasi Flutter**:
   ```bash
   flutter run -t lib/pertemuan05_clean_architecture/pertemuan05_clean_architecture/main.dart
   ```

2. **Jalankan Server API (Jika memilih Opsi Remote di `main.dart`)**:
   ```bash
   cd lib/pertemuan05_clean_architecture/kampus-api
   npm install
   npm start
   ```
