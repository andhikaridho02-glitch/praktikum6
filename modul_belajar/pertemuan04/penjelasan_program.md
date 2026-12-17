# Modul Belajar Pertemuan 04: Clean Architecture Lengkap (Model, DataSource, Repository, Use Case, & BLoC)

Dokumen ini berisi panduan dan penjelasan komprehensif mengenai implementasi **Clean Architecture** standar industri yang dipadukan dengan **BLoC Pattern (State Management)** pada materi **Pertemuan 04** di proyek `flutter_pemrograman_mobile_lanjut`.

Modul ini telah dilengkapi secara penuh dengan pemisahan **Entity vs Model** serta **Data Source (Local Data Source berbasis In-Memory List & Remote Data Source TODO)**.

---

## 1. Pendahuluan & Filosofi Clean Architecture

### Apa itu Clean Architecture?
**Clean Architecture** (dicetuskan oleh Robert C. Martin / *Uncle Bob*) dirancang agar kode aplikasi terbagi ke dalam lapisan-lapisan independen (*Separation of Concerns*). 

Kunci utamanya adalah **Dependency Rule**:
> Lapisan luar boleh mengetahui lapisan dalam, namun **lapisan dalam sama sekali tidak boleh mengenal lapisan luar**. Lapisan **Domain** adalah inti bisnis yang suci dari urusan UI, database, HTTP network, maupun framework Flutter.

```
+-----------------------------------------------------------------------+
|                         PRESENTATION LAYER                            |
|             (UI Pages, Widgets, BLoC: Event & State)                  |
+-----------------------------------+-----------------------------------+
                                    | memanggil (Use Cases)
                                    v
+-----------------------------------------------------------------------+
|                           DOMAIN LAYER                                |
|        (Business Entities, Use Cases, Repository Contracts)           |
+-----------------------------------+-----------------------------------+
                                    ^
                                    | diimplementasikan oleh
+-----------------------------------+-----------------------------------+
|                            DATA LAYER                                 |
|   (Repository Impl, Data Sources [Local & Remote], Data Models)       |
+-----------------------------------------------------------------------+
```

---

## 2. Mengapa Perlu Ada Bagian Model dan Data Source?

Banyak pemula yang mencampuradukkan data mentah langsung di dalam Repository atau memakai Entity langsung untuk urusan serialisasi JSON/Database. Clean Architecture memisahkan ini demi alasan penting:

### A. Perbedaan Entity vs Model
| Parameter | Entity (`domain/entities/`) | Model (`data/models/`) |
| :--- | :--- | :--- |
| **Layer** | **Domain Layer** (Inti) | **Data Layer** (Infrastruktur) |
| **Tujuan** | Merepresentasikan objek bisnis murni | Merepresentasikan format data mentah (JSON, DB Table, Cache) |
| **Ketergantungan** | Pure Dart, tidak peduli dari mana data berasal | Mewarisi Entity (`extends Entity`) dan mengurus serialisasi |
| **Fitur Khas** | Atribut bisnis, `copyWith`, validasi bisnis | `fromJson()`, `toJson()`, `fromEntity()`, `toEntity()` |

### B. Perbedaan Repository vs Data Source
1. **Data Source (`data/data_sources/`)**:
   - Bertanggung jawab atas operasi I/O tingkat rendah (*low-level operations*).
   - Melakukan interaksi langsung dengan media penyimpanan atau penyedia data:
     - **Local Data Source**: Membaca/menulis ke memori sementara (List), SQLite, Hive, atau SharedPreferences.
     - **Remote Data Source**: Memanggil API HTTP/REST via network (`http` atau `dio`).
2. **Repository Implementation (`data/repositories/`)**:
   - Bertindak sebagai **koordinator tunggal** (*Single Source of Truth*).
   - Memutuskan dari mana data diambil (misalnya: cek koneksi internet; jika online ambil dari Remote Data Source dan simpan salinannya ke Local Data Source; jika offline ambil dari Local Data Source).
   - Mengonversi `Model` (Data Layer) menjadi `Entity` (Domain Layer) sebelum diserahkan ke Use Case.

---

## 3. Struktur Direktori Proyek

Berikut susunan berkas lengkap di dalam `lib/pertemuan04_clean_architecture/`:

```
lib/pertemuan04_clean_architecture/
├── main.dart                                    # Entry point & Dependency Injection
├── domain/                                      # Layer 1: Domain (Aturan Bisnis Murni)
│   ├── entities/
│   │   └── mahasiswa.dart                       # Entity bisnis Mahasiswa
│   ├── repositories/
│   │   └── mahasiswa_repository.dart            # Kontrak antarmuka Repository
│   └── usecases/                                # Aksi spesifik bisnis
│       ├── get_all_mahasiswa.dart
│       ├── add_mahasiswa.dart
│       ├── update_mahasiswa.dart
│       └── delete_mahasiswa.dart
├── data/                                        # Layer 2: Data (Sumber & Pemrosesan Data)
│   ├── models/
│   │   └── mahasiswa_model.dart                 # Model konversi JSON/Entity
│   ├── data_sources/                            # Sumber data mentah
│   │   ├── mahasiswa_local_data_source.dart     # Penyimpanan lokal (In-Memory List)
│   │   └── mahasiswa_remote_data_source.dart    # Kerangka REST API (TODO pertemuan 06)
│   └── repositories/
│       └── mahasiswa_repository_impl.dart       # Implementasi Repository mengoordinasi DataSource
└── presentation/                                # Layer 3: Presentation (UI & State)
    ├── bloc/
    │   ├── mahasiswa_event.dart                 # Event interaksi user
    │   ├── mahasiswa_state.dart                 # State kondisi UI
    │   └── mahasiswa_bloc.dart                  # Logika pengolah state BLoC
    └── pages/
        └── mahasiswa_page.dart                  # Halaman tampilan Flutter
```

---

## 4. Bedah Rinci Kode Program

---

### A. DATA LAYER (`data/`)

#### 1. Model: `data/models/mahasiswa_model.dart`
Model mewarisi entitas bisnis `Mahasiswa` dan menambahkan fungsionalitas serialisasi data (*JSON/Map*) serta metode konversi bolak-balik antara *Entity* dan *Model*.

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

  /// Mengubah format JSON/Map menjadi MahasiswaModel
  factory MahasiswaModel.fromJson(Map<String, dynamic> json) {
    return MahasiswaModel(
      nim: json['nim'] as String,
      nama: json['nama'] as String,
      email: json['email'] as String,
      prodi: json['prodi'] as String,
      ipk: (json['ipk'] as num).toDouble(),
    );
  }

  /// Mengubah instance MahasiswaModel menjadi format JSON/Map
  Map<String, dynamic> toJson() {
    return {
      'nim': nim,
      'nama': nama,
      'email': email,
      'prodi': prodi,
      'ipk': ipk,
    };
  }

  /// Mengonversi Entity (Domain) ke Model (Data)
  factory MahasiswaModel.fromEntity(Mahasiswa entity) {
    return MahasiswaModel(
      nim: entity.nim,
      nama: entity.nama,
      email: entity.email,
      prodi: entity.prodi,
      ipk: entity.ipk,
    );
  }

  /// Mengonversi Model (Data) ke Entity (Domain)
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

* **Keunggulan**: Jika ada perubahan struktur JSON dari API atau kolom database di masa mendatang, cukup ubah `MahasiswaModel`, sedangkan kode bisnis di domain layer tetap bersih dan aman.

---

#### 2. Local Data Source: `data/data_sources/mahasiswa_local_data_source.dart`
Bertanggung jawab atas manipulasi data di tingkat lokal. Sesuai tahapan belajar Pertemuan 04, penyimpanan lokal ini masih menggunakan **In-Memory List** sebelum berlanjut ke database persisten (SQLite/Hive).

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

* **Penjelasan**:
  - `MahasiswaLocalDataSource`: Antarmuka abstrak agar implementasi mudah di-mock pada saat pengujian unit (*Unit Test*).
  - `_storage`: Menyimpan daftar objek `MahasiswaModel`.
  - `List.unmodifiable(_storage)`: Mencegah manipulasi eksternal secara langsung tanpa melalui method yang disediakan.

---

#### 3. Remote Data Source: `data/data_sources/mahasiswa_remote_data_source.dart`
Disediakan sebagai kerangka antarmuka dan penanda (**TODO**) untuk persiapan integrasi REST API server di Pertemuan 06.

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

---

#### 4. Repository Implementation: `data/repositories/mahasiswa_repository_impl.dart`
Mengimplementasikan kontrak `MahasiswaRepository` dari Domain Layer dan mendelegasikan tugas I/O ke `MahasiswaLocalDataSource`.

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

* **Peran Kunci**:
  - Mengonversi `Mahasiswa` (Entity) ke `MahasiswaModel` (Model) saat data akan disimpan ke DataSource: `MahasiswaModel.fromEntity(mahasiswa)`.
  - Mengembalikan `List<Mahasiswa>` ke Domain/BLoC tanpa membocorkan tipe data internal `MahasiswaModel`.

---

### B. DOMAIN LAYER (`domain/`)

Lapisan independen aturan bisnis.

#### 1. Entity: `domain/entities/mahasiswa.dart`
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

#### 2. Repository Contract: `domain/repositories/mahasiswa_repository.dart`
```dart
import '../entities/mahasiswa.dart';

abstract class MahasiswaRepository {
  List<Mahasiswa> getAllMahasiswa();
  void addMahasiswa(Mahasiswa mahasiswa);
  void updateMahasiswa(String nim, Mahasiswa mahasiswa);
  void deleteMahasiswa(String nim);
}
```

#### 3. Use Cases: `domain/usecases/`
Setiap usecase memegang satu tugas spesifik (*Single Responsibility*):
- `GetAllMahasiswa`: memanggil `repository.getAllMahasiswa()`
- `AddMahasiswa`: memanggil `repository.addMahasiswa(mahasiswa)`
- `UpdateMahasiswa`: memanggil `repository.updateMahasiswa(nim, mahasiswa)`
- `DeleteMahasiswa`: memanggil `repository.deleteMahasiswa(nim)`

---

### C. PRESENTATION LAYER (`presentation/`)

#### 1. Event: `presentation/bloc/mahasiswa_event.dart`
Mendefinisikan aksi pengguna:
- `LoadMahasiswaEvent`: memuat daftar mahasiswa
- `AddMahasiswaEvent`: menambah mahasiswa
- `UpdateMahasiswaEvent`: memperbarui mahasiswa berdasarkan `nim`
- `DeleteMahasiswaEvent`: menghapus mahasiswa berdasarkan `nim`

#### 2. State: `presentation/bloc/mahasiswa_state.dart`
Mendefinisikan kondisi tampilan UI:
- `MahasiswaInitial`: kondisi awal
- `MahasiswaLoading`: kondisi saat memuat
- `MahasiswaLoaded`: membawa `List<Mahasiswa>` untuk ditampilkan
- `MahasiswaError`: membawa pesan error

#### 3. BLoC: `presentation/bloc/mahasiswa_bloc.dart`
```dart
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

#### 4. UI: `presentation/pages/mahasiswa_page.dart`
- Menggunakan `BlocBuilder<MahasiswaBloc, MahasiswaState>` untuk menampilkan `CircularProgressIndicator`, pesan kosong, atau `ListView.builder`.
- Dialog form `_showForm` untuk input data baru maupun edit data yang ada.
- Tombol aksi hapus dan edit di setiap item `ListTile`.

---

### D. MAIN ENTRY POINT & DEPENDENCY INJECTION (`main.dart`)

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_pemrograman_mobile_lanjut/pertemuan04_clean_architecture/data/data_sources/mahasiswa_local_data_source.dart';
import 'package:flutter_pemrograman_mobile_lanjut/pertemuan04_clean_architecture/data/repositories/mahasiswa_repository_impl.dart';
import 'package:flutter_pemrograman_mobile_lanjut/pertemuan04_clean_architecture/domain/usecases/add_mahasiswa.dart';
import 'package.../delete_mahasiswa.dart';
import 'package.../get_all_mahasiswa.dart';
import 'package.../update_mahasiswa.dart';
import 'package.../mahasiswa_bloc.dart';
import 'package.../mahasiswa_event.dart';
import 'package.../mahasiswa_page.dart';

void main() {
  // 1. Instansiasi Data Source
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
        )..add(LoadMahasiswaEvent()),
        child: const MahasiswaPage(),
      ),
    );
  }
}
```

---

## 5. Diagram Alur Data Lengkap (End-to-End Data Flow)

Berikut gambaran alur saat user menekan tombol **Simpan** pada form dialog tambah mahasiswa:

```
[1. User menekan 'Simpan' pada Dialog]
                     │
                     ▼
[2. MahasiswaPage memicu AddMahasiswaEvent(Mahasiswa entity)]
                     │
                     ▼
[3. MahasiswaBloc menerima event di on<AddMahasiswaEvent>]
                     │
                     ▼
[4. BLoC memanggil Use Case: AddMahasiswa(entity)]
                     │
                     ▼
[5. AddMahasiswa memanggil Repository: MahasiswaRepository.addMahasiswa(entity)]
                     │
                     ▼
[6. MahasiswaRepositoryImpl mengonversi Entity -> MahasiswaModel]
                     │
                     ▼
[7. Repository meneruskan MahasiswaModel ke MahasiswaLocalDataSource.addMahasiswa(model)]
                     │
                     ▼
[8. MahasiswaLocalDataSourceImpl menambahkan model ke List _storage]
                     │
                     ▼
[9. BLoC memanggil GetAllMahasiswa() -> Repository -> DataSource]
                     │
                     ▼
[10. BLoC meng-emit State: MahasiswaLoaded(List<Mahasiswa>)]
                     │
                     ▼
[11. BlocBuilder di MahasiswaPage mendeteksi State baru & merender ulang ListView]
```

---

## 6. Keunggulan Arsitektur Ini

1. **Independensi Penuh**:
   Jika pada pertemuan berikutnya Anda ingin beralih dari In-Memory List ke SQLite atau REST API:
   - **TIDAK PERLU** menyentuh `mahasiswa_page.dart` (UI).
   - **TIDAK PERLU** menyentuh `mahasiswa_bloc.dart` (BLoC).
   - **TIDAK PERLU** menyentuh `domain/` (Entities & Use Cases).
   - Anda hanya cukup mengimplementasikan `MahasiswaRemoteDataSource` atau mengganti `MahasiswaLocalDataSource` dengan implementasi SQLite/Hive.
2. **Keterujian Tinggi (*Testability*)**:
   Setiap komponen (Use Case, Repository, Data Source, BLoC) dapat diuji secara mandiri (*Unit Test*) dengan teknik mocking tanpa perlu menjalankan emulator.
3. **Standar Industri**:
   Pola pembagian ini adalah pola resmi dan paling banyak dipakai dalam pengembangan aplikasi Flutter skala menengah hingga enterprise.
