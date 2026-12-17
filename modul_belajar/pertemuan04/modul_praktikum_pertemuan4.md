# MODUL PRAKTIKUM: PERTEMUAN 04
## Arsitektur Perangkat Lunak Modern: Clean Architecture + BLoC (State Management)
**Mata Kuliah:** Pemrograman Mobile Lanjut  
**Platform:** Flutter / Dart  

---

## DAFTAR ISI
1. [Tujuan Pembelajaran](#1-tujuan-pembelajaran)
2. [BAB I: Landasan Teori & Konsep Pendukung](#2-bab-i-landasan-teori--konsep-pendukung)
   - [1.1 Latar Belakang Masalah (Monolithic / Spaghetti Code)](#11-latar-belakang-masalah-monolithic--spaghetti-code)
   - [1.2 Konsep Clean Architecture](#12-konsep-clean-architecture)
   - [1.3 Aturan Ketergantungan (Dependency Rule)](#13-aturan-ketergantungan-dependency-rule)
   - [1.4 Tiga Lapisan Utama Clean Architecture](#14-tiga-lapisan-utama-clean-architecture)
   - [1.5 Perbedaan Entity vs Model](#15-perbedaan-entity-vs-model)
   - [1.6 Perbedaan Repository vs Data Source](#16-perbedaan-repository-vs-data-source)
   - [1.7 Konsep State Management dengan BLoC Pattern](#17-konsep-state-management-dengan-bloc-pattern)
3. [BAB II: Struktur Proyek & Persiapan Lingkungan](#3-bab-ii-struktur-proyek--persiapan-lingkungan)
   - [2.1 Konfigurasi Dependensi (pubspec.yaml)](#21-konfigurasi-dependensi-pubspecyaml)
   - [2.2 Hirarki Folder Proyek](#22-hirarki-folder-proyek)
   - [2.3 Perintah Pembuatan Struktur Folder](#23-perintah-pembuatan-struktur-folder)
   - [2.4 Pohon Ketergantungan Pembuatan File](#24-pohon-ketergantungan-pembuatan-file)
4. [BAB III: Langkah Pembuatan Program & Kode Lengkap](#4-bab-iii-langkah-pembuatan-program--kode-lengkap)
   - [3.1 Langkah 1: Lapisan Domain](#31-langkah-1-lapisan-domain)
   - [3.2 Langkah 2: Lapisan Data](#32-langkah-2-lapisan-data)
   - [3.3 Langkah 3: Lapisan Presentation](#33-langkah-3-lapisan-presentation)
   - [3.4 Langkah 4: Perakitan Dependency Injection & Main](#34-langkah-4-perakitan-dependency-injection--main)
5. [BAB IV: Penjelasan Alur Kerja Data (Data Flow Trace)](#5-bab-iv-penjelasan-alur-kerja-data-data-flow-trace)
6. [BAB V: Pengujian & Menjalankan Aplikasi](#6-bab-v-pengujian--menjalankan-aplikasi)
7. [BAB VI: Tugas & Latihan Mandiri](#7-bab-vi-tugas--latihan-mandiri)
8. [BAB VII: Kesimpulan](#8-bab-vii-kesimpulan)

---

## 1. Tujuan Pembelajaran

Setelah menyelesaikan modul praktikum ini, mahasiswa diharapkan mampu:
1. Memahami arsitektur perangkat lunak modern berbasis **Clean Architecture** pada ekosistem Flutter.
2. Membedakan secara tegas tanggung jawab antara **Domain Layer**, **Data Layer**, dan **Presentation Layer**.
3. Menganalisis perbedaan mendasar antara **Entity** (Domain) dan **Model** (Data).
4. Menerapkan pola **Repository** dan **Data Source** (Local In-Memory Storage & kerangka Remote API).
5. Mengimplementasikan State Management terstruktur menggunakan **BLoC (Business Logic Component)** tanpa ketergantungan pihak ketiga yang berlebihan.
6. Menyusun kode berprinsip **SOLID** (*Single Responsibility Principle* & *Dependency Inversion Principle*).

---

## 2. BAB I: Landasan Teori & Konsep Pendukung

### 1.1 Latar Belakang Masalah (Monolithic / Spaghetti Code)
Pada tahap pemula, pengembang Flutter sering menulis seluruh logika dalam satu file widget (`StatefulWidget`), mencampurkan:
- Tampilan UI (Widget pohon),
- Logika bisnis (validasi, perhitungan),
- Pengambilan data (HTTP / query database),
- Manajemen state (`setState()`).

Pendekatan tersebut menyebabkan:
- **Tightly Coupled**: UI terikat erat dengan format database atau API.
- **Sulit Diuji (*Untestable*)**: Pengujian unit logika bisnis memerlukan rendering widget emulator.
- **Sulit Dirawat (*Unmaintainable*)**: Mengubah satu komponen rentan merusak komponen lainnya.

---

### 1.2 Konsep Clean Architecture
Clean Architecture diperkenalkan oleh **Robert C. Martin (*Uncle Bob*)**. Prinsip utamanya adalah **Separation of Concerns (SoC)**, yaitu membagi perangkat lunak ke dalam lapisan-lapisan konsentris dengan batas tanggung jawab yang tegas.

```
       +-------------------------------------------------------+
       |                  PRESENTATION LAYER                   |
       |               (UI, Pages, Widgets, BLoC)              |
       +---------------------------+---------------------------+
                                   | memanggil (Use Cases)
                                   v
       +-------------------------------------------------------+
       |                     DOMAIN LAYER                      |
       |       (Entities, Use Cases, Repository Contracts)     |
       +---------------------------+---------------------------+
                                   ^
                                   | diimplementasikan oleh
       +---------------------------+---------------------------+
       |                      DATA LAYER                       |
       |  (Repository Impl, Data Sources [Local/Remote], Models|
       +-------------------------------------------------------+
```

---

### 1.3 Aturan Ketergantungan (Dependency Rule)
Aturan emas Clean Architecture:
> **Ketergantungan hanya boleh mengarah ke dalam (menuju Domain Layer).**  
> Lapisan luar mengetahui lapisan dalam, tetapi **lapisan dalam sama sekali tidak boleh mengenal lapisan luar**.

- **Domain Layer** adalah lapisan paling dalam dan **murni Dart**. Tidak boleh ada import `flutter/material.dart`, tidak ada pustaka HTTP (`http`/`dio`), dan tidak ada pustaka database (`sqflite`/`hive`).
- **Data Layer** dan **Presentation Layer** bergantung pada Domain Layer.

---

### 1.4 Tiga Lapisan Utama Clean Architecture

#### A. Domain Layer (Inti Bisnis / Business Logic Core)
Lapisan paling mandiri yang memuat aturan bisnis aplikasi:
1. **Entities**: Representasi objek bisnis murni (contoh: `Mahasiswa`).
2. **Repository Interfaces**: Kontrak antarmuka abstrak yang menyatakan *apa* yang dibutuhkan bisnis tanpa mengatur *bagaimana* data diambil.
3. **Use Cases**: Kasus penggunaan atau aksi spesifik pengguna (contoh: `GetAllMahasiswa`, `AddMahasiswa`).

#### B. Data Layer (Infrastruktur & Penyimpanan Data)
Lapisan yang menangani pengambilan dan penyimpanan data konkret:
1. **Models**: Perluasan dari Entity yang menangani urusan serialisasi format (`fromJson`, `toJson`).
2. **Data Sources**: Komponen yang bersentuhan langsung dengan media penyimpanan mentah:
   - **Local Data Source**: Mengelola data lokal (In-Memory List, SQLite, SharedPreferences).
   - **Remote Data Source**: Mengelola komunikasi ke server REST API backend.
3. **Repository Implementation**: Implementasi konkret dari kontrak interface di domain layer. Bertindak sebagai *Single Source of Truth*.

#### C. Presentation Layer (Antarmuka Pengguna & State Management)
Lapisan yang dilihat dan disentuh oleh pengguna:
1. **Events**: Aksi atau input dari pengguna (misal: tombol ditekan, refresh layar).
2. **States**: Keadaan tampilan layar pada waktu tertentu (Initial, Loading, Loaded, Error).
3. **BLoC**: Pengolah logika presentasi yang menerima Event, memanggil Use Case, lalu memancarkan State baru.
4. **Pages / Widgets**: Komponen visual berbasis widget Flutter reaktif.

---

### 1.5 Perbedaan Entity vs Model

| Kriteria | Entity (`domain/entities/`) | Model (`data/models/`) |
| :--- | :--- | :--- |
| **Lokasi Layer** | **Domain Layer** (Lapisan Inti) | **Data Layer** (Lapisan Luar) |
| **Fungsi Utama** | Representasi konsep bisnis murni | Representasi format data transfer / persistensi |
| **Pewarisan** | Mandiri (PODO - *Plain Old Dart Object*) | Mewarisi Entity (`class MahasiswaModel extends Mahasiswa`) |
| **Serialisasi** | **TIDAK ADA** `fromJson` / `toJson` | **MEMILIKI** `fromJson`, `toJson`, `fromEntity`, `toEntity` |
| **Dependensi** | 100% murni Dart | Mengetahui tipe data JSON / Map / Database |

---

### 1.6 Perbedaan Repository vs Data Source

1. **Data Source**:
   - Beroperasi pada level teknis data mentah (*low-level I/O*).
   - Mengambil data dari REST API atau mengeksekusi query database lokal.
   - Mengembalikan data bertipe `Model` atau `Map`/`JSON`.
2. **Repository**:
   - Beroperasi pada level koordinasi bisnis (*business-level coordination*).
   - Menentukan strategi pengambilan data (misal: ambil dari API, simpan salinan ke lokal, atau gunakan data lokal jika offline).
   - Mengonversi data dari `Model` menjadi `Entity` sebelum dikirimkan ke Use Case.

---

### 1.7 Konsep State Management dengan BLoC Pattern

**BLoC (Business Logic Component)** adalah pola arsitektur state management yang memisahkan logika presentasi dari antarmuka pengguna (UI) menggunakan aliran (*stream*) reaktif:

```
[User Action di UI] ───(Trigger)───> [Event] ───(Masuk)───> [BLoC Engine]
                                                                  │
                                                          (Panggil Use Case)
                                                                  │
[UI Re-Render] <───(Listen)─── [State Baru] <───(Emit)────────────┘
```

Prinsip kerja BLoC berpusat pada dua konsep utama:
1. **Event**: Merepresentasikan aksi atau stimulus dari interaksi pengguna (misalnya menekan tombol Simpan, menghapus data, atau memuat data awal). Event dikirimkan dari UI ke BLoC melalui method `bloc.add(Event)`.
2. **State**: Merepresentasikan kondisi data dan tampilan layar pada suatu waktu tertentu (misalnya loading, data berhasil dimuat, atau terjadi error). State dipancarkan oleh BLoC melalui `emit(State)` dan didengarkan oleh widget `BlocBuilder` untuk merender ulang tampilan secara otomatis.

---

## 3. BAB II: Struktur Proyek & Persiapan Lingkungan

### 2.1 Konfigurasi Dependensi (pubspec.yaml)
Buka berkas `pubspec.yaml` di root proyek dan pastikan paket `flutter_bloc` telah terpasang:

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_bloc: ^8.0.1   # State Management BLoC
```

Jalankan perintah berikut di terminal:
```bash
flutter pub get
```

---

### 2.2 Hirarki Folder Proyek

```
lib/pertemuan04_clean_architecture/
├── domain/                                      # Layer 1: Domain (Inti Bisnis)
│   ├── entities/
│   │   └── mahasiswa.dart
│   ├── repositories/
│   │   └── mahasiswa_repository.dart
│   └── usecases/
│       ├── get_all_mahasiswa.dart
│       ├── add_mahasiswa.dart
│       ├── update_mahasiswa.dart
│       └── delete_mahasiswa.dart
├── data/                                        # Layer 2: Data (Infrastruktur)
│   ├── models/
│   │   └── mahasiswa_model.dart
│   ├── data_sources/
│   │   ├── mahasiswa_local_data_source.dart
│   │   └── mahasiswa_remote_data_source.dart
│   └── repositories/
│       └── mahasiswa_repository_impl.dart
├── presentation/                                # Layer 3: Presentation (UI & State)
│   ├── bloc/
│   │   ├── mahasiswa_event.dart
│   │   ├── mahasiswa_state.dart
│   │   └── mahasiswa_bloc.dart
│   └── pages/
│       └── mahasiswa_page.dart
└── main.dart                                    # Entry Point & Dependency Injection
```

---

### 2.3 Perintah Pembuatan Struktur Folder
Jalankan perintah berikut pada terminal di root proyek Anda untuk membuat seluruh folder sekaligus:

```bash
mkdir -p lib/pertemuan04_clean_architecture/{domain/{entities,repositories,usecases},data/{models,data_sources,repositories},presentation/{bloc,pages}}
```

---

### 2.4 Pohon Ketergantungan Pembuatan File
Agar saat pengetikan kode **tidak mengalami error impor** (*"Target of URI doesn't exist"*), file wajib dibuat dengan urutan ketergantungan dari dalam ke luar:

1. `domain/entities/mahasiswa.dart` *(Dasar paling utama)*
2. `domain/repositories/mahasiswa_repository.dart`
3. `domain/usecases/*.dart` (4 use cases)
4. `data/models/mahasiswa_model.dart`
5. `data/data_sources/mahasiswa_local_data_source.dart` & `mahasiswa_remote_data_source.dart`
6. `data/repositories/mahasiswa_repository_impl.dart`
7. `presentation/bloc/mahasiswa_event.dart`
8. `presentation/bloc/mahasiswa_state.dart`
9. `presentation/bloc/mahasiswa_bloc.dart`
10. `presentation/pages/mahasiswa_page.dart`
11. `main.dart`

---

## 4. BAB III: Langkah Pembuatan Program & Kode Lengkap

---

### 3.1 Langkah 1: Lapisan Domain

#### 1.1 `domain/entities/mahasiswa.dart`
*Lokasi:* `lib/pertemuan04_clean_architecture/domain/entities/mahasiswa.dart`

```dart
class Mahasiswa {
  final String nim;
  final String nama;
  final String email;
  final String prodi;
  final double ipk;

  Mahasiswa({
    required this.nim,
    required this.nama,
    required this.email,
    required this.prodi,
    required this.ipk,
  });

  Mahasiswa copyWith({
    String? nim,
    String? nama,
    String? email,
    String? prodi,
    double? ipk,
  }) {
    return Mahasiswa(
      nim: nim ?? this.nim,
      nama: nama ?? this.nama,
      email: email ?? this.email,
      prodi: prodi ?? this.prodi,
      ipk: ipk ?? this.ipk,
    );
  }
}
```
**Penjelasan Kode:**
- `class Mahasiswa`: Entitas bisnis murni yang merepresentasikan data mahasiswa.
- Seluruh variabel bertipe `final`: Menjamin prinsip *immutability* (nilai tidak dapat dimutasi sembarangan).
- `copyWith(...)`: Method pembantu fungsional untuk mengkloning objek mahasiswa dengan beberapa nilai baru tanpa merusak objek lama.

---

#### 1.2 `domain/repositories/mahasiswa_repository.dart`
*Lokasi:* `lib/pertemuan04_clean_architecture/domain/repositories/mahasiswa_repository.dart`

```dart
import '../entities/mahasiswa.dart';

abstract class MahasiswaRepository {
  List<Mahasiswa> getAllMahasiswa();
  void addMahasiswa(Mahasiswa mahasiswa);
  void updateMahasiswa(String nim, Mahasiswa mahasiswa);
  void deleteMahasiswa(String nim);
}
```
**Penjelasan Kode:**
- `abstract class`: Kontrak abstraksi (Interface) yang menerapkan prinsip *Dependency Inversion*.
- Lapisan domain mendefinisikan operasi apa saja yang tersedia: `getAllMahasiswa`, `addMahasiswa`, `updateMahasiswa`, dan `deleteMahasiswa`.
- Kontrak ini murni menggunakan tipe `Mahasiswa` (Entity) dan tidak peduli bagaimana data disimpan di belakang layar.

---

#### 1.3 `domain/usecases/get_all_mahasiswa.dart`
*Lokasi:* `lib/pertemuan04_clean_architecture/domain/usecases/get_all_mahasiswa.dart`

```dart
import '../entities/mahasiswa.dart';
import '../repositories/mahasiswa_repository.dart';

class GetAllMahasiswa {
  final MahasiswaRepository repository;
  GetAllMahasiswa(this.repository);

  List<Mahasiswa> call() => repository.getAllMahasiswa();
}
```
**Penjelasan Kode:**
- Mengikuti *Single Responsibility Principle (SRP)*: Kelas ini hanya bertugas mengambil seluruh data mahasiswa.
- Operator `call()`: Fitur bahasa Dart yang membuat instance kelas use case dapat dipanggil layaknya fungsi biasa (contoh: `getAllMahasiswa()`).

---

#### 1.4 `domain/usecases/add_mahasiswa.dart`
*Lokasi:* `lib/pertemuan04_clean_architecture/domain/usecases/add_mahasiswa.dart`

```dart
import '../entities/mahasiswa.dart';
import '../repositories/mahasiswa_repository.dart';

class AddMahasiswa {
  final MahasiswaRepository repository;
  AddMahasiswa(this.repository);

  void call(Mahasiswa mahasiswa) => repository.addMahasiswa(mahasiswa);
}
```
**Penjelasan Kode:**
- Use case khusus untuk menambahkan satu entitas mahasiswa ke dalam repository.

---

#### 1.5 `domain/usecases/update_mahasiswa.dart`
*Lokasi:* `lib/pertemuan04_clean_architecture/domain/usecases/update_mahasiswa.dart`

```dart
import '../entities/mahasiswa.dart';
import '../repositories/mahasiswa_repository.dart';

class UpdateMahasiswa {
  final MahasiswaRepository repository;
  UpdateMahasiswa(this.repository);

  void call(String nim, Mahasiswa mahasiswa) =>
      repository.updateMahasiswa(nim, mahasiswa);
}
```
**Penjelasan Kode:**
- Use case untuk memperbarui informasi mahasiswa berdasarkan kunci identitas `nim`.

---

#### 1.6 `domain/usecases/delete_mahasiswa.dart`
*Lokasi:* `lib/pertemuan04_clean_architecture/domain/usecases/delete_mahasiswa.dart`

```dart
import '../repositories/mahasiswa_repository.dart';

class DeleteMahasiswa {
  final MahasiswaRepository repository;
  DeleteMahasiswa(this.repository);

  void call(String nim) => repository.deleteMahasiswa(nim);
}
```
**Penjelasan Kode:**
- Use case untuk menghapus satu entitas mahasiswa berdasarkan `nim`.

---

### 3.2 Langkah 2: Lapisan Data

#### 2.1 `data/models/mahasiswa_model.dart`
*Lokasi:* `lib/pertemuan04_clean_architecture/data/models/mahasiswa_model.dart`

```dart
import '../../domain/entities/mahasiswa.dart';

class MahasiswaModel extends Mahasiswa {
  MahasiswaModel({
    required super.nim,
    required super.nama,
    required super.email,
    required super.prodi,
    required super.ipk,
  });

  factory MahasiswaModel.fromJson(Map<String, dynamic> json) {
    return MahasiswaModel(
      nim: json['nim'] as String,
      nama: json['nama'] as String,
      email: json['email'] as String,
      prodi: json['prodi'] as String,
      ipk: (json['ipk'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nim': nim,
      'nama': nama,
      'email': email,
      'prodi': prodi,
      'ipk': ipk,
    };
  }

  factory MahasiswaModel.fromEntity(Mahasiswa entity) {
    return MahasiswaModel(
      nim: entity.nim,
      nama: entity.nama,
      email: entity.email,
      prodi: entity.prodi,
      ipk: entity.ipk,
    );
  }

  Mahasiswa toEntity() {
    return Mahasiswa(
      nim: nim,
      nama: nama,
      email: email,
      prodi: prodi,
      ipk: ipk,
    );
  }
}
```
**Penjelasan Kode:**
- `extends Mahasiswa`: Menghubungkan model data dengan entitas bisnis di domain layer.
- `fromJson(...)` & `toJson(...)`: Menangani serialisasi dan deserialisasi data (misal saat berkomunikasi dengan REST API JSON atau SQLite Map).
- `fromEntity(...)` & `toEntity()`: Jembatan konversi dua arah antara lapisan data dan lapisan domain.

---

#### 2.2 `data/data_sources/mahasiswa_local_data_source.dart`
*Lokasi:* `lib/pertemuan04_clean_architecture/data/data_sources/mahasiswa_local_data_source.dart`

```dart
import '../models/mahasiswa_model.dart';

abstract class MahasiswaLocalDataSource {
  List<MahasiswaModel> getAllMahasiswa();
  void addMahasiswa(MahasiswaModel mahasiswa);
  void updateMahasiswa(String nim, MahasiswaModel mahasiswa);
  void deleteMahasiswa(String nim);
}

class MahasiswaLocalDataSourceImpl implements MahasiswaLocalDataSource {
  final List<MahasiswaModel> _storage = [];

  @override
  List<MahasiswaModel> getAllMahasiswa() {
    return List.unmodifiable(_storage);
  }

  @override
  void addMahasiswa(MahasiswaModel mahasiswa) {
    _storage.add(mahasiswa);
  }

  @override
  void updateMahasiswa(String nim, MahasiswaModel mahasiswa) {
    final index = _storage.indexWhere((m) => m.nim == nim);
    if (index != -1) {
      _storage[index] = mahasiswa;
    }
  }

  @override
  void deleteMahasiswa(String nim) {
    _storage.removeWhere((m) => m.nim == nim);
  }
}
```
**Penjelasan Kode:**
- `MahasiswaLocalDataSource`: Kontrak sumber data lokal.
- `_storage`: Koleksi privat `List<MahasiswaModel>` sebagai penyimpanan sementara di dalam memori (*in-memory*).
- `List.unmodifiable(_storage)`: Mencegah manipulasi langsung terhadap list dari luar kelas.
- Operasi CRUD lokal dilakukan via `_storage.add()`, `indexWhere()`, dan `removeWhere()`.

---

#### 2.3 `data/data_sources/mahasiswa_remote_data_source.dart`
*Lokasi:* `lib/pertemuan04_clean_architecture/data/data_sources/mahasiswa_remote_data_source.dart`

```dart
import '../models/mahasiswa_model.dart';

abstract class MahasiswaRemoteDataSource {
  // TODO: Implementasikan pada Pertemuan 06 menggunakan http/dio
  Future<List<MahasiswaModel>> getAllMahasiswa();
  Future<void> addMahasiswa(MahasiswaModel mahasiswa);
  Future<void> updateMahasiswa(String nim, MahasiswaModel mahasiswa);
  Future<void> deleteMahasiswa(String nim);
}

class MahasiswaRemoteDataSourceImpl implements MahasiswaRemoteDataSource {
  // TODO: Tambahkan http.Client dan baseUrl API di Pertemuan 06

  @override
  Future<List<MahasiswaModel>> getAllMahasiswa() async {
    // TODO: Panggil HTTP GET ke endpoint API mahasiswa
    throw UnimplementedError('Akan diimplementasikan pada Pertemuan 06');
  }

  @override
  Future<void> addMahasiswa(MahasiswaModel mahasiswa) async {
    // TODO: Panggil HTTP POST ke endpoint API mahasiswa
    throw UnimplementedError('Akan diimplementasikan pada Pertemuan 06');
  }

  @override
  Future<void> updateMahasiswa(String nim, MahasiswaModel mahasiswa) async {
    // TODO: Panggil HTTP PUT ke endpoint API mahasiswa
    throw UnimplementedError('Akan diimplementasikan pada Pertemuan 06');
  }

  @override
  Future<void> deleteMahasiswa(String nim) async {
    // TODO: Panggil HTTP DELETE ke endpoint API mahasiswa
    throw UnimplementedError('Akan diimplementasikan pada Pertemuan 06');
  }
}
```
**Penjelasan Kode:**
- Disiapkan sebagai kerangka interface (*stub contract*) dan penanda (**TODO**) untuk persiapan integrasi REST API backend pada **Pertemuan 06**.

---

#### 2.4 `data/repositories/mahasiswa_repository_impl.dart`
*Lokasi:* `lib/pertemuan04_clean_architecture/data/repositories/mahasiswa_repository_impl.dart`

```dart
import '../../domain/entities/mahasiswa.dart';
import '../../domain/repositories/mahasiswa_repository.dart';
import '../data_sources/mahasiswa_local_data_source.dart';
import '../models/mahasiswa_model.dart';

class MahasiswaRepositoryImpl implements MahasiswaRepository {
  final MahasiswaLocalDataSource localDataSource;

  MahasiswaRepositoryImpl({MahasiswaLocalDataSource? localDataSource})
      : localDataSource = localDataSource ?? MahasiswaLocalDataSourceImpl();

  @override
  List<Mahasiswa> getAllMahasiswa() {
    return localDataSource.getAllMahasiswa();
  }

  @override
  void addMahasiswa(Mahasiswa mahasiswa) {
    localDataSource.addMahasiswa(MahasiswaModel.fromEntity(mahasiswa));
  }

  @override
  void updateMahasiswa(String nim, Mahasiswa mahasiswa) {
    localDataSource.updateMahasiswa(nim, MahasiswaModel.fromEntity(mahasiswa));
  }

  @override
  void deleteMahasiswa(String nim) {
    localDataSource.deleteMahasiswa(nim);
  }
}
```
**Penjelasan Kode:**
- `implements MahasiswaRepository`: Memenuhi kontrak antarmuka domain layer.
- Menginjeksi `MahasiswaLocalDataSource` melalui konstruktor.
- Mengonversi `Mahasiswa` (Entity) menjadi `MahasiswaModel` (Model) saat data akan disimpan ke Data Source: `MahasiswaModel.fromEntity(mahasiswa)`.

---

### 3.3 Langkah 3: Lapisan Presentation

#### 3.1 `presentation/bloc/mahasiswa_event.dart`
*Lokasi:* `lib/pertemuan04_clean_architecture/presentation/bloc/mahasiswa_event.dart`

```dart
import '../../domain/entities/mahasiswa.dart';

abstract class MahasiswaEvent {}

class LoadMahasiswaEvent extends MahasiswaEvent {}

class AddMahasiswaEvent extends MahasiswaEvent {
  final Mahasiswa mahasiswa;
  AddMahasiswaEvent(this.mahasiswa);
}

class UpdateMahasiswaEvent extends MahasiswaEvent {
  final String nim;
  final Mahasiswa mahasiswa;
  UpdateMahasiswaEvent(this.nim, this.mahasiswa);
}

class DeleteMahasiswaEvent extends MahasiswaEvent {
  final String nim;
  DeleteMahasiswaEvent(this.nim);
}
```
**Penjelasan Kode:**
- `abstract class MahasiswaEvent`: Kelas induk untuk semua jenis event interaksi pengguna.
- `LoadMahasiswaEvent`: Meminta pemuatan data seluruh mahasiswa.
- `AddMahasiswaEvent`: Membawa data objek `Mahasiswa` yang akan ditambahkan.
- `UpdateMahasiswaEvent`: Membawa target `nim` dan data baru `Mahasiswa`.
- `DeleteMahasiswaEvent`: Membawa target `nim` yang akan dihapus.

---

#### 3.2 `presentation/bloc/mahasiswa_state.dart`
*Lokasi:* `lib/pertemuan04_clean_architecture/presentation/bloc/mahasiswa_state.dart`

```dart
import '../../domain/entities/mahasiswa.dart';

abstract class MahasiswaState {}

class MahasiswaInitial extends MahasiswaState {}

class MahasiswaLoading extends MahasiswaState {}

class MahasiswaLoaded extends MahasiswaState {
  final List<Mahasiswa> mahasiswaList;
  MahasiswaLoaded(this.mahasiswaList);
}

class MahasiswaError extends MahasiswaState {
  final String message;
  MahasiswaError(this.message);
}
```
**Penjelasan Kode:**
- `MahasiswaInitial`: Keadaan awal saat BLoC pertama kali diinisialisasi.
- `MahasiswaLoading`: Keadaan saat proses data sedang berlangsung (menampilkan indikator loading).
- `MahasiswaLoaded`: Keadaan saat data berhasil didapat dan siap disajikan di UI melalui properti `mahasiswaList`.
- `MahasiswaError`: Keadaan saat terjadi kegagalan/kesalahan.

---

#### 3.3 `presentation/bloc/mahasiswa_bloc.dart`
*Lokasi:* `lib/pertemuan04_clean_architecture/presentation/bloc/mahasiswa_bloc.dart`

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/add_mahasiswa.dart';
import '../../domain/usecases/delete_mahasiswa.dart';
import '../../domain/usecases/get_all_mahasiswa.dart';
import '../../domain/usecases/update_mahasiswa.dart';
import 'mahasiswa_event.dart';
import 'mahasiswa_state.dart';

class MahasiswaBloc extends Bloc<MahasiswaEvent, MahasiswaState> {
  final GetAllMahasiswa getAllMahasiswa;
  final AddMahasiswa addMahasiswa;
  final UpdateMahasiswa updateMahasiswa;
  final DeleteMahasiswa deleteMahasiswa;

  MahasiswaBloc({
    required this.getAllMahasiswa,
    required this.addMahasiswa,
    required this.updateMahasiswa,
    required this.deleteMahasiswa,
  }) : super(MahasiswaInitial()) {
    on<LoadMahasiswaEvent>((event, emit) {
      emit(MahasiswaLoaded(getAllMahasiswa()));
    });

    on<AddMahasiswaEvent>((event, emit) {
      addMahasiswa(event.mahasiswa);
      emit(MahasiswaLoaded(getAllMahasiswa()));
    });

    on<UpdateMahasiswaEvent>((event, emit) {
      updateMahasiswa(event.nim, event.mahasiswa);
      emit(MahasiswaLoaded(getAllMahasiswa()));
    });

    on<DeleteMahasiswaEvent>((event, emit) {
      deleteMahasiswa(event.nim);
      emit(MahasiswaLoaded(getAllMahasiswa()));
    });
  }
}
```
**Penjelasan Kode:**
- Menginjeksi 4 Use Case ke dalam konstruktor (decoupling).
- `on<Event>((event, emit) { ... })`: Mendaftarkan event handler.
- Setiap operasi (Add, Update, Delete) akan mengeksekusi use case terkait, lalu segera memancarkan state `MahasiswaLoaded(getAllMahasiswa())` agar tampilan UI terbarui secara otomatis.

---

#### 3.4 `presentation/pages/mahasiswa_page.dart`
*Lokasi:* `lib/pertemuan04_clean_architecture/presentation/pages/mahasiswa_page.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/mahasiswa.dart';
import '../bloc/mahasiswa_bloc.dart';
import '../bloc/mahasiswa_event.dart';
import '../bloc/mahasiswa_state.dart';

class MahasiswaPage extends StatelessWidget {
  const MahasiswaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<MahasiswaBloc>();

    return Scaffold(
      appBar: AppBar(title: const Text("Data Mahasiswa")),
      body: BlocBuilder<MahasiswaBloc, MahasiswaState>(
        builder: (context, state) {
          if (state is MahasiswaInitial || state is MahasiswaLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is MahasiswaLoaded) {
            final data = state.mahasiswaList;
            if (data.isEmpty) {
              return const Center(
                child: Text("Belum ada data. Tekan + untuk menambah."),
              );
            }
            return ListView.builder(
              itemCount: data.length,
              itemBuilder: (context, i) {
                final mhs = data[i];
                return ListTile(
                  title: Text("${mhs.nama} (${mhs.nim})"),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Prodi: ${mhs.prodi}"),
                      Text("Email: ${mhs.email}"),
                      Text("IPK: ${mhs.ipk}"),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () {
                          _showForm(context, bloc, mhs: mhs);
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () {
                          bloc.add(DeleteMahasiswaEvent(mhs.nim));
                        },
                      ),
                    ],
                  ),
                );
              },
            );
          } else if (state is MahasiswaError) {
            return Center(child: Text(state.message));
          }
          return const SizedBox();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(context, bloc),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showForm(BuildContext context, MahasiswaBloc bloc, {Mahasiswa? mhs}) {
    final nimCtrl = TextEditingController(text: mhs?.nim ?? '');
    final namaCtrl = TextEditingController(text: mhs?.nama ?? '');
    final emailCtrl = TextEditingController(text: mhs?.email ?? '');
    final prodiCtrl = TextEditingController(text: mhs?.prodi ?? '');
    final ipkCtrl = TextEditingController(text: mhs?.ipk.toString() ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(mhs == null ? "Tambah Mahasiswa" : "Edit Mahasiswa"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: nimCtrl,
                decoration: const InputDecoration(labelText: "NIM"),
              ),
              TextField(
                controller: namaCtrl,
                decoration: const InputDecoration(labelText: "Nama"),
              ),
              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(labelText: "Email"),
              ),
              TextField(
                controller: prodiCtrl,
                decoration: const InputDecoration(labelText: "Prodi"),
              ),
              TextField(
                controller: ipkCtrl,
                decoration: const InputDecoration(labelText: "IPK"),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () {
              final mahasiswa = Mahasiswa(
                nim: nimCtrl.text,
                nama: namaCtrl.text,
                email: emailCtrl.text,
                prodi: prodiCtrl.text,
                ipk: double.tryParse(ipkCtrl.text) ?? 0,
              );

              if (mhs == null) {
                bloc.add(AddMahasiswaEvent(mahasiswa));
              } else {
                bloc.add(UpdateMahasiswaEvent(mhs.nim, mahasiswa));
              }
              Navigator.pop(context);
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }
}
```
**Penjelasan Kode:**
- `BlocBuilder<MahasiswaBloc, MahasiswaState>`: Mendengarkan perubahan state dari BLoC secara reaktif.
- Menampilkan pesan *"Belum ada data"* jika list kosong, atau `ListView.builder` jika data terisi.
- `_showForm(...)`: Dialog modal formulir input yang dapat digunakan ganda (mode Tambah jika `mhs == null`, atau mode Edit jika data `mhs` disertakan).
- `double.tryParse(...)`: Mencegah crash aplikasi apabila input IPK bukan format numerik valid.

---

### 3.4 Langkah 4: Perakitan Dependency Injection & Main

#### 4.1 `main.dart`
*Lokasi:* `lib/pertemuan04_clean_architecture/main.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_pemrograman_mobile_lanjut/pertemuan04_clean_architecture/data/data_sources/mahasiswa_local_data_source.dart';
import 'package:flutter_pemrograman_mobile_lanjut/pertemuan04_clean_architecture/data/repositories/mahasiswa_repository_impl.dart';
import 'package:flutter_pemrograman_mobile_lanjut/pertemuan04_clean_architecture/domain/repositories/mahasiswa_repository.dart';
import 'package:flutter_pemrograman_mobile_lanjut/pertemuan04_clean_architecture/domain/usecases/add_mahasiswa.dart';
import 'package:flutter_pemrograman_mobile_lanjut/pertemuan04_clean_architecture/domain/usecases/delete_mahasiswa.dart';
import 'package:flutter_pemrograman_mobile_lanjut/pertemuan04_clean_architecture/domain/usecases/get_all_mahasiswa.dart';
import 'package:flutter_pemrograman_mobile_lanjut/pertemuan04_clean_architecture/domain/usecases/update_mahasiswa.dart';
import 'package:flutter_pemrograman_mobile_lanjut/pertemuan04_clean_architecture/presentation/bloc/mahasiswa_bloc.dart';
import 'package:flutter_pemrograman_mobile_lanjut/pertemuan04_clean_architecture/presentation/bloc/mahasiswa_event.dart';
import 'package:flutter_pemrograman_mobile_lanjut/pertemuan04_clean_architecture/presentation/pages/mahasiswa_page.dart';

void main() {
  // 1. Inisialisasi Sumber Data Mentah (Data Source)
  final localDataSource = MahasiswaLocalDataSourceImpl();

  // 2. Injeksi Data Source ke Repository Implementation
  final MahasiswaRepository repo =
      MahasiswaRepositoryImpl(localDataSource: localDataSource);

  runApp(MyApp(repo: repo));
}

class MyApp extends StatelessWidget {
  final MahasiswaRepository repo;
  const MyApp({super.key, required this.repo});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Clean Architecture + BLoC',
      debugShowCheckedModeBanner: false,
      home: BlocProvider(
        // 3. Injeksi Repository ke Use Cases, lalu Use Cases ke BLoC
        create: (_) => MahasiswaBloc(
          getAllMahasiswa: GetAllMahasiswa(repo),
          addMahasiswa: AddMahasiswa(repo),
          updateMahasiswa: UpdateMahasiswa(repo),
          deleteMahasiswa: DeleteMahasiswa(repo),
        )..add(LoadMahasiswaEvent()), // 4. Pemuatan data otomatis di awal
        child: const MahasiswaPage(),
      ),
    );
  }
}
```
**Penjelasan Kode:**
- `main()` merakit komponen dari lapisan paling luar ke dalam (*Dependency Injection* manual):
  `LocalDataSource` $\rightarrow$ `RepositoryImpl` $\rightarrow$ bertipe kontrak `MahasiswaRepository` $\rightarrow$ `MyApp`.
- `MyApp` bergantung pada abstraksi `MahasiswaRepository` (menerapkan prinsip *Dependency Inversion*).
- `BlocProvider` menyediakan `MahasiswaBloc` ke widget tree di bawahnya (`MahasiswaPage`).
- `..add(LoadMahasiswaEvent())`: Mengirim event pemuatan awal begitu BLoC selesai dibuat.

---

## 5. BAB IV: Penjelasan Alur Kerja Data (Data Flow Trace)

Ilustrasi alur eksekusi saat pengguna menekan tombol **"Simpan"** pada dialog Tambah Mahasiswa:

```
[1. User Mengisi Form & Klik Simpan di MahasiswaPage]
                         │
                         ▼
[2. MahasiswaPage memicu event: AddMahasiswaEvent(mahasiswa)]
                         │
                         ▼
[3. MahasiswaBloc menerima AddMahasiswaEvent di on<AddMahasiswaEvent>]
                         │
                         ▼
[4. BLoC memanggil Use Case: AddMahasiswa(mahasiswa)]
                         │
                         ▼
[5. AddMahasiswa memanggil Repository: repo.addMahasiswa(mahasiswa)]
                         │
                         ▼
[6. MahasiswaRepositoryImpl mengonversi Entity -> MahasiswaModel.fromEntity(mahasiswa)]
                         │
                         ▼
[7. Repository meneruskan Model ke localDataSource.addMahasiswa(model)]
                         │
                         ▼
[8. MahasiswaLocalDataSourceImpl menyimpan objek ke List _storage]
                         │
                         ▼
[9. BLoC memanggil GetAllMahasiswa() untuk mengambil list data terbaru]
                         │
                         ▼
[10. BLoC memancarkan (*emit*) State baru: MahasiswaLoaded(list)]
                         │
                         ▼
[11. BlocBuilder di MahasiswaPage mendeteksi State baru & otomatis merender ulang ListView]
```

---

## 6. BAB V: Pengujian & Menjalankan Aplikasi

### 6.1 Uji Statis Kode (*Code Analysis*)
Pastikan tidak ada peringatan (*warning*) atau kesalahan sintaks:
```bash
flutter analyze lib/pertemuan04_clean_architecture
```
*Hasil yang diharapkan:* `No issues found!`

### 6.2 Menjalankan Aplikasi
Jalankan aplikasi ke target emulator atau browser:
```bash
flutter run -t lib/pertemuan04_clean_architecture/main.dart
```

### 6.3 Checklist Uji Fungsionalitas CRUD:
1. **Create (Tambah Data):**
   - Tekan tombol `+` (*FloatingActionButton*).
   - Masukkan NIM, Nama, Email, Prodi, dan IPK $\rightarrow$ Klik Simpan.
   - *Verifikasi:* Data mahasiswa langsung muncul di daftar `ListView`.
2. **Read (Tampil Data):**
   - *Verifikasi:* Seluruh data tampil lengkap (Nama, NIM, Prodi, Email, IPK).
3. **Update (Edit Data):**
   - Tekan ikon pensil pada salah satu item mahasiswa.
   - Ubah Nama atau IPK $\rightarrow$ Klik Simpan.
   - *Verifikasi:* Data mahasiswa pada item tersebut langsung terbarui.
4. **Delete (Hapus Data):**
   - Tekan ikon tempat sampah pada salah satu item mahasiswa.
   - *Verifikasi:* Item tersebut langsung terhapus dari daftar layar.

---

## 7. BAB VI: Tugas & Latihan Mandiri

Untuk menguji dan memperdalam pemahaman mengenai Clean Architecture:

1. **Latihan 1 (Validasi Input pada Entity/Use Case):**
   Tambahkan aturan bisnis pada use case `AddMahasiswa` agar nilai IPK tidak boleh lebih dari `4.0` atau kurang dari `0.0`. Jika tidak valid, lempar sebuah exception.
2. **Latihan 2 (Fitur Pencarian Mahasiswa):**
   - Buat Use Case baru: `SearchMahasiswa` di `domain/usecases/search_mahasiswa.dart`.
   - Tambahkan fungsi pencarian pada `MahasiswaRepository` dan `MahasiswaLocalDataSource`.
   - Tambahkan `SearchMahasiswaEvent` di `presentation/bloc/mahasiswa_event.dart`.
   - Tambahkan kolom pencarian (`TextField`) di atas `ListView` pada `MahasiswaPage`.
3. **Latihan 3 (Analisis Clean Architecture):**
   Jelaskan mengapa jika pada pertemuan berikutnya kita mengganti `MahasiswaLocalDataSource` dengan REST API (`MahasiswaRemoteDataSource`), file `mahasiswa_page.dart` dan `mahasiswa_bloc.dart` sama sekali tidak perlu diubah!

---

## 8. BAB VII: Kesimpulan

1. **Clean Architecture** memisahkan kode menjadi 3 lapisan independen: **Domain** (aturan bisnis), **Data** (penyimpanan & format data), dan **Presentation** (antarmuka & manajemen state).
2. **Domain Layer** adalah inti yang independen dari framework Flutter maupun database pihak ketiga.
3. **Model** bertanggung jawab atas serialisasi format data (`fromJson`, `toJson`), sedangkan **Entity** murni menyimpan atribut bisnis.
4. **Data Source** bertanggung jawab atas manipulasi data mentah, sedangkan **Repository** bertindak sebagai fasilitator tunggal (*Single Source of Truth*).
5. Arsitektur ini menjadikan aplikasi sangat **modular**, **mudah diuji secara unit testing**, dan **siap untuk diskalakan** ke penyimpanan database SQLite lokal maupun REST API server di pertemuan-pertemuan berikutnya.
