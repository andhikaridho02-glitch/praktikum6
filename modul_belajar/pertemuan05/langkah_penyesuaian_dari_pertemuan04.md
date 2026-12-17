# Panduan Langkah Penyesuaian dari Pertemuan 04 ke Pertemuan 05

Dokumen ini berisi panduan teknis langkah demi langkah untuk melakukan pembaruan (*upgrade / refactoring*) dari kode **Pertemuan 04** (Clean Architecture In-Memory Mock) ke **Pertemuan 05** (Clean Architecture Gabungan: In-Memory List & RESTful API).

---

## 🎯 Prinsip Utama Penyesuaian

Dalam pembaruan ini, aturan utamanya adalah:
1. **Bagian Layout / Tampilan UI (`mahasiswa_page.dart`) TIDAK DIUBAH SAMA SEKALI (0% diff)**.
2. Penyesuaian hanya berfokus pada:
   - **Operasi Asinkron (`Future` & `async/await`)**: Karena koneksi API membutuhkan waktu jaringan (*network latency*).
   - **Efisiensi BLoC (`Equatable`)**: Menghindari rebuild UI yang tidak perlu melalui perbandingan nilai (*value equality*).
   - **Dukungan Dual Data Source**: Kemudahan berganti sumber data (Lokal vs Remote) hanya dengan mengubah **1 baris kode di `main.dart`**.
   - **Pemisahan Backend API**: Menempatkan server backend Express.js di folder terpisah (`kampus-api`).

---

## 📋 Ringkasan Perubahan Berkas

| No | Berkas (*File*) | Lokasi Lapisan | Jenis Perubahan |
|---|---|---|---|
| 1 | `pubspec.yaml` | Konfigurasi | Menambahkan dependensi `equatable` dan `http`. |
| 2 | `domain/entities/mahasiswa.dart` | Domain | Menambahkan `extends Equatable` dan override `props`. |
| 3 | `domain/repositories/mahasiswa_repository.dart` | Domain | Mengubah method menjadi asinkron (`Future<...>`). |
| 4 | `domain/usecases/*.dart` (4 berkas) | Domain | Menambahkan `Future` dan `async` pada method `call()`. |
| 5 | `data/models/mahasiswa_model.dart` | Data | Memperkuat parsing `ipk` (toleran `num` dan `String`). |
| 6 | `data/data_sources/mahasiswa_data_source.dart` | Data | **Baru**: Kontrak umum interface Data Source. |
| 7 | `data/data_sources/mahasiswa_local_data_source.dart` | Data | Menyesuaikan implementasi dengan return `Future`. |
| 8 | `data/data_sources/mahasiswa_remote_data_source.dart` | Data | Mengaktifkan pemanggilan HTTP REST API sungguhan. |
| 9 | `data/repositories/mahasiswa_repository_impl.dart` | Data | Menerima `MahasiswaDataSource` generik & `await`. |
| 10 | `presentation/bloc/mahasiswa_event.dart` | Presentation | Menambahkan `extends Equatable` dan `props`. |
| 11 | `presentation/bloc/mahasiswa_state.dart` | Presentation | Menambahkan `extends Equatable` dan `props`. |
| 12 | `presentation/bloc/mahasiswa_bloc.dart` | Presentation | Menambahkan keyword `async/await` dan `try-catch`. |
| 13 | `presentation/pages/mahasiswa_page.dart` | Presentation | **TETAP SAMA (Layout tidak diubah)**. |
| 14 | `main.dart` | Composition Root | Menyiapkan opsi pergantian data source lokal/remote. |
| 15 | `kampus-api/` | Backend Eksternal | **Baru**: Folder server Node.js Express + MySQL. |

---

## 🛠️ Langkah Demi Langkah Pembaruan Kode

### Langkah 1: Tambahkan Dependensi di `pubspec.yaml`
Di file `pubspec.yaml`, tambahkan package `equatable` dan `http`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  flutter_bloc: ^8.0.1
  equatable: ^2.0.7    # <-- Tambahkan ini untuk value equality
  http: ^1.5.0         # <-- Tambahkan ini untuk HTTP REST API
