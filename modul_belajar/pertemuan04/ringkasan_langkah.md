# Panduan Langkah Pembuatan Project (Pertemuan 04)

Panduan praktis urutan langkah pembuatan proyek **Clean Architecture + BLoC** mulai dari penyiapan dependensi, struktur folder, hingga urutan pembuatan berkas (*file*) beserta keterangan fungsinya secara ringkas.

> **Jaminan Alur Bebas Error (*Zero-Error Sequence*):**  
> Urutan di bawah ini disusun berdasarkan pohon ketergantungan (*dependency tree*). Setiap berkas yang dibuat **hanya mengimpor berkas yang sudah selesai dibuat pada langkah sebelumnya**, sehingga tidak akan memunculkan error *"Target of URI doesn't exist"*.

---

## Tahap 0: Persiapan Dependensi (`pubspec.yaml`)
Sebelum membuat kode Dart, pastikan pustaka `flutter_bloc` telah terpasang di `pubspec.yaml`:
```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_bloc: ^8.0.1   # State Management
```
Jalankan di terminal:
```bash
flutter pub get
```

---

## Tahap 1: Pembuatan Struktur Folder

Buat folder utama dan sub-folder di dalam direktori `lib/pertemuan04_clean_architecture/`:

### 1. Folder Lapisan Domain (`domain/`)
- `lib/pertemuan04_clean_architecture/domain/entities/`
- `lib/pertemuan04_clean_architecture/domain/repositories/`
- `lib/pertemuan04_clean_architecture/domain/usecases/`

### 2. Folder Lapisan Data (`data/`)
- `lib/pertemuan04_clean_architecture/data/models/`
- `lib/pertemuan04_clean_architecture/data/data_sources/`
- `lib/pertemuan04_clean_architecture/data/repositories/`

### 3. Folder Lapisan Presentasi (`presentation/`)
- `lib/pertemuan04_clean_architecture/presentation/bloc/`
- `lib/pertemuan04_clean_architecture/presentation/pages/`

> **Tips Perintah Terminal:**  
> Seluruh folder dapat dibuat sekaligus dalam satu perintah:  
> ```bash
> mkdir -p lib/pertemuan04_clean_architecture/{domain/{entities,repositories,usecases},data/{models,data_sources,repositories},presentation/{bloc,pages}}
> ```

---

## Tahap 2: Urutan Pembuatan File & Keterangan Singkat

### Bagian A: Lapisan Domain (Inti Aturan Bisnis Murni)
1. **Di folder `domain/entities/`**:
   - `mahasiswa.dart`  
     *Keterangan:* Model data entitas bisnis inti (PODO murni) berisi atribut `nim`, `nama`, `email`, `prodi`, `ipk`, dan method `copyWith()`. Bebas dari dependensi luar.
2. **Di folder `domain/repositories/`**:
   - `mahasiswa_repository.dart`  
     *Keterangan:* Kontrak antarmuka (*abstract class*) yang mendefinisikan operasi CRUD mahasiswa tanpa terikat teknologi database/API.
3. **Di folder `domain/usecases/`**:
   - `get_all_mahasiswa.dart`  
     *Keterangan:* Use case untuk mengambil seluruh daftar mahasiswa dari repository.
   - `add_mahasiswa.dart`  
     *Keterangan:* Use case untuk menambahkan satu entitas mahasiswa baru.
   - `update_mahasiswa.dart`  
     *Keterangan:* Use case untuk memperbarui data mahasiswa berdasarkan NIM.
   - `delete_mahasiswa.dart`  
     *Keterangan:* Use case untuk menghapus data mahasiswa berdasarkan NIM.

---

### Bagian B: Lapisan Data (Infrastruktur, Format Data & Sumber Penyimpanan)
4. **Di folder `data/models/`**:
   - `mahasiswa_model.dart`  
     *Keterangan:* Subclass yang mewarisi `Mahasiswa` (Entity) untuk menangani serialisasi format data (`fromJson`, `toJson`) serta konversi Entity $\leftrightarrow$ Model.
5. **Di folder `data/data_sources/`**:
   - `mahasiswa_local_data_source.dart`  
     *Keterangan:* Sumber data lokal berbasis memori sementara (*in-memory List*) untuk melakukan penyimpanan dan manipulasi CRUD data mentah.
   - `mahasiswa_remote_data_source.dart`  
     *Keterangan:* Kerangka antarmuka dan penanda (TODO) untuk pemanggilan REST API server di pertemuan berikutnya.
6. **Di folder `data/repositories/`**:
   - `mahasiswa_repository_impl.dart`  
     *Keterangan:* Implementasi nyata dari `MahasiswaRepository` yang mengoordinasikan Data Source dan mengonversi Entity $\leftrightarrow$ Model sebelum diserahkan ke Use Case.

---

### Bagian C: Lapisan Presentasi (State Management BLoC & Antarmuka UI)
7. **Di folder `presentation/bloc/`**:
   - `mahasiswa_event.dart`  
     *Keterangan:* Mendefinisikan aksi atau perintah dari pengguna di UI (Load, Add, Update, Delete Event).
   - `mahasiswa_state.dart`  
     *Keterangan:* Mendefinisikan kondisi tampilan layar (Initial, Loading, Loaded membawa data mahasiswa, dan Error).
   - `mahasiswa_bloc.dart`  
     *Keterangan:* Pengolah logika bisnis antarmuka (BLoC) yang menerima Event, memanggil Use Case terkait, lalu memancarkan State baru.
8. **Di folder `presentation/pages/`**:
   - `mahasiswa_page.dart`  
     *Keterangan:* Halaman visual aplikasi berbasis Flutter widget dan `BlocBuilder` yang menampilkan daftar mahasiswa serta formulir dialog CRUD.

---

### Bagian D: Entry Point & Dependency Injection
9. **Di folder root modul (`lib/pertemuan04_clean_architecture/`)**:
   - `main.dart`  
     *Keterangan:* Titik masuk (*entry point*) aplikasi yang merakit rantai dependensi dari bawah ke atas (`LocalDataSource` $\rightarrow$ `Repository` $\rightarrow$ `Use Cases` $\rightarrow$ `BlocProvider` $\rightarrow$ `MahasiswaPage`).
