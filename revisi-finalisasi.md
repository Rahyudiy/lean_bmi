# PRD REVISI & CHECKLIST PERBAIKAN — LEAN BMI CALCULATOR

## 1. System Overview, Environment & Scope
- **Aplikasi:** Lean — Kalkulator BMI dengan Riwayat
- **Lokasi Proyek:** `D:\code-2026\flutter\lean_bmi_calc`
- **Target Platform:** Android only (uji perangkat fisik Samsung `SM A546E`)
- **Tech Stack:** Flutter 3.47.4, Dart 3.13.3, `shared_preferences`, `google_fonts`, `flutter_launcher_icons` (dev dependency baru)
- **Tujuan Revisi:**
  1. Menutup status *PARTIAL* pada hasil audit (**Syarat Umum #4** dan **Kriteria Selesai #2 & #3**).
  2. Memperbaiki bug UI yang ditemukan di perangkat `SM A546E` (*Bottom Sheet overflow*, perataan badge, kontradiksi status filter `0 catatan`, dan *safe area* atas).
  3. Memasang aset lokal `assets/images/logo-app.png` sebagai ikon launcher Android dan menetapkan nama aplikasi di home screen HP menjadi **`Lean`**.

### Non-Negotiable Constraints
- Pertahankan gaya desain **Lean** (Airy Blue `#CFE2FF -> #E6F0FF`, canvas `#F7F9FC`, `GlassContainer`, teks & CTA charcoal `#16181D`, dan *floating bottom dock*).
- Jangan mengubah skema class `BmiRecord`, method `toJson()`/`fromJson()`, maupun storage key `'lean_bmi_history_v1'`.
- Jangan menaruh rumus BMI, JSON encode/decode, atau pemanggilan `SharedPreferences.getInstance()` langsung di dalam widget layar.
- Tetap gunakan `google_fonts` — **jangan** menambahkan kembali entri `assets/fonts/` lokal ke `pubspec.yaml`.
- Pertahankan konfigurasi `kotlin.incremental=false` dan `kotlin.compiler.execution.strategy=in-process` pada `android/gradle.properties` (untuk mencegah error build lintas drive `C:\` vs `D:\`).
- Gunakan forward slash (`/`) pada seluruh path aset di YAML maupun Dart (`assets/images/logo-app.png`, bukan `\`).
- Gunakan `.withValues(alpha: ...)` (tanpa API deprecated `.withOpacity()`).

---

## 2. Daftar File yang Dimodifikasi
- `pubspec.yaml` — Registrasi `assets/images/logo-app.png`, penambahan dev dependency `flutter_launcher_icons`, dan blok konfigurasinya.
- `android/app/src/main/AndroidManifest.xml` — Perubahan `android:label` menjadi `"Lean"`.
- `android/app/src/main/res/mipmap-*` (auto-generated) — Aset ikon launcher Android di semua densitas.
- `lib/core/utils/bmi_calculator.dart` — Audit/verifikasi rumus satuan tinggi cm ke meter.
- `lib/screens/history_list_screen.dart` — Migrasi ke `ListView.builder` eksplisit, perbaikan *Bottom Sheet* overflow & perataan badge, kejelasan status filter, dan `SafeArea`.
- `test/widget_test.dart` — Pengujian UI *end-to-end* dengan mock `SharedPreferences`.

---

## 3. Spesifikasi Perbaikan (`FIX-01` s.d. `FIX-06`)

### FIX-01: Penggunaan `ListView.builder` Eksplisit (Syarat Umum #4)
- **File:** `lib/screens/history_list_screen.dart`
- **Masalah:** Saat ini daftar riwayat menggunakan `SliverList.builder` di dalam `CustomScrollView`.
- **Perbaikan:**
  - Ganti `CustomScrollView` + `SliverList.builder` menjadi `SingleChildScrollView` yang membungkus `Column` berisi:
    1. Header `"Personal Body Tracker"` & `"Lean"`
    2. `_HeroSummaryCard`
    3. Baris judul `"Riwayat Pengukuran"` + label jumlah catatan
    4. Deretan horizontal filter chip kategori (`Semua`, `Kurus`, `Normal`, `Gemuk`, `Obesitas`)
    5. Widget daftar riwayat menggunakan **`ListView.builder`** secara eksplisit:
       ```dart
       ListView.builder(
         shrinkWrap: true,
         physics: const NeverScrollableScrollPhysics(),
         padding: const EdgeInsets.only(bottom: 112),
         itemCount: filteredRecords.length,
         itemBuilder: (context, index) {
           final record = filteredRecords[index];
           return BmiHistoryCard(...);
         },
       )
       ```
  - Pastikan `padding.bottom` cukup (minimal `104–120px`) agar item terakhir tidak tertutup *floating bottom dock*.
  - Pastikan seluruh halaman tetap mulus di-*scroll* dari atas hingga bawah di layar `SM A546E`.

### FIX-02: Bottom Sheet `"Panduan Kategori BMI"` Overflow & Badge Tidak Sejajar
- **File:** `lib/screens/history_list_screen.dart`
- **Masalah:** Muncul pesan `BOTTOM OVERFLOWED BY 57 PIXELS` yang memotong kartu `"Gemuk"` dan `"Obesitas"`, serta lebar badge kategori tidak seragam sehingga kolom angka dan deskripsi bergeser.
- **Perbaikan:**
  - Pada pemanggilan `showModalBottomSheet(...)`:
    - Tambahkan `isScrollControlled: true`
    - Tambahkan `useSafeArea: true`
    - Tetapkan `backgroundColor: Colors.white` dan `shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28)))`.
  - Di dalam `builder` bottom sheet:
    - Bungkus konten dengan `SafeArea(top: false)` -> `SingleChildScrollView` -> `Padding(padding: EdgeInsets.fromLTRB(20, 12, 20, MediaQuery.of(context).viewInsets.bottom + 24))` -> `Column(mainAxisSize: MainAxisSize.min, ...)`.
  - Seragamkan lebar semua *pill badge* (`Kurus`, `Normal`, `Gemuk`, `Obesitas`) menggunakan `SizedBox(width: 86)` (atau `ConstrainedBox(constraints: const BoxConstraints(minWidth: 86))`) dengan `TextAlign.center` / `Alignment.center` agar seluruh judul rentang (`< 18.5`, `18.5 – 24.9`, `25.0 – 29.9`, `≥ 30.0`) dan deskripsinya lurus vertikal.
  - Uji tampilan agar tidak terjadi pemotongan teks pada kartu `"Obesitas"`, termasuk saat *font scale* sistem dinaikkan.

### FIX-03: Konsistensi Status `"0 catatan"` vs `"PENGUKURAN TERAKHIR"` & Empty State
- **File:** `lib/screens/history_list_screen.dart`
- **Masalah:** Ketika filter kategori aktif dan tidak menghasilkan item, header tetap menampilkan `PENGUKURAN TERAKHIR` berisi data lama sementara di sebelah `"Riwayat Pengukuran"` tertulis `"0 catatan"`, terlihat seolah tidak ada data tersimpan sama sekali.
- **Perbaikan:**
  - Bedakan dua kondisi kosong dengan tegas:
    - **Total data benar-benar kosong (`allRecords.isEmpty`):**
      - Label jumlah: `"0 catatan"`
      - Empty state di bawah filter chips: wajib menampilkan teks eksak **`"Belum ada data"`** (Syarat Umum #8).
    - **Ada data tersimpan, tetapi hasil filter kosong (`allRecords.isNotEmpty && filteredRecords.isEmpty`):**
      - Label jumlah saat filter != `'Semua'`: **`"${filteredRecords.length} dari ${allRecords.length} catatan"`** (contoh: `"0 dari 1 catatan"`).
      - Empty state khusus filter: **`"Tidak ada data kategori $selectedCategory"`** dilengkapi tombol kecil `"Tampilkan Semua"` untuk mereset filter kembali ke `'Semua'`.

### FIX-04: SafeArea Padding Header & Verifikasi Rumus BMI
- **File:** `lib/screens/history_list_screen.dart` dan `lib/core/utils/bmi_calculator.dart`
- **Perbaikan:**
  - Pastikan header `"Personal Body Tracker"` dan heading `"Lean"` dibungkus `SafeArea(bottom: false)` dengan `top padding` minimal `12–16px` agar tidak menempel ke status bar atau kamera depan HP.
  - Audit `lib/core/utils/bmi_calculator.dart` (merespons tampilan nilai ekstrem `3.0 Kurus` pada screenshot): pastikan konversi tinggi benar (`final tinggiMeter = tinggiCm / 100; final rawBmi = beratKg / (tinggiMeter * tinggiMeter);`) dan pembulatan `double.parse(rawBmi.toStringAsFixed(1))`. Laporkan di ringkasan apakah rumus sudah benar atau ada perbaikan. *(Jangan membatasi input validasi secara berlebihan di luar syarat angka valid `> 0`, kecuali memang diperlukan).*

### FIX-05: Logo Aplikasi & Nama Ikon Home Screen (`Lean`)
- **Aset Sumber:** `assets/images/logo-app.png`
- **Langkah Wajib:**
  1. Verifikasi file `D:\code-2026\flutter\lean_bmi_calc\assets\images\logo-app.png` benar-benar ada sebelum mengubah konfigurasi.
  2. Daftarkan aset di `pubspec.yaml` pada bagian `flutter:`:
     ```yaml
     flutter:
       uses-material-design: true
       assets:
         - assets/images/logo-app.png
     ```
  3. Tambahkan package dev dependency tanpa mengunci versi manual:
     ```powershell
     flutter pub add -d flutter_launcher_icons
     ```
  4. Tambahkan konfigurasi berikut di bagian bawah `pubspec.yaml` (set `ios: false` karena proyek ini hanya memakai folder platform `android/`):
     ```yaml
     flutter_launcher_icons:
       android: true
       ios: false
       image_path: "assets/images/logo-app.png"
       adaptive_icon_background: "#FFFFFF"
       adaptive_icon_foreground: "assets/images/logo-app.png"
       min_sdk_android: 21
     ```
     *(Catatan: Jika `logo-app.png` memiliki elemen visual terlalu mepet ke tepi sehingga rawan terpotong oleh mask lingkaran/squircle Samsung One UI, laporkan kondisi gambar tersebut atau pertimbangkan memberi inset aman).*
  5. Jalankan generator ikon:
     ```powershell
     dart run flutter_launcher_icons
     ```
     Pastikan ikon launcher `@mipmap/ic_launcher` terbarui di folder `android/app/src/main/res/mipmap-*`.
  6. Buka `android/app/src/main/AndroidManifest.xml`, lalu ubah atribut pada tag `<application ...>` menjadi:
     ```xml
     android:label="Lean"
     ```
     Pastikan atribut `android:icon="@mipmap/ic_launcher"` tetap terpasang.
  7. Pastikan `title` di `MaterialApp` (`lib/main.dart`) selaras dengan nama aplikasi (`'Lean'`).

### FIX-06: Skenario Widget Test E2E (Kriteria Selesai #2 & #3)
- **File:** `test/widget_test.dart`
- **Ketentuan Teknis Test:**
  - Hapus test counter bawaan Flutter.
  - Gunakan `SharedPreferences.setMockInitialValues({})` di `setUp()` untuk menguji persistensi lokal tanpa ketergantungan platform native.
  - Jika `google_fonts` memicu error fetch HTTP saat `flutter test`, set `GoogleFonts.config.allowRuntimeFetching = false;` di dalam `setUpAll()`.
- **Skenario Pengujian Wajib:**
  1. **Empty State Awal:** Saat storage kosong, `HistoryListScreen` menampilkan teks `'Belum ada data'`.
  2. **Validasi Form (`BmiFormScreen`):**
     - Submit form kosong memunculkan pesan error validasi wajib pada Nama, Berat, dan Tinggi.
     - Input huruf (mis. `'abc'`) dan nilai `'0'` (atau negatif) pada Berat/Tinggi memunculkan pesan error angka harus `> 0`.
  3. **Tambah Data (Create) & `ListView.builder`:**
     - Memasukkan data valid (mis. Nama `'Andi'`, Berat `'70'`, Tinggi `'172'`) menyimpan catatan dengan nilai BMI `23.7` dan kategori `'Normal'`, kembali ke `HistoryListScreen`, dan terdeteksi di dalam widget `ListView.builder`.
  4. **Detail & Ubah Data (Update) dari `BmiDetailScreen`:**
     - Ketuk kartu `'Andi'` -> terbuka `BmiDetailScreen`.
     - Ketuk `'Ubah Data'` -> terbuka `BmiFormScreen` dengan field terisi otomatis (*pre-filled*).
     - Ubah berat menjadi `'80'`, simpan -> nilai BMI berubah menjadi `27.0` (`'Gemuk'`) baik di `BmiDetailScreen` maupun saat kembali ke `HistoryListScreen`.
  5. **Hapus dengan Dialog Konfirmasi (Delete):**
     - Trigger aksi hapus -> muncul `AlertDialog` (`DeleteConfirmDialog`).
     - Ketuk `'Batal'` -> data tetap ada.
     - Trigger hapus lagi -> ketuk `'Hapus'` -> data terhapus dan tampilan kembali menampilkan `'Belum ada data'`.
  6. **Simulasi Persistensi Setelah Restart:**
     - Setelah menambah 1 catatan, lakukan read ulang melalui `BmiStorageService().getRecords()` / re-pump widget `HistoryListScreen` tanpa mereset mock storage dan pastikan data tetap termuat.
  7. **Cek Bottom Sheet Tanpa Overflow:**
     - Ketuk tombol `'Info Kategori'` dan pastikan `"Panduan Kategori BMI"` beserta teks `'Obesitas'` tampil tanpa *exception* `RenderFlex overflowed`.

---

## 4. Urutan Eksekusi & Verification Gate
1. **Audit Awal:** Cek keberadaan `assets/images/logo-app.png`, isi `pubspec.yaml`, `AndroidManifest.xml`, `bmi_calculator.dart`, dan `history_list_screen.dart`.
2. **Terapkan `FIX-05`:** Daftarkan aset, instal `flutter_launcher_icons`, generate ikon, dan ubah `android:label="Lean"`.
3. **Terapkan `FIX-01` s.d. `FIX-04`:** Refactor `HistoryListScreen` ke `ListView.builder`, perbaiki *bottom sheet*, rapikan status filter & *empty state*, periksa `SafeArea` dan rumus BMI.
4. **Terapkan `FIX-06`:** Tulis skenario test lengkap di `test/widget_test.dart`.
5. **Verifikasi Otomatis (Wajib Lolos):**
   - `flutter pub get`
   - `dart run flutter_launcher_icons`
   - `flutter analyze` (target: **0 errors, 0 warnings**)
   - `flutter test` (target: **semua skenario lulus**)
6. **Laporan Akhir Agen:** Tampilkan ringkasan perubahan per file, hasil cek `bmi_calculator.dart`, serta output status `flutter analyze` dan `flutter test`.