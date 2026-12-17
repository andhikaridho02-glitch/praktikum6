# Modul Belajar Pertemuan 05: Clean Architecture Gabungan (Local In-Memory List & REST API)

Dokumen ini berisi panduan dan penjelasan komprehensif mengenai arsitektur, filosofi desain, dan mekanisme integrasi pada materi **Pertemuan 05** di proyek `flutter_pemrograman_mobile_lanjut`.

Modul ini dirancang khusus sebagai jembatan pembelajaran yang menghubungkan konsep **In-Memory List lokal (Pertemuan 04)** dengan **RESTful API Client-Server (Pertemuan 06)** tanpa merombak layout antarmuka pengguna (UI).

---

## 1. Pendahuluan & Filosofi Desain Pertemuan 05

Tujuan utama dari Pertemuan 05 adalah mendemonstrasikan kekuatan sejati dari **Clean Architecture**, khususnya prinsip **Dependency Inversion Principle (DIP)**:

> *"Modul tingkat tinggi (Domain & Presentation) tidak boleh bergantung pada modul tingkat rendah (Data Source). Keduanya harus bergantung pada abstraksi."*

Dengan mematuhi prinsip ini:
1. **Tampilan UI (`mahasiswa_page.dart`) dan Aturan Bisnis (UseCases)** sama sekali tidak peduli apakah data diambil dari RAM komputer atau dari database MySQL di server cloud.
2. Pengembang dapat menukar sumber data (*swap data source*) hanya dengan mengubah satu baris deklarasi di `main.dart`.

```
               +-------------------------------------------------+
               |               PRESENTATION LAYER                |
               |       (MahasiswaPage - UI Identik Pertemuan 04)  |
               |          MahasiswaBloc (async/await + Equatable) |
               +-----------------------+-------------------------+
                                       | memanggil
                                       v
               +-------------------------------------------------+
               |                  DOMAIN LAYER                   |
               |   Entities (Mahasiswa extends Equatable)        |
               |   Use Cases (GetAll, Add, Update, Delete)       |
               |   Repository Interface (Kontrak Future<...>)     |
               +-----------------------+-------------------------+
                                       ^
                                       | diimplementasikan oleh
               +-----------------------+-------------------------+
               |                   DATA LAYER                    |
               |   MahasiswaRepositoryImpl                       |
               |   MahasiswaModel (fromJson, toJson, toEntity)   |
               |   MahasiswaDataSource (Antarmuka Bersama)       |
               +-------------------+-----------------------------+
                                   |
                  +----------------+----------------+
                  |                                 |
                  v                                 v
   +------------------------------+  +-------------------------------+
   |   MahasiswaLocalDataSource   |  |   MahasiswaRemoteDataSource   |
   |   (In-Memory List RAM - P04) |  |   (REST API Client HTTP - P06)|
   +------------------------------+  +---------------+---------------+
                                                     | HTTP Request
                                                     v
                                     +-------------------------------+
                                     |          kampus-api           |
                                     |     (Node.js Express + MySQL) |
                                     +-------------------------------+
```

---

## 2. Mengapa Operasi Diubah Menjadi Asinkron (`Future`)?

Pada Pertemuan 04, pemanggilan data bersifat sinkron:
```dart
List<Mahasiswa> getAllMahasiswa(); // Pertemuan 04
```
Pada Pertemuan 05, seluruh operasi diubah menjadi:
```dart
Future<List<Mahasiswa>> getAllMahasiswa(); // Pertemuan 05
```

### Mengapa Perubahan Ini Wajib Dilakukan?
1. **Jeda Jaringan (*Network Latency*)**:
   Mengambil data dari server melalui protokol HTTP membutuhkan waktu (bisa beberapa milidetik hingga beberapa detik). Jika fungsi bersifat sinkron, thread utama UI aplikasi Flutter akan membeku (*freeze / ANR - Application Not Responding*).
2. **Keseragaman Kontrak**:
   Meskipun `MahasiswaLocalDataSource` membaca data dari memori RAM secara instan, ia tetap dibungkus dalam `Future` agar antarmuka (*interface*) antara data lokal dan data remote memiliki bentuk yang identik.

---

## 3. Peran `Equatable` dalam Optimasi BLoC

Pada Pertemuan 04, Event dan State adalah kelas Dart biasa:
```dart
// Pertemuan 04:
abstract class MahasiswaState {}
class MahasiswaLoaded extends MahasiswaState {
  final List<Mahasiswa> mahasiswaList;
  MahasiswaLoaded(this.mahasiswaList);
}
```

