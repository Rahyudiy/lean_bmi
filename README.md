<div align="center">
  <img src="assets/images/logo-app.png" width="88" alt="Logo Lean" />
  <h1>Lean — Kalkulator BMI dengan Riwayat</h1>
  <p>Aplikasi mobile berbasis Flutter & Dart untuk menghitung Indeks Massa Tubuh (BMI), memantau riwayat pengukuran secara permanen, dan melihat klasifikasi berat badan secara cepat dengan antarmuka minimalis.</p>
</div>

---

## Identitas Mahasiswa

| Informasi | Keterangan |
| :--- | :--- |
| **Nama Lengkap** | Gde Ngurah Yudiantara |
| **NIM** | 2401010010 |
| **Program Studi** | Sarjana Sistem Informasi |
| **Institusi** | Primakara University, Denpasar |
| **GitHub** | [@Rahyudiy](https://github.com/Rahyudiy) |
| **Perangkat Uji** | Android — Samsung Galaxy A54 (`SM A546E`) |

---

## Fitur Utama

- **Perhitungan BMI Otomatis** — Menghitung skor BMI dari input berat badan (kg) dan tinggi badan (cm) yang dibulatkan hingga 1 angka di belakang koma, lengkap dengan klasifikasi kategori standar.
- **CRUD Riwayat Lengkap** — Tambah catatan baru, lihat daftar dan detail lengkap, ubah data lama (*form pre-filled* dengan hitung ulang otomatis), serta hapus catatan.
- **Penyimpanan Lokal Permanen (`shared_preferences`)** — Seluruh catatan disimpan dalam format JSON pada memori perangkat sehingga data tetap aman meskipun aplikasi ditutup paksa (*force close*) dan dibuka kembali.
- **Validasi Form Ketat** — Menggunakan `Form` (`GlobalKey<FormState>`) dan `TextFormField` dengan `validator`: nama wajib diisi (tidak boleh kosong/spasi), serta berat dan tinggi wajib berupa angka valid lebih dari `0`.
- **Filter Kategori & Panduan BMI** — Dilengkapi filter chip (`Semua`, `Kurus`, `Normal`, `Gemuk`, `Obesitas`) serta *bottom sheet* **Panduan Kategori BMI** yang responsif.
- **Status Kosong (*Empty State*) yang Jelas** — Menampilkan pesan **`Belum ada data`** ketika belum ada riwayat tersimpan, serta pesan kontekstual saat filter kategori tidak menemukan data (mis. *"0 dari X catatan"*).
- **Dialog Konfirmasi Penghapusan** — Setiap aksi hapus menampilkan `AlertDialog` konfirmasi (**Batal** / **Hapus**) untuk mencegah penghapusan tidak sengaja.
- **Antarmuka Modern (*Airy Blue & Glassmorphism*)** — Menggunakan latar `#F7F9FC` dengan gradasi biru langit lembut (`#CFE2FF` → `#E6F0FF`), efek kaca (`BackdropFilter`), aksen teks/tombol charcoal natural (`#16181D`), *floating bottom dock*, dan tipografi **Plus Jakarta Sans** via `google_fonts`.

---

## Rumus & Klasifikasi BMI

$$\text{BMI} = \frac{\text{berat badan (kg)}}{\left(\frac{\text{tinggi badan (cm)}}{100}\right)^2}$$

| Kategori | Rentang Nilai BMI | Aksen Warna Badge |
| :--- | :--- | :--- |
| **Kurus** | `< 18.5` | Sky Blue (`#0284C7` / `#E0F2FE`) |
| **Normal** | `18.5 – 24.9` | Emerald Green (`#15803D` / `#DCFCE7`) |
| **Gemuk** | `25.0 – 29.9` | Amber (`#B45309` / `#FEF3C7`) |
| **Obesitas** | `≥ 30.0` | Red (`#B91C1C` / `#FEE2E2`) |

---

## Halaman & Alur Navigasi

Perpindahan antarhalaman menggunakan **`Navigator.push`**, **`Navigator.pushReplacement`**, dan **`Navigator.pop`** dengan pertukaran objek `BmiRecord`.

| Halaman | File | Fungsi |
| :--- | :--- | :--- |
| **Splash Screen** | `lib/screens/splash_screen.dart` | Layar pembuka beridentitas **Lean** sebelum masuk ke halaman utama. |
| **Daftar Riwayat** | `lib/screens/history_list_screen.dart` | Halaman utama dengan AppBar/heading **Lean**, kartu ringkasan terakhir, *filter chip* kategori, panduan BMI, `ListView.builder`, *empty state*, dan *floating dock*. |
| **Form Hitung & Ubah** | `lib/screens/bmi_form_screen.dart` | Form dua mode: **Tambah** data baru (`existingRecord == null`) dan **Ubah** data lama (*pre-filled*), lengkap dengan validasi dan `showDatePicker`. |
| **Detail Riwayat** | `lib/screens/bmi_detail_screen.dart` | Menampilkan skor BMI, badge kategori, nama, tanggal, berat (kg), dan tinggi (cm), beserta tombol **Ubah Data** dan **Hapus Riwayat**. |

---

## Model Data & Penyimpanan Lokal

Data dimodelkan melalui class **`BmiRecord`** di `lib/models/bmi_record.dart` dengan method serialisasi **`toJson()`** dan **`factory BmiRecord.fromJson(Map<String, dynamic> json)`**:

| Atribut | Tipe Data | Keterangan |
| :--- | :--- | :--- |
| `id` | `String` | ID unik catatan (timestamp) |
| `nama` | `String` | Nama lengkap pengguna |
| `berat` | `double` | Berat badan dalam satuan kg |
| `tinggi` | `double` | Tinggi badan dalam satuan cm |
| `nilaiBmi` | `double` | Skor BMI (1 angka desimal) |
| `kategori` | `String` | `Kurus`, `Normal`, `Gemuk`, atau `Obesitas` |
| `tanggal` | `String` | Tanggal pengukuran (mis. `21 Des 2026`) |

- **Mesin Penyimpanan:** `shared_preferences`
- **Storage Key:** `'lean_bmi_history_v1'`
- **Format:** JSON String dari `List>`

---

## Arsitektur & Struktur Folder

Proyek menggunakan pola **Layer-First** agar model, logika perhitungan, penyimpanan lokal, komponen UI, dan tampilan layar terpisah rapi:

```text
lean_bmi_calc/
├── android/
│   └── app/src/main/
│       ├── AndroidManifest.xml       # Label aplikasi Android: "Lean"
│       └── res/mipmap-*/             # Ikon launcher hasil generator
├── assets/
│   └── images/
│       └── logo-app.png              # Aset logo aplikasi Lean
├── lib/
│   ├── core/
│   │   ├── constants/
│   │   │   └── app_colors.dart       # Palet warna & warna semantik BMI
│   │   └── utils/
│   │       ├── bmi_calculator.dart   # Rumus BMI, pembulatan & klasifikasi
│   │       └── validators.dart       # Validasi input TextFormField
│   ├── models/
│   │   └── bmi_record.dart           # Model BmiRecord (toJson & fromJson)
│   ├── services/
│   │   └── bmi_storage_service.dart  # CRUD SharedPreferences (JSON)
│   ├── widgets/
│   │   ├── glass_container.dart      # Widget reusable glassmorphism
│   │   ├── bmi_history_card.dart     # Kartu item riwayat
│   │   └── delete_confirm_dialog.dart# AlertDialog konfirmasi hapus
│   ├── screens/
│   │   ├── splash_screen.dart
│   │   ├── history_list_screen.dart
│   │   ├── bmi_form_screen.dart
│   │   └── bmi_detail_screen.dart
│   └── main.dart                     # Entry point & ThemeData global
├── test/
│   └── widget_test.dart              # Skenario widget test end-to-end
└── pubspec.yaml
```

---

## Teknologi & Dependensi

- **Framework & Bahasa:** Flutter & Dart (`sdk: ^3.13.3`)
- **`shared_preferences`** (`^2.5.6`) — Persistensi data riwayat lokal dalam format JSON
- **`google_fonts`** — Tipografi *Plus Jakarta Sans* di seluruh antarmuka
- **`cupertino_icons`** (`^1.0.8`) — Ikon tambahan
- **`flutter_launcher_icons`** *(dev dependency)* — Generator ikon launcher Android dari `assets/images/logo-app.png`
- **`flutter_lints`** (`^6.0.0`) *(dev dependency)* — Standar analisis kualitas kode Dart/Flutter

---

## Cara Menjalankan Proyek

### 1. Prasyarat
- Flutter SDK & Dart SDK (`^3.13.3`)
- Android Studio / Android SDK & perangkat fisik Android (USB Debugging aktif) atau emulator Android
- Koneksi internet saat pertama kali menjalankan aplikasi (untuk mengunduh dependensi dan font `google_fonts`)

### 2. Instalasi & Menjalankan Aplikasi
Masuk ke direktori proyek, lalu jalankan perintah berikut:

```bash
cd lean_bmi_calc
flutter pub get
flutter run
```

*(Opsional)* Jika mengganti file logo di `assets/images/logo-app.png`, generate ulang ikon launcher Android:

```bash
dart run flutter_launcher_icons
```

### 3. Analisis Kode & Pengujian
```bash
flutter analyze
flutter test
```

Skenario pada `test/widget_test.dart` mencakup:
- Tampilan *empty state* `'Belum ada data'` saat penyimpanan kosong
- Validasi input kosong, huruf, dan angka `0` pada form
- Penambahan data baru & render di `ListView.builder`
- Alur ubah data dari `BmiDetailScreen` dengan hitung ulang otomatis
- Konfirmasi `AlertDialog` hapus (**Batal** dan **Hapus** hingga kosong)
- Simulasi persistensi `shared_preferences` setelah memuat ulang layar
- Tampilan *bottom sheet* **Panduan Kategori BMI** tanpa *overflow*

### 4. Catatan Troubleshooting (Windows)
- **Error `JAVA_HOME is set to an invalid directory`:** Arahkan environment variable `JAVA_HOME` ke JDK bawaan Android Studio (`C:\Program Files\Android\Android Studio\jbr`).
- **Error Kotlin `different roots` (proyek di drive `D:\` dan Pub Cache di `C:\`):** Pastikan `android/gradle.properties` memuat baris berikut:
  ```properties
  kotlin.incremental=false
  kotlin.compiler.execution.strategy=in-process
  ```

---

## Checklist Pemenuhan Ketentuan Tugas

| No | Ketentuan | Status |
| :---: | :--- | :---: |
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
