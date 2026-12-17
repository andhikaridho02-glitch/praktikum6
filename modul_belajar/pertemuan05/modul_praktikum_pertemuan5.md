# MODUL PRAKTIKUM: PERTEMUAN 05
## Arsitektur Perangkat Lunak Modern: Clean Architecture Lanjut (Dual Data Source: In-Memory List & REST API + BLoC + Equatable)
**Mata Kuliah:** Pemrograman Mobile Lanjut  
**Platform:** Flutter / Dart / Node.js Express / MySQL  

---

## DAFTAR ISI
1. [Tujuan Pembelajaran](#1-tujuan-pembelajaran)
2. [BAB I: Landasan Teori & Konsep Pendukung](#2-bab-i-landasan-teori--konsep-pendukung)
   - [1.1 Evolusi dari Pertemuan 04 ke Pertemuan 05](#11-evolusi-dari-pertemuan-04-ke-pertemuan-05)
   - [1.2 Penerapan Dependency Inversion Principle (DIP)](#12-penerapan-dependency-inversion-principle-dip)
   - [1.3 Mengapa Asinkron (Future & async/await)?](#13-mengapa-asinkron-future--asyncawait)
   - [1.4 Optimasi Value Equality dengan Equatable](#14-optimasi-value-equality-dengan-equatable)
   - [1.5 Arsitektur Client-Server (Flutter & Express.js)](#15-arsitektur-client-server-flutter--expressjs)
3. [BAB II: Struktur Proyek & Persiapan Lingkungan](#3-bab-ii-struktur-proyek--persiapan-lingkungan)
   - [2.1 Konfigurasi Dependensi (pubspec.yaml)](#21-konfigurasi-dependensi-pubspecyaml)
   - [2.2 Pemisahan Folder API dan Flutter](#22-pemisahan-folder-api-dan-flutter)
4. [BAB III: Kode Lengkap Setiap Lapisan](#4-bab-iii-kode-lengkap-setiap-lapisan)
   - [3.1 Lapisan Domain](#31-lapisan-domain)
   - [3.2 Lapisan Data](#32-lapisan-data)
   - [3.3 Lapisan Presentation (UI & BLoC)](#33-lapisan-presentation-ui--bloc)
   - [3.4 Titik Masuk (main.dart)](#34-titik-masuk-maindart)
   - [3.5 Backend API (kampus-api)](#35-backend-api-kampus-api)
5. [BAB IV: Penjelasan Alur Kerja Data (Data Flow Trace)](#5-bab-iv-penjelasan-alur-kerja-data-data-flow-trace)
6. [BAB V: Pengujian & Menjalankan Aplikasi](#6-bab-v-pengujian--menjalankan-aplikasi)
   - [5.1 Pengujian Backend via Postman](#51-pengujian-backend-via-postman)
   - [5.2 Pengujian Frontend Flutter](#52-pengujian-frontend-flutter)
7. [BAB VI: Tugas & Latihan Mandiri](#7-bab-vi-tugas--latihan-mandiri)
8. [BAB VII: Kesimpulan](#8-bab-vii-kesimpulan)

---

## 1. Tujuan Pembelajaran

Setelah menyelesaikan modul praktikum ini, mahasiswa diharapkan mampu:
1. Memahami penerapan **Dependency Inversion Principle (DIP)** pada Clean Architecture dengan menghubungkan lebih dari satu jenis Data Source.
2. Mengubah kontrak dan alur data dari operasi sinkron menjadi **asinkron (`Future` & `async/await`)** tanpa mengubah tata letak antarmuka (UI).
3. Mengoptimalkan performa manajemen state BLoC menggunakan pustaka **`Equatable`** untuk perbandingan nilai (*value equality*).
4. Menghubungkan aplikasi mobile Flutter dengan **RESTful API** berbasis Node.js Express dan database MySQL.
5. Membuktikan fleksibilitas Clean Architecture dengan berganti sumber data (In-Memory List ke REST API) hanya melalui konfigurasi *Dependency Injection* di `main.dart`.

---

## 2. BAB I: Landasan Teori & Konsep Pendukung

### 1.1 Evolusi dari Pertemuan 04 ke Pertemuan 05
Pada **Pertemuan 04**, data disimpan di dalam memori RAM (`List<MahasiswaModel>`) sehingga data akan hilang setiap kali aplikasi ditutup atau di-restart.

Pada **Pertemuan 05**, kita melangkah ke arsitektur tingkat lanjut:
* Kita mempertahankan Data Model (`MahasiswaModel`) dan seluruh struktur Clean Architecture dari Pertemuan 04.
* Kita mengaktifkan `MahasiswaRemoteDataSource` yang berkomunikasi ke REST API server.
* Kita mempertahankan **tampilan antarmuka (`mahasiswa_page.dart`) 100% sama** agar mahasiswa dapat fokus memahami perubahan di lapisan arsitektur data dan logika.

### 1.2 Penerapan Dependency Inversion Principle (DIP)
DIP menyatakan bahwa kelas tingkat tinggi (seperti `MahasiswaRepositoryImpl`) tidak boleh secara kaku membuat instansi kelas tingkat rendah (`new MahasiswaLocalDataSourceImpl()`). Sebagai gantinya, Repository menerima abstraksi:
```dart
class MahasiswaRepositoryImpl implements MahasiswaRepository {
  final MahasiswaDataSource dataSource; // Abstraksi!

  MahasiswaRepositoryImpl({required this.dataSource});
  ...
}
```
Dengan cara ini, Repository dapat diisi oleh `MahasiswaLocalDataSourceImpl` (untuk penyimpanan lokal) maupun `MahasiswaRemoteDataSourceImpl` (untuk koneksi API server).

### 1.3 Mengapa Asinkron (Future & async/await)?
Akses jaringan (*network access*) membutuhkan waktu tidak terduga karena tergantung pada sinyal, jarak server, dan kecepatan internet. Jika pemanggilan fungsi dilakukan secara sinkron (*blocking*), UI Flutter akan macet (*lag* atau *freeze*). Dengan mengubah kontrak repository dan use case menjadi `Future<T>`, proses pemanggilan data berjalan di latar belakang (*background task*), dan UI tetap responsif.

### 1.4 Optimasi Value Equality dengan Equatable
Secara bawaan di Dart, dua instansiasi objek berbeda yang memiliki atribut sama dianggap **tidak sama** karena alamat memorinya berbeda (*reference equality*):
```dart
MahasiswaEvent a = LoadMahasiswaEvent();
MahasiswaEvent b = LoadMahasiswaEvent();
print(a == b); // Menghasilkan FALSE jika tanpa Equatable
```
Dengan mewarisi kelas `Equatable` dan mendefinisikan `props`, Dart membandingkan isi nilai atribut (*value equality*):
```dart
print(a == b); // Menghasilkan TRUE dengan Equatable
```
Hal ini mencegah BLoC memicu proses render ulang widget (*rebuild*) jika event atau state yang dikirim memiliki data yang sama persis.

---

## 3. BAB II: Struktur Proyek & Persiapan Lingkungan

### 2.1 Konfigurasi Dependensi (`pubspec.yaml`)
Tambahkan dependensi berikut pada file `pubspec.yaml`:
```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  flutter_bloc: ^8.0.1
  equatable: ^2.0.7
  http: ^1.5.0
```
Jalankan perintah `flutter pub get`.

### 2.2 Pemisahan Folder API dan Flutter
Struktur direktori dipisahkan agar modul backend dapat dijalankan secara terpisah dari aplikasi Flutter:

```
lib/pertemuan05_clean_architecture/
├── kampus-api/                               # Backend RESTful API (Node.js + MySQL)
│   ├── server.js
│   ├── db.js
│   ├── database.sql
│   ├── routes/mahasiswa.js
│   └── package.json
│
└── pertemuan05_clean_architecture/           # Aplikasi Mobile Flutter
    ├── domain/                               # Domain Layer
    │   ├── entities/mahasiswa.dart
    │   ├── repositories/mahasiswa_repository.dart
    │   └── usecases/
    │       ├── get_all_mahasiswa.dart
    │       ├── add_mahasiswa.dart
    │       ├── update_mahasiswa.dart
    │       └── delete_mahasiswa.dart
    ├── data/                                 # Data Layer
    │   ├── models/mahasiswa_model.dart
    │   ├── data_sources/
    │   │   ├── mahasiswa_data_source.dart
    │   │   ├── mahasiswa_local_data_source.dart
    │   │   └── mahasiswa_remote_data_source.dart
    │   └── repositories/
    │       └── mahasiswa_repository_impl.dart
    ├── presentation/                         # Presentation Layer
    │   ├── bloc/
    │   │   ├── mahasiswa_bloc.dart
    │   │   ├── mahasiswa_event.dart
    │   │   └── mahasiswa_state.dart
    │   └── pages/
    │       └── mahasiswa_page.dart
    └── main.dart
```

---

## 4. BAB III: Kode Lengkap Setiap Lapisan

### 3.1 Lapisan Domain

#### 1. Entity (`domain/entities/mahasiswa.dart`)
```dart
import 'package:equatable/equatable.dart';

class Mahasiswa extends Equatable {
  final String nim;
  final String nama;
  final String email;
  final String prodi;
  final double ipk;

  const Mahasiswa({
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

  @override
  List<Object?> get props => [nim, nama, email, prodi, ipk];
}
```

#### 2. Kontrak Repository (`domain/repositories/mahasiswa_repository.dart`)
```dart
import '../entities/mahasiswa.dart';

abstract class MahasiswaRepository {
  Future<List<Mahasiswa>> getAllMahasiswa();
  Future<void> addMahasiswa(Mahasiswa mahasiswa);
  Future<void> updateMahasiswa(String nim, Mahasiswa mahasiswa);
  Future<void> deleteMahasiswa(String nim);
}
```

#### 3. Use Cases (`domain/usecases/`)
* **`get_all_mahasiswa.dart`**:
  ```dart
  import '../entities/mahasiswa.dart';
  import '../repositories/mahasiswa_repository.dart';

  class GetAllMahasiswa {
    final MahasiswaRepository repository;
    GetAllMahasiswa(this.repository);

    Future<List<Mahasiswa>> call() async => repository.getAllMahasiswa();
  }
  ```
* **`add_mahasiswa.dart`**:
  ```dart
  import '../entities/mahasiswa.dart';
  import '../repositories/mahasiswa_repository.dart';

  class AddMahasiswa {
    final MahasiswaRepository repository;
    AddMahasiswa(this.repository);

    Future<void> call(Mahasiswa mahasiswa) async => repository.addMahasiswa(mahasiswa);
  }
  ```
* **`update_mahasiswa.dart`**:
  ```dart
  import '../entities/mahasiswa.dart';
  import '../repositories/mahasiswa_repository.dart';

  class UpdateMahasiswa {
    final MahasiswaRepository repository;
    UpdateMahasiswa(this.repository);

    Future<void> call(String nim, Mahasiswa mahasiswa) async =>
        repository.updateMahasiswa(nim, mahasiswa);
  }
  ```
* **`delete_mahasiswa.dart`**:
  ```dart
  import '../repositories/mahasiswa_repository.dart';

  class DeleteMahasiswa {
    final MahasiswaRepository repository;
    DeleteMahasiswa(this.repository);

    Future<void> call(String nim) async => repository.deleteMahasiswa(nim);
  }
  ```

---

### 3.2 Lapisan Data

#### 4. Model Data (`data/models/mahasiswa_model.dart`)
```dart
import '../../domain/entities/mahasiswa.dart';

class MahasiswaModel extends Mahasiswa {
  const MahasiswaModel({
    required super.nim,
    required super.nama,
    required super.email,
    required super.prodi,
    required super.ipk,
  });

  factory MahasiswaModel.fromJson(Map<String, dynamic> json) {
    return MahasiswaModel(
      nim: json['nim']?.toString() ?? '',
      nama: json['nama']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      prodi: json['prodi']?.toString() ?? '',
      ipk: json['ipk'] is num
          ? (json['ipk'] as num).toDouble()
          : double.tryParse(json['ipk']?.toString() ?? '0') ?? 0.0,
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

#### 5. Interface Data Source (`data/data_sources/mahasiswa_data_source.dart`)
```dart
import '../models/mahasiswa_model.dart';

abstract class MahasiswaDataSource {
  Future<List<MahasiswaModel>> getAllMahasiswa();
  Future<void> addMahasiswa(MahasiswaModel mahasiswa);
  Future<void> updateMahasiswa(String nim, MahasiswaModel mahasiswa);
  Future<void> deleteMahasiswa(String nim);
}
```

#### 6. Local Data Source (`data/data_sources/mahasiswa_local_data_source.dart`)
```dart
import '../models/mahasiswa_model.dart';
import 'mahasiswa_data_source.dart';

abstract class MahasiswaLocalDataSource implements MahasiswaDataSource {}

class MahasiswaLocalDataSourceImpl implements MahasiswaLocalDataSource {
  final List<MahasiswaModel> _storage = [
    const MahasiswaModel(
      nim: "220101",
      nama: "Ahmad Dahlan (Local)",
      email: "ahmad@kampus.ac.id",
      prodi: "Teknik Informatika",
      ipk: 3.85,
    ),
    const MahasiswaModel(
      nim: "220102",
      nama: "Siti Nurhaliza (Local)",
      email: "siti@kampus.ac.id",
      prodi: "Sistem Informasi",
      ipk: 3.90,
    ),
  ];

  @override
  Future<List<MahasiswaModel>> getAllMahasiswa() async {
    await Future.delayed(const Duration(milliseconds: 50));
    return List.unmodifiable(_storage);
  }

  @override
  Future<void> addMahasiswa(MahasiswaModel mahasiswa) async {
    _storage.add(mahasiswa);
  }

  @override
  Future<void> updateMahasiswa(String nim, MahasiswaModel mahasiswa) async {
    final index = _storage.indexWhere((m) => m.nim == nim);
    if (index != -1) _storage[index] = mahasiswa;
  }

  @override
  Future<void> deleteMahasiswa(String nim) async {
    _storage.removeWhere((m) => m.nim == nim);
  }
}
```

#### 7. Remote Data Source (`data/data_sources/mahasiswa_remote_data_source.dart`)
```dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/mahasiswa_model.dart';
import 'mahasiswa_data_source.dart';

abstract class MahasiswaRemoteDataSource implements MahasiswaDataSource {}

class MahasiswaRemoteDataSourceImpl implements MahasiswaRemoteDataSource {
  final String baseUrl;
  final http.Client client;

  MahasiswaRemoteDataSourceImpl({
    this.baseUrl = "http://localhost:3000/api/mahasiswa",
    http.Client? client,
  }) : client = client ?? http.Client();

  String _extractError(http.Response response, String defaultMsg) {
    try {
      final body = jsonDecode(response.body);
      if (body is Map && body.containsKey('error')) return body['error'].toString();
      if (body is Map && body.containsKey('message')) return body['message'].toString();
    } catch (_) {}
    return "$defaultMsg (Status: ${response.statusCode})";
  }

  @override
  Future<List<MahasiswaModel>> getAllMahasiswa() async {
    http.Response response;
    try {
      response = await client.get(Uri.parse(baseUrl)).timeout(const Duration(seconds: 5));
    } catch (e) {
      throw Exception("Gagal terhubung ke REST API ($baseUrl).\nPastikan backend kampus-api sudah berjalan.");
    }

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((item) => MahasiswaModel.fromJson(item as Map<String, dynamic>)).toList();
    }
    throw Exception(_extractError(response, "Gagal memuat data"));
  }

  @override
  Future<void> addMahasiswa(MahasiswaModel mahasiswa) async {
    http.Response response;
    try {
      response = await client.post(
        Uri.parse(baseUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(mahasiswa.toJson()),
      ).timeout(const Duration(seconds: 5));
    } catch (e) {
      throw Exception("Gagal terhubung ke REST API ($baseUrl): $e");
    }

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(_extractError(response, "Gagal menambahkan data"));
    }
  }

  @override
  Future<void> updateMahasiswa(String nim, MahasiswaModel mahasiswa) async {
    http.Response response;
    try {
      response = await client.put(
        Uri.parse("$baseUrl/$nim"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(mahasiswa.toJson()),
      ).timeout(const Duration(seconds: 5));
    } catch (e) {
      throw Exception("Gagal terhubung ke REST API ($baseUrl): $e");
    }

    if (response.statusCode != 200) {
      throw Exception(_extractError(response, "Gagal memperbarui data"));
    }
  }

  @override
  Future<void> deleteMahasiswa(String nim) async {
    http.Response response;
    try {
      response = await client.delete(Uri.parse("$baseUrl/$nim")).timeout(const Duration(seconds: 5));
    } catch (e) {
      throw Exception("Gagal terhubung ke REST API ($baseUrl): $e");
    }

    if (response.statusCode != 200) {
      throw Exception(_extractError(response, "Gagal menghapus data"));
    }
  }
}
```

#### 8. Repository Implementation (`data/repositories/mahasiswa_repository_impl.dart`)
```dart
import '../../domain/entities/mahasiswa.dart';
import '../../domain/repositories/mahasiswa_repository.dart';
import '../data_sources/mahasiswa_data_source.dart';
import '../models/mahasiswa_model.dart';

class MahasiswaRepositoryImpl implements MahasiswaRepository {
  final MahasiswaDataSource dataSource;

  MahasiswaRepositoryImpl({required this.dataSource});

  @override
  Future<List<Mahasiswa>> getAllMahasiswa() async {
    final models = await dataSource.getAllMahasiswa();
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<void> addMahasiswa(Mahasiswa mahasiswa) async {
    await dataSource.addMahasiswa(MahasiswaModel.fromEntity(mahasiswa));
  }

  @override
  Future<void> updateMahasiswa(String nim, Mahasiswa mahasiswa) async {
    await dataSource.updateMahasiswa(nim, MahasiswaModel.fromEntity(mahasiswa));
  }

  @override
  Future<void> deleteMahasiswa(String nim) async {
    await dataSource.deleteMahasiswa(nim);
  }
}
```

---

### 3.3 Lapisan Presentation (UI & BLoC)

#### 9. Event (`presentation/bloc/mahasiswa_event.dart`)
```dart
import 'package:equatable/equatable.dart';
import '../../domain/entities/mahasiswa.dart';

abstract class MahasiswaEvent extends Equatable {
  const MahasiswaEvent();
  @override
  List<Object?> get props => [];
}

class LoadMahasiswaEvent extends MahasiswaEvent {}

class AddMahasiswaEvent extends MahasiswaEvent {
  final Mahasiswa mahasiswa;
  const AddMahasiswaEvent(this.mahasiswa);
  @override
  List<Object?> get props => [mahasiswa];
}

class UpdateMahasiswaEvent extends MahasiswaEvent {
  final String nim;
  final Mahasiswa mahasiswa;
  const UpdateMahasiswaEvent(this.nim, this.mahasiswa);
  @override
  List<Object?> get props => [nim, mahasiswa];
}

class DeleteMahasiswaEvent extends MahasiswaEvent {
  final String nim;
  const DeleteMahasiswaEvent(this.nim);
  @override
  List<Object?> get props => [nim];
}
```

#### 10. State (`presentation/bloc/mahasiswa_state.dart`)
```dart
import 'package:equatable/equatable.dart';
import '../../domain/entities/mahasiswa.dart';

abstract class MahasiswaState extends Equatable {
  const MahasiswaState();
  @override
  List<Object?> get props => [];
}

class MahasiswaInitial extends MahasiswaState {}
class MahasiswaLoading extends MahasiswaState {}

class MahasiswaLoaded extends MahasiswaState {
  final List<Mahasiswa> mahasiswaList;
  const MahasiswaLoaded(this.mahasiswaList);
  @override
  List<Object?> get props => [mahasiswaList];
}

class MahasiswaError extends MahasiswaState {
  final String message;
  const MahasiswaError(this.message);
  @override
  List<Object?> get props => [message];
}
```

#### 11. BLoC (`presentation/bloc/mahasiswa_bloc.dart`)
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
    on<LoadMahasiswaEvent>((event, emit) async {
      emit(MahasiswaLoading());
      try {
        final data = await getAllMahasiswa();
        emit(MahasiswaLoaded(data));
      } catch (e) {
        emit(MahasiswaError(e.toString().replaceAll("Exception: ", "")));
      }
    });

    on<AddMahasiswaEvent>((event, emit) async {
      emit(MahasiswaLoading());
      try {
        await addMahasiswa(event.mahasiswa);
        final data = await getAllMahasiswa();
        emit(MahasiswaLoaded(data));
      } catch (e) {
        emit(MahasiswaError(e.toString().replaceAll("Exception: ", "")));
      }
    });

    on<UpdateMahasiswaEvent>((event, emit) async {
      emit(MahasiswaLoading());
      try {
        await updateMahasiswa(event.nim, event.mahasiswa);
        final data = await getAllMahasiswa();
        emit(MahasiswaLoaded(data));
      } catch (e) {
        emit(MahasiswaError(e.toString().replaceAll("Exception: ", "")));
      }
    });

    on<DeleteMahasiswaEvent>((event, emit) async {
      emit(MahasiswaLoading());
      try {
        await deleteMahasiswa(event.nim);
        final data = await getAllMahasiswa();
        emit(MahasiswaLoaded(data));
      } catch (e) {
        emit(MahasiswaError(e.toString().replaceAll("Exception: ", "")));
      }
    });
  }
}
```

#### 12. Halaman UI (`presentation/pages/mahasiswa_page.dart`)
*(Tampilan layout sama persis 100% dengan Pertemuan 04)*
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
              return const Center(child: Text("Belum ada data. Tekan + untuk menambah."));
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
                        onPressed: () => _showForm(context, bloc, mhs: mhs),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => bloc.add(DeleteMahasiswaEvent(mhs.nim)),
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
              TextField(controller: nimCtrl, decoration: const InputDecoration(labelText: "NIM")),
              TextField(controller: namaCtrl, decoration: const InputDecoration(labelText: "Nama")),
              TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: "Email")),
              TextField(controller: prodiCtrl, decoration: const InputDecoration(labelText: "Prodi")),
              TextField(
                controller: ipkCtrl,
                decoration: const InputDecoration(labelText: "IPK"),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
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

---

### 3.4 Titik Masuk (`main.dart`)
```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// ignore: unused_import
import 'data/data_sources/mahasiswa_local_data_source.dart';
// ignore: unused_import
import 'data/data_sources/mahasiswa_remote_data_source.dart';
import 'data/repositories/mahasiswa_repository_impl.dart';
import 'domain/repositories/mahasiswa_repository.dart';
import 'domain/usecases/add_mahasiswa.dart';
import 'domain/usecases/delete_mahasiswa.dart';
import 'domain/usecases/get_all_mahasiswa.dart';
import 'domain/usecases/update_mahasiswa.dart';
import 'presentation/bloc/mahasiswa_bloc.dart';
import 'presentation/bloc/mahasiswa_event.dart';
import 'presentation/pages/mahasiswa_page.dart';

void main() {
  // ===========================================================================
  // CARA MEMILIH SUMBER DATA:
  // Cukup aktifkan salah satu baris di bawah ini:
  // ===========================================================================

  // OPSI 1: Gunakan Data Lokal (In-Memory List seperti Pertemuan 04)
  // final dataSource = MahasiswaLocalDataSourceImpl();

  // OPSI 2: Gunakan REST API Server (seperti Pertemuan 06)
  final dataSource = MahasiswaRemoteDataSourceImpl();

  // ===========================================================================

  final MahasiswaRepository repo = MahasiswaRepositoryImpl(
    dataSource: dataSource,
  );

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

### 3.5 Backend API (`kampus-api/`)

#### Database Schema (`database.sql`)
```sql
CREATE DATABASE IF NOT EXISTS pmo2024api;
USE pmo2024api;

CREATE TABLE IF NOT EXISTS mahasiswa (
  nim VARCHAR(20) NOT NULL PRIMARY KEY,
  nama VARCHAR(100) NOT NULL,
  email VARCHAR(100) NOT NULL,
  prodi VARCHAR(100) NOT NULL,
  ipk DECIMAL(3, 2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO mahasiswa (nim, nama, email, prodi, ipk) VALUES
('220101', 'Ahmad Dahlan (Server API)', 'ahmad@kampus.ac.id', 'Informatika', 3.85),
('220102', 'Siti Nurhaliza (Server API)', 'siti@kampus.ac.id', 'Sistem Informasi', 3.90)
ON DUPLICATE KEY UPDATE nama=VALUES(nama);
```

#### Database Connector (`db.js`)
```javascript
import mysql from "mysql2";

const db = mysql.createConnection({
  host: "localhost",
  user: "root",
  password: "",
  database: "pmo2024api",
});

db.connect((err) => {
  if (err) console.error("Database connection failed:", err.message);
  else console.log("Connected to MySQL database.");
});

export default db;
```

#### Routes (`routes/mahasiswa.js`)
```javascript
import express from "express";
import db from "../db.js";

const router = express.Router();

router.get("/", (req, res) => {
  db.query("SELECT * FROM mahasiswa", (err, results) => {
    if (err) return res.status(500).json({ error: err.message });
    res.json(results);
  });
});

router.post("/", (req, res) => {
  const { nim, nama, email, prodi, ipk } = req.body;
  const sql = "INSERT INTO mahasiswa (nim, nama, email, prodi, ipk) VALUES (?, ?, ?, ?, ?)";
  db.query(sql, [nim, nama, email, prodi, ipk], (err) => {
    if (err) {
      if (err.code === "ER_DUP_ENTRY") {
        return res.status(409).json({ error: `NIM '${nim}' sudah terdaftar di database!` });
      }
      return res.status(500).json({ error: err.message });
    }
    res.json({ message: "Mahasiswa added successfully" });
  });
});

router.put("/:nim", (req, res) => {
  const { nim } = req.params;
  const { nama, email, prodi, ipk } = req.body;
  const sql = "UPDATE mahasiswa SET nama=?, email=?, prodi=?, ipk=? WHERE nim=?";
  db.query(sql, [nama, email, prodi, ipk, nim], (err, result) => {
    if (err) return res.status(500).json({ error: err.message });
    if (result.affectedRows === 0) return res.status(404).json({ message: "Mahasiswa not found" });
    res.json({ message: "Mahasiswa updated successfully" });
  });
});

router.delete("/:nim", (req, res) => {
  const { nim } = req.params;
  db.query("DELETE FROM mahasiswa WHERE nim = ?", [nim], (err, result) => {
    if (err) return res.status(500).json({ error: err.message });
    if (result.affectedRows === 0) return res.status(404).json({ message: "Mahasiswa not found" });
    res.json({ message: "Mahasiswa deleted successfully" });
  });
});

export default router;
```

#### Express Server (`server.js`)
```javascript
import express from "express";
import bodyParser from "body-parser";
import cors from "cors";
import mahasiswaRoutes from "./routes/mahasiswa.js";

const app = express();
const PORT = 3000;

app.use(cors());
app.use(bodyParser.json());
app.use("/api/mahasiswa", mahasiswaRoutes);

app.get("/", (req, res) => {
  res.send("RESTful API Mahasiswa Pertemuan 05 berjalan 🚀");
});

app.listen(PORT, () => {
  console.log(`Server running at http://localhost:${PORT}`);
});
```

---

## 5. BAB IV: Penjelasan Alur Kerja Data (Data Flow Trace)

Ketika tombol **"Simpan"** pada form dialog ditekan:
1. **Presentation (UI)**: Membuat objek Entity `Mahasiswa` dan mengirim event:
   ```dart
   bloc.add(AddMahasiswaEvent(mahasiswa));
   ```
2. **Presentation (BLoC)**: Menerima event, memancarkan state `MahasiswaLoading()`, lalu mengeksekusi use case:
   ```dart
   await addMahasiswa(event.mahasiswa);
   ```
3. **Domain (Use Case)**: Memanggil kontrak method pada Repository:
   ```dart
   repository.addMahasiswa(mahasiswa);
   ```
4. **Data (Repository Impl)**: Mengonversi Entity `Mahasiswa` menjadi `MahasiswaModel` lalu menyerahkan ke Data Source yang aktif:
   ```dart
   await dataSource.addMahasiswa(MahasiswaModel.fromEntity(mahasiswa));
   ```
5. **Data Source (Tergantung Pilihan di `main.dart`)**:
   - Jika `MahasiswaLocalDataSourceImpl`: Objek model ditambahkan ke list `_storage.add(mahasiswa)`.
   - Jika `MahasiswaRemoteDataSourceImpl`: Objek model di-encode menjadi JSON (`jsonEncode(mahasiswa.toJson())`) dan dikirim lewat HTTP POST ke `http://localhost:3000/api/mahasiswa`.
6. **Refresh Data**: BLoC kembali memanggil `await getAllMahasiswa()` dan memancarkan state `MahasiswaLoaded(data)` untuk memperbarui antarmuka pengguna.

---

## 6. BAB V: Pengujian & Menjalankan Aplikasi

### 6.1 Pengujian Backend via Postman
1. Jalankan server:
   ```bash
   cd lib/pertemuan05_clean_architecture/kampus-api
   npm start
   ```
2. Buka Postman:
   * **GET** `http://localhost:3000/api/mahasiswa` -> Menampilkan seluruh data JSON dari database.
   * **POST** `http://localhost:3000/api/mahasiswa` -> Kirim body raw JSON:
     ```json
     {
       "nim": "220105",
       "nama": "Farhan Kurnia",
       "email": "farhan@kampus.ac.id",
       "prodi": "Informatika",
       "ipk": 3.70
     }
     ```

### 6.2 Pengujian Frontend Flutter
Jalankan aplikasi Flutter:
```bash
flutter run -t lib/pertemuan05_clean_architecture/pertemuan05_clean_architecture/main.dart
```
* **Uji Mode Lokal**: Aktifkan `MahasiswaLocalDataSourceImpl()` di `main.dart`. Tambah data, lalu restart aplikasi (tekan `R` di terminal). Perhatikan bahwa data akan kembali ke kondisi awal karena RAM di-reset.
* **Uji Mode Remote**: Aktifkan `MahasiswaRemoteDataSourceImpl()` di `main.dart`. Tambah data, lalu restart aplikasi. Perhatikan bahwa data tetap tersimpan karena telah tersimpan secara permanen di database MySQL.

---

## 7. BAB VI: Tugas & Latihan Mandiri

1. **Eksplorasi Timeout Jaringan**:
   Pada `MahasiswaRemoteDataSourceImpl`, ubah nilai timeout dari 5 detik menjadi 1 detik. Matikan koneksi internet atau matikan server Node.js. Amati pesan error apa yang muncul pada antarmuka aplikasi Flutter.
2. **Penyaringan Data (Search Filter)**:
   Tambahkan sebuah method baru pada `MahasiswaRepository`:
   ```dart
   Future<List<Mahasiswa>> searchMahasiswa(String query);
   ```
   Implementasikan pencarian tersebut baik di Local Data Source (menggunakan `.where()`) maupun Remote Data Source (menggunakan query SQL `LIKE %query%`).
3. **Analisis Error Duplikasi**:
   Jelaskan mengapa memasukkan NIM yang sudah ada di database memunculkan kode status `409 Conflict` atau `500 Internal Server Error`, dan jelaskan bagaimana Clean Architecture melindungi aplikasi dari *crash* tak terduga.

---

## 8. BAB VII: Kesimpulan

Pertemuan 05 memperlihatkan bagaimana prinsip Clean Architecture bekerja secara nyata dalam industri:
1. **Desain Fleksibel (*Pluggable Architecture*)**: Sumber data lokal dan remote dapat ditukar kapan saja tanpa merusak kode logika bisnis atau tampilan layar.
2. **Kemandirian Lapisan (*Decoupled Layers*)**: Tampilan UI tidak pernah tahu apakah data berasal dari REST API atau memori lokal.
3. **Optimasi Performa**: Menggunakan `Equatable` untuk perbandingan nilai dan `async/await` untuk menjamin UI tetap mulus (*smooth 60 FPS*).