Dalam Dart secara *default*, dua objek dengan nilai yang sama dianggap berbeda jika menempati alamat memori yang berbeda (*reference equality*):
```dart
MahasiswaLoaded([mhs1]) != MahasiswaLoaded([mhs1]) // bernilai TRUE jika tanpa Equatable
```
Akibatnya, BLoC akan memicu rebuild widget meskipun isi data tidak mengalami perubahan.

Pada Pertemuan 05, kita menerapkan package **`Equatable`**:
```dart
// Pertemuan 05:
abstract class MahasiswaState extends Equatable {
  const MahasiswaState();
  @override
  List<Object?> get props => [];
}

class MahasiswaLoaded extends MahasiswaState {
  final List<Mahasiswa> mahasiswaList;
  const MahasiswaLoaded(this.mahasiswaList);

  @override
  List<Object?> get props => [mahasiswaList];
}
```
Dengan meng-override `props`, dua objek dengan data yang sama akan dianggap identik (*value equality*), sehingga **mencegah proses render ulang widget yang tidak perlu**.

---

## 4. Mengapa Tetap Mempertahankan Data Model (`MahasiswaModel`)?

Di Pertemuan 06, pembuat modul langsung memetakan respon JSON ke dalam Entity domain `Mahasiswa` untuk mempersingkat baris kode. Namun, hal tersebut melanggar pemisahan tanggung jawab (*Separation of Concerns*).

Di Pertemuan 05, kita **tetap mempertahankan `MahasiswaModel`** di Data Layer karena:
1. **Isolasi Format Luar**:
   Jika skema API berubah (misal kolom `nama_lengkap` diganti `full_name`), perubahan hanya terjadi di `MahasiswaModel.fromJson()`. Lapisan Domain dan UI sama sekali tidak terpengaruh.
2. **Ketahanan Tipe Data (*Type-Safe Parsing*)**:
   Driver MySQL terkadang mengembalikan kolom `DECIMAL` sebagai format string (misal `"3.85"`). `MahasiswaModel` menangani hal ini secara anggun:
   ```dart
   ipk: json['ipk'] is num
       ? (json['ipk'] as num).toDouble()
       : double.tryParse(json['ipk']?.toString() ?? '0') ?? 0.0,
   ```

---

## 5. Mekanisme Pergantian Sumber Data di `main.dart`

Perhatikan konstruktor `MahasiswaRepositoryImpl`:
```dart
class MahasiswaRepositoryImpl implements MahasiswaRepository {
  final MahasiswaDataSource dataSource;

  MahasiswaRepositoryImpl({required this.dataSource});
  ...
}
```
Repository tidak lagi membuat instansiasi `new MahasiswaLocalDataSourceImpl()` di dalam tubuh kelasnya, melainkan menerimanya dari luar (*Dependency Injection*).

Di `main.dart`:
```dart
void main() {
  // Pilihan 1: Mode In-Memory List lokal
  // final dataSource = MahasiswaLocalDataSourceImpl();

  // Pilihan 2: Mode RESTful API Server
  final dataSource = MahasiswaRemoteDataSourceImpl();

  final MahasiswaRepository repo =
      MahasiswaRepositoryImpl(dataSource: dataSource);

  runApp(MyApp(repo: repo));
}
```
Cukup memindahkan tanda komentar (`//`), Anda langsung berpindah dari penyimpanan RAM sementara ke database MySQL permanen!

---

## 6. Arsitektur Backend API (`kampus-api`)

Folder backend `kampus-api` dipisahkan secara mandiri dari folder Flutter:
* **`server.js`**: Menjalankan server Express di port `3000` dengan middleware `cors` dan `body-parser`.
* **`db.js`**: Mengelola pool koneksi ke MySQL (`host: localhost`, `user: root`, `database: pmo2024api`).
* **`database.sql`**: Berisi skrip DDL untuk membuat tabel `mahasiswa` dan beberapa data inisial.
* **`routes/mahasiswa.js`**: Mengelola endpoint REST:
  - `GET /api/mahasiswa`: Mengambil semua baris data.
  - `GET /api/mahasiswa/:nim`: Mengambil 1 baris berdasarkan NIM.
  - `POST /api/mahasiswa`: Menambahkan baris baru (dengan validasi error duplikat NIM `ER_DUP_ENTRY`).
  - `PUT /api/mahasiswa/:nim`: Memperbarui data berdasarkan NIM.
  - `DELETE /api/mahasiswa/:nim`: Menghapus data berdasarkan NIM.
