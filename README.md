<div align="center">
  <img src="assets/images/logo-app.png" width="88" alt="Logo Lean" />
  <h1>Lean — Kalkulator BMI dengan Riwayat</h1>
  <p>
    Aplikasi mobile Flutter untuk menghitung Indeks Massa Tubuh (BMI), mengklasifikasikan kategori kesehatan secara otomatis, serta mencatat, memfilter, melihat statistik ringkas, memperbarui, dan menghapus riwayat pengukuran secara persisten di perangkat Android.
  </p>
</div>

---

## Identitas Mahasiswa

| Keterangan | Detail |
| :--- | :--- |
| **Nama Lengkap** | Gde Ngurah Yudiantara |
| **NIM** | 2401010010 |
| **Program Studi** |  Sistem Informasi |
| **Institusi** | Primakara University, Denpasar |
| **GitHub** | [@Rahyudiy](https://github.com/Rahyudiy) |
| **Perangkat Uji** | Android — Samsung Galaxy A54 (`SM A546E`) |

---

## Fitur Utama

- **Perhitungan & Preview BMI Real-Time**: Menghitung nilai BMI otomatis dengan pembulatan 1 angka di belakang koma serta menampilkan estimasi skor dan badge kategori secara langsung saat mengisi berat dan tinggi badan.
- **Manajemen Riwayat Lengkap (CRUD)**:
  - **Create**: Menambahkan catatan BMI baru melalui tombol **Hitung BMI** atau tombol `+` melayang pada *bottom dock*.
  - **Read**: Menampilkan ringkasan pengukuran terakhir di *Hero Summary Card*, daftar riwayat berbasis `ListView.builder`, serta halaman detail metrik lengkap.
  - **Update**: Mengubah data pengukuran dari kartu riwayat maupun halaman detail (*pre-filled form*) dengan perhitungan ulang skor dan kategori BMI secara otomatis.
  - **Delete**: Menghapus catatan riwayat dari kartu daftar atau halaman detail dengan dialog konfirmasi `AlertDialog` (**Batal** / **Hapus**).
- **Penyimpanan Lokal Persisten (`shared_preferences`)**: Seluruh catatan `BmiRecord` disimpan sebagai array JSON di penyimpanan lokal perangkat sehingga tetap tersedia saat aplikasi ditutup dan dibuka kembali.
- **Validasi Form & Pemilih Tanggal**: Memakai `Form` (`GlobalKey<FormState>`) dan `TextFormField` dengan `Validators` (nama lengkap tidak boleh kosong/spasi saja; berat dan tinggi badan menerima pemisah `.` atau `,` dan harus angka `> 0`) serta `showDatePicker` untuk tanggal pengukuran.
- **Filter Kategori, Statistik Ringkas & Panduan BMI**:
  - Chip filter kategori horizontal (`Semua`, `Kurus`, `Normal`, `Gemuk`, `Obesitas`) lengkap dengan label jumlah catatan dan tombol reset filter.
  - Tab *floating bottom dock* untuk berpindah antara **Semua Riwayat** dan **Statistik Ringkas** (total pengukuran, rata-rata BMI, dan distribusi per kategori).
  - *Bottom sheet* **Panduan Kategori BMI** berisi rentang nilai dan keterangan tiap kategori.
- **Empty State yang Informatif**: Membedakan kondisi saat data benar-benar kosong (menampilkan pesan `"Belum ada data"`) dengan kondisi hasil filter kategori kosong (`"Tidak ada data kategori <Kategori>"` disertai tombol `"Tampilkan Semua"`).
- **Antarmuka *Airy Blue & Glassmorphism***: Mengusung latar `#F7F9FC`, gradasi biru langit lembut di area atas (`#CFE2FF` → `#E6F0FF`), komponen kartu kaca (`GlassContainer`), tipografi `Plus Jakarta Sans` melalui `google_fonts`, dan aksen charcoal `#16181D`.

---

## Rumus & Klasifikasi BMI

Perhitungan Indeks Massa Tubuh mengonversi tinggi badan dari sentimeter ke meter terlebih dahulu, kemudian membulatkan hasil ke 1 angka desimal:

$$
\text{BMI} = \frac{\text{Berat Badan (kg)}}{\left(\frac{\text{Tinggi Badan (cm)}}{100}\right)^2}
$$

| Kategori | Rentang Nilai BMI | Aksen Warna Badge |
| :--- | :--- | :--- |
| **Kurus** | `< 18.5` | Teks `#0284C7` / Latar `#E0F2FE` |
| **Normal** | `18.5 – 24.9` | Teks `#15803D` / Latar `#DCFCE7` |
| **Gemuk** | `25.0 – 29.9` | Teks `#B45309` / Latar `#FEF3C7` |
| **Obesitas** | `≥ 30.0` | Teks `#B91C1C` / Latar `#FEE2E2` |

---

## Halaman & Alur Navigasi

Perpindahan antarhalaman menggunakan `MaterialPageRoute` dengan mekanisme `Navigator.pushReplacement` (dari layar pembuka ke halaman utama), `Navigator.push` untuk membuka form atau detail dengan mengirim objek `BmiRecord`, serta `Navigator.pop` untuk mengembalikan objek `BmiRecord` atau `BmiDetailResult` guna menyinkronkan daftar riwayat dan penyimpanan lokal.

| Halaman | File | Fungsi |
| :--- | :--- | :--- |
| **Splash Screen** (`SplashScreen`) | `lib/screens/splash_screen.dart` | Layar pembuka dengan identitas aplikasi **Lean**, visual kartu skor BMI bertumpuk, dan tombol **Mulai Sekarang** yang masuk ke `HistoryListScreen` via `Navigator.pushReplacement`. |
| **Daftar Riwayat** (`HistoryListScreen`) | `lib/screens/history_list_screen.dart` | Halaman utama berisi header **Lean**, ringkasan pengukuran terakhir, *bottom sheet* panduan BMI, chip filter kategori, daftar `ListView.builder` (`BmiHistoryCard`), tab **Statistik Ringkas**, dan *floating bottom dock* dengan tombol `+`. |
| **Form Hitung & Ubah** (`BmiFormScreen`) | `lib/screens/bmi_form_screen.dart` | Form dua mode: **Hitung BMI Baru** (`existingData == null`) dan **Ubah Data BMI** (`existingData != null`, *pre-filled*), lengkap dengan estimasi skor BMI real-time, validasi input, dan `showDatePicker`. |
| **Detail Riwayat** (`BmiDetailScreen`) | `lib/screens/bmi_detail_screen.dart` | Menampilkan *hero score card* nilai BMI & badge kategori, rincian data (`Nama`, `Tanggal`, `Berat Badan (kg)`, `Tinggi Badan (cm)`), serta tombol **Ubah Data** dan **Hapus Riwayat** yang langsung tersinkron ke `BmiStorageService`. |

---

## Model Data & Penyimpanan Lokal

Data riwayat dimodelkan oleh class **`BmiRecord`** pada file `lib/models/bmi_record.dart`, dilengkapi method `copyWith(...)`, `Map<String, dynamic> toJson()`, dan `factory BmiRecord.fromJson(Map<String, dynamic> json)`.

| Atribut | Tipe Data | Keterangan |
| :--- | :--- | :--- |
| `id` | `String` | Pengenal unik catatan (berbasis `microsecondsSinceEpoch` saat dibuat) |
| `name` | `String` | Nama lengkap pengguna yang diukur |
| `weightKg` | `double` | Berat badan dalam satuan kilogram (kg) |
| `heightCm` | `double` | Tinggi badan dalam satuan sentimeter (cm) |
| `date` | `DateTime` | Tanggal pengukuran (disimpan dalam format ISO-8601) |
| `bmi` | `double` | Nilai skor BMI hasil perhitungan (1 angka di belakang koma) |
| `category` | `String` | Label kategori BMI (`Kurus`, `Normal`, `Gemuk`, atau `Obesitas`) |

- **Mesin Penyimpanan**: `shared_preferences` melalui service `BmiStorageService` (`lib/services/bmi_storage_service.dart`).
- **Storage Key**: `'lean_bmi_records_v1'`.
- **Format**: String JSON array hasil serialisasi `List<BmiRecord>` menggunakan `jsonEncode` dan `jsonDecode`.

---

## Arsitektur & Struktur Folder

Proyek ini menerapkan arsitektur *layer-first separation of concerns* yang memisahkan konstanta & utilitas inti (`core/`), model data (`models/`), layanan persistensi lokal (`services/`), komponen UI modular (`widgets/`), dan tampilan layar (`screens/`).

```text
lean_bmi_calc/
├── android/
│   ├── app/src/main/
│   │   ├── kotlin/com/example/lean_bmi_calc/
│   │   │   └── MainActivity.kt               # Entry point activity Android
│   │   ├── res/
│   │   │   ├── mipmap-anydpi-v26/
│   │   │   │   └── ic_launcher.xml           # Konfigurasi adaptive icon Android (inset 20%)
│   │   │   ├── mipmap-*/ic_launcher.png      # Ikon launcher Android berbagai densitas
│   │   │   └── values/colors.xml             # Warna latar adaptive icon (#FFFFFF)
│   │   └── AndroidManifest.xml               # Label aplikasi ("Lean") & @mipmap/ic_launcher
│   └── gradle.properties                     # Konfigurasi JVM & Kotlin compiler (in-process)
├── assets/
│   ├── fonts/                                # Folder font lokal (kosong; font via google_fonts)
│   └── images/
│       └── logo-app.png                      # Aset logo aplikasi & sumber ikon launcher
├── lib/
│   ├── core/
│   │   ├── constants/
│   │   │   └── app_colors.dart               # Token warna Airy Blue, glassmorphism & badge BMI
│   │   └── utils/
│   │       ├── bmi_calculator.dart           # Rumus BMI, klasifikasi, rata-rata & formatter
│   │       └── validators.dart               # Validator TextFormField nama & angka positif
│   ├── models/
│   │   └── bmi_record.dart                   # Class model BmiRecord dengan toJson & fromJson
│   ├── screens/
│   │   ├── bmi_detail_screen.dart            # Halaman detail hasil BMI & aksi Ubah/Hapus
│   │   ├── bmi_form_screen.dart              # Form Tambah & Ubah data BMI dengan validasi
│   │   ├── history_list_screen.dart          # Dashboard utama, filter, ListView.builder & stats
│   │   └── splash_screen.dart                # Layar pembuka aplikasi Lean
│   ├── services/
│   │   └── bmi_storage_service.dart          # Operasi CRUD SharedPreferences (JSON)
│   ├── widgets/
│   │   ├── ambient_background.dart           # Latar gradasi biru langit lembut di area atas
│   │   ├── bmi_category_badge.dart           # Pill badge kategori BMI berwarna semantik
│   │   ├── bmi_history_card.dart             # Kartu riwayat kaca dengan tombol Ubah & Hapus
│   │   ├── delete_confirm_dialog.dart        # AlertDialog konfirmasi penghapusan data
│   │   ├── glass_container.dart              # Pembungkus glassmorphism (BackdropFilter) & tombol bulat
│   │   └── lean_brand_heading.dart           # Lockup ikon & judul brand "Lean"
│   └── main.dart                             # Root MaterialApp & tema global Plus Jakarta Sans
├── test/
│   └── widget_test.dart                      # Unit test utilitas/service & widget test E2E
├── analysis_options.yaml                     # Konfigurasi lint Dart/Flutter (flutter_lints)
├── pubspec.yaml                              # Dependensi, aset logo & konfigurasi launcher icons
└── README.md                                 # Dokumentasi proyek
```

---

## Teknologi & Dependensi

- **Flutter & Dart SDK**: Flutter `3.47.4` (channel stable) / Dart constraint `^3.13.3`
- **Dependencies (`pubspec.yaml`)**:
  - `flutter` (SDK): Framework UI lintas platform untuk komponen Material 3.
  - `cupertino_icons: ^1.0.8`: Set ikon bergaya iOS bawaan Flutter.
  - `shared_preferences: ^2.5.6`: Penyimpanan key-value lokal persisten untuk data riwayat BMI berformat JSON.
  - `google_fonts: 8.0.0`: Memuat tipografi `Plus Jakarta Sans` secara dinamis tanpa berkas font `.ttf` lokal.
- **Dev Dependencies (`pubspec.yaml`)**:
  - `flutter_test` (SDK): Framework pengujian unit dan widget Flutter.
  - `flutter_lints: ^6.0.0`: Kumpulan aturan analisis statis yang direkomendasikan Dart/Flutter.
  - `flutter_launcher_icons: 0.14.0`: Generator otomatis ikon launcher dan *adaptive icon* Android dari `assets/images/logo-app.png`.

---

## Cara Menjalankan Proyek

### 1. Prasyarat

- Flutter SDK (`>= 3.47.4`) dan Dart SDK (`^3.13.3`) terpasang dan tersedia di `PATH`.
- Android SDK beserta Android Emulator atau perangkat Android fisik dengan *USB Debugging* aktif.
- JDK yang kompatibel dengan Gradle Android (disarankan mengarahkan `JAVA_HOME` ke JDK 17+ atau JBR Android Studio).

### 2. Instalasi & Menjalankan Aplikasi

1. Masuk ke direktori proyek dan unduh seluruh dependensi:
   ```powershell
   flutter pub get
   ```
2. *(Opsional, jika mengubah `assets/images/logo-app.png`)* Generate ulang ikon launcher Android:
   ```powershell
   dart run flutter_launcher_icons
   ```
3. Jalankan aplikasi pada emulator atau perangkat Android yang terhubung:
   ```powershell
   flutter run
   ```

### 3. Analisis Kode & Pengujian

Jalankan pemeriksaan statis dan seluruh *automated tests* dengan perintah:

```powershell
flutter analyze
flutter test
```

Ringkasan skenario pengujian yang tersedia pada `test/widget_test.dart`:
- **Unit Test `BmiCalculator`**: Memverifikasi perhitungan BMI (pembulatan 1 desimal), klasifikasi 4 kategori (`Kurus`, `Normal`, `Gemuk`, `Obesitas`), `averageBmi`, dan `countByCategory`.
- **Unit Test `Validators`**: Memastikan nama kosong/spasi saja ditolak serta angka desimal positif dengan tanda `.` maupun `,` tervalidasi dengan benar.
- **Unit Test `BmiStorageService`**: Menguji siklus CRUD (`loadRecords`, `addRecord`, `updateRecord`, `deleteRecord`) menggunakan `SharedPreferences.setMockInitialValues({})`.
- **Widget Test E2E (`Lean E2E UI Flows`)**:
  1. Verifikasi *empty state* awal (`Belum ada data`), validasi form kosong dan input invalid/`0`, tambah data (`Andi`, `70` kg, `172` cm → `23.7` `Normal`) pada `ListView.builder`, konsistensi filter kosong (`0 dari 1 catatan` dan tombol `Tampilkan Semua`), edit dari `BmiDetailScreen` (`80` kg → `27.0` `Gemuk`), serta hapus melalui `DeleteConfirmDialog` (`Batal` lalu `Hapus`).
  2. Simulasi persistensi setelah restart (me-mount ulang `HistoryListScreen` tanpa mereset mock `SharedPreferences`) dan memastikan *bottom sheet* **Panduan Kategori BMI** terbuka tanpa *overflow*.

### 4. Catatan Troubleshooting (Windows)

- **Error `JAVA_HOME` tidak ditemukan / versi Java tidak cocok**: Pastikan variabel lingkungan `JAVA_HOME` mengarah ke instalasi JDK/JBR (misalnya `C:\Program Files\Android\Android Studio\jbr`) sebelum menjalankan `flutter run` atau build Gradle.
- **Konflik cache Kotlin incremental lintas drive (`C:\` vs `D:\`)**: Proyek ini telah menyertakan konfigurasi berikut di `android/gradle.properties`:
  ```properties
  org.gradle.jvmargs=-Xmx8G -XX:MaxMetaspaceSize=4G -XX:ReservedCodeCacheSize=512m -XX:+HeapDumpOnOutOfMemoryError
  android.useAndroidX=true
  android.newDsl=false
  android.builtInKotlin=false

  kotlin.incremental=false
  kotlin.compiler.execution.strategy=in-process
  ```
  Baris `kotlin.incremental=false` dan `kotlin.compiler.execution.strategy=in-process` mencegah kegagalan kompilasi incremental Kotlin ketika direktori proyek berada di drive berbeda dari cache Gradle.

---

## Checklist Pemenuhan Ketentuan Tugas

| No | Ketentuan | Status |
| :- | :--- | :---: |
| 1 | Dibuat dengan Flutter & Dart dan berjalan di perangkat/emulator Android | ✅ |
| 2 | Minimal 3 halaman (Daftar, Form Tambah/Ubah, Detail) dengan `Navigator.push` & `Navigator.pop` | ✅ |
| 3 | Fitur CRUD lengkap (Tambah, Lihat, Ubah, Hapus) | ✅ |
| 4 | Daftar riwayat ditampilkan menggunakan `ListView.builder` | ✅ |
| 5 | Form memakai `Form` & `TextFormField` dengan `validator` | ✅ |
| 6 | Persistensi lokal dengan `shared_preferences` (JSON) | ✅ |
| 7 | Dialog konfirmasi (`AlertDialog`) sebelum menghapus data | ✅ |
| 8 | Pesan *empty state* jelas (`Belum ada data`) saat daftar kosong | ✅ |
| 9 | Class model di file terpisah dengan `toJson()` dan `fromJson()` | ✅ |
| 10 | Nama aplikasi (**Lean**) tampil pada header/AppBar dan ikon launcher HP | ✅ |