```
Jalankan di terminal:
```bash
flutter pub get
```

---

### Langkah 2: Perbarui Entity Mahasiswa (`domain/entities/mahasiswa.dart`)
Tambahkan import `package:equatable/equatable.dart`, jadikan kelas meng-inherit `Equatable`, dan daftarkan atribut pada getter `props`.

```diff
+import 'package:equatable/equatable.dart';

-class Mahasiswa {
+class Mahasiswa extends Equatable {
   final String nim;
   final String nama;
   final String email;
   final String prodi;
   final double ipk;

-  Mahasiswa({
+  const Mahasiswa({
     required this.nim,
     required this.nama,
     required this.email,
     required this.prodi,
     required this.ipk,
   });

   // method copyWith tetap sama
   ...

+  @override
+  List<Object?> get props => [nim, nama, email, prodi, ipk];
 }
```

---

### Langkah 3: Ubah Kontrak Repository Menjadi Asinkron (`domain/repositories/mahasiswa_repository.dart`)
Karena pengambilan data lewat jaringan memerlukan waktu tunggu, seluruh operasi CRUD diubah mengembalikan `Future`:

```diff
 abstract class MahasiswaRepository {
-  List<Mahasiswa> getAllMahasiswa();
-  void addMahasiswa(Mahasiswa mahasiswa);
-  void updateMahasiswa(String nim, Mahasiswa mahasiswa);
-  void deleteMahasiswa(String nim);
+  Future<List<Mahasiswa>> getAllMahasiswa();
+  Future<void> addMahasiswa(Mahasiswa mahasiswa);
+  Future<void> updateMahasiswa(String nim, Mahasiswa mahasiswa);
+  Future<void> deleteMahasiswa(String nim);
 }
```

---

### Langkah 4: Sesuaikan Use Cases di `domain/usecases/`
Ubah method `call()` pada keempat usecase agar mengembalikan `Future` dan menggunakan keyword `async`:

* **`get_all_mahasiswa.dart`**:
  ```diff
  -  List<Mahasiswa> call() => repository.getAllMahasiswa();
  +  Future<List<Mahasiswa>> call() async => repository.getAllMahasiswa();
  ```
* **`add_mahasiswa.dart`**:
  ```diff
  -  void call(Mahasiswa mahasiswa) => repository.addMahasiswa(mahasiswa);
  +  Future<void> call(Mahasiswa mahasiswa) async => repository.addMahasiswa(mahasiswa);
  ```
* **`update_mahasiswa.dart`**:
  ```diff
  -  void call(String nim, Mahasiswa mahasiswa) => repository.updateMahasiswa(nim, mahasiswa);
  +  Future<void> call(String nim, Mahasiswa mahasiswa) async => repository.updateMahasiswa(nim, mahasiswa);
  ```
* **`delete_mahasiswa.dart`**:
  ```diff
  -  void call(String nim) => repository.deleteMahasiswa(nim);
  +  Future<void> call(String nim) async => repository.deleteMahasiswa(nim);
  ```

---

### Langkah 5: Perkuat Parsing pada Data Model (`data/models/mahasiswa_model.dart`)
Tabel database MySQL sering mengembalikan tipe `DECIMAL` sebagai teks/string pada beberapa driver. Buat fungsi parsing `ipk` lebih fleksibel (menangani `num` maupun `String` via `double.tryParse`):

```diff
   factory MahasiswaModel.fromJson(Map<String, dynamic> json) {
     return MahasiswaModel(
       nim: json['nim']?.toString() ?? '',
       nama: json['nama']?.toString() ?? '',
       email: json['email']?.toString() ?? '',
       prodi: json['prodi']?.toString() ?? '',
-      ipk: (json['ipk'] as num).toDouble(),
+      ipk: json['ipk'] is num
+          ? (json['ipk'] as num).toDouble()
+          : double.tryParse(json['ipk']?.toString() ?? '0') ?? 0.0,
     );
   }
```

---

### Langkah 6: Buat Interface Umum Data Source (`data/data_sources/mahasiswa_data_source.dart`)
Buat berkas baru sebagai antarmuka (*abstraction*) agar Repository dapat menerima baik Local maupun Remote Data Source:

```dart
import '../models/mahasiswa_model.dart';

abstract class MahasiswaDataSource {
  Future<List<MahasiswaModel>> getAllMahasiswa();
  Future<void> addMahasiswa(MahasiswaModel mahasiswa);
  Future<void> updateMahasiswa(String nim, MahasiswaModel mahasiswa);
  Future<void> deleteMahasiswa(String nim);
}
```

---

### Langkah 7: Sesuaikan `MahasiswaLocalDataSource`
Implementasikan antarmuka `MahasiswaDataSource` dan ubah method-nya mengembalikan `Future`:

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

---

### Langkah 8: Aktifkan `MahasiswaRemoteDataSource` dengan Paket `http`
Gantikan kode stub Pertemuan 04 dengan pemanggilan HTTP REST API sungguhan:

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
    final response = await client.get(Uri.parse(baseUrl)).timeout(const Duration(seconds: 5));
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((item) => MahasiswaModel.fromJson(item as Map<String, dynamic>)).toList();
    }
    throw Exception(_extractError(response, "Gagal memuat data"));
  }

  @override
  Future<void> addMahasiswa(MahasiswaModel mahasiswa) async {
    final response = await client.post(
      Uri.parse(baseUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(mahasiswa.toJson()),
    ).timeout(const Duration(seconds: 5));
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(_extractError(response, "Gagal menambahkan data"));
    }
  }

  @override
  Future<void> updateMahasiswa(String nim, MahasiswaModel mahasiswa) async {
    final response = await client.put(
      Uri.parse("$baseUrl/$nim"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(mahasiswa.toJson()),
    ).timeout(const Duration(seconds: 5));
    if (response.statusCode != 200) {
      throw Exception(_extractError(response, "Gagal memperbarui data"));
    }
  }

  @override
  Future<void> deleteMahasiswa(String nim) async {
    final response = await client.delete(Uri.parse("$baseUrl/$nim")).timeout(const Duration(seconds: 5));
    if (response.statusCode != 200) {
      throw Exception(_extractError(response, "Gagal menghapus data"));
    }
  }
}
```

---

### Langkah 9: Refaktor `MahasiswaRepositoryImpl`
Ubah repository agar menerima `MahasiswaDataSource` secara fleksibel:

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

### Langkah 10: Terapkan `Equatable` pada Event dan State BLoC
* **`presentation/bloc/mahasiswa_event.dart`**:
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

* **`presentation/bloc/mahasiswa_state.dart`**:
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

---

### Langkah 11: Perbarui BLoC dengan `async/await` (`presentation/bloc/mahasiswa_bloc.dart`)
Tambahkan penanganan `async/await`, emit status `MahasiswaLoading()`, serta blok `try-catch`:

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

---

### Langkah 12: Bagian UI / Page (`presentation/pages/mahasiswa_page.dart`)
> 💡 **PENTING: Tidak ada perubahan kode pada berkas ini.**  
> Berkas `mahasiswa_page.dart` tetap sama persis 100% dengan Pertemuan 04.

---

### Langkah 13: Pemilihan Sumber Data di `main.dart`
Di file `main.dart`, Anda sekarang dapat dengan mudah berganti antara data lokal atau remote API:

```dart
void main() {
  // OPSI 1: Gunakan Data Lokal (In-Memory List seperti Pertemuan 04)
  final dataSource = MahasiswaLocalDataSourceImpl();

  // OPSI 2: Gunakan REST API Server (seperti Pertemuan 06)
  // final dataSource = MahasiswaRemoteDataSourceImpl();

  final MahasiswaRepository repo =
      MahasiswaRepositoryImpl(dataSource: dataSource);

  runApp(MyApp(repo: repo));
}
```

---

## 🎯 Kesimpulan

Dengan menerapkan langkah penyesuaian di atas:
1. Struktur Clean Architecture Anda menjadi sangat fleksibel dan siap untuk integrasi backend nyata.
2. Lapisan presentasi (UI) tetap murni dan tidak perlu dirombak.
3. Anda dapat menguji perbedaan karakteristik penyimpanan data (RAM sementara vs MySQL permanen) hanya dengan mengganti satu baris kode di `main.dart`.
