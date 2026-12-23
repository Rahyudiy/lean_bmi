# PRD & AUTOMATED AUDIT PROMPT — LEAN (KALKULATOR BMI DENGAN RIWAYAT)

> **Instruksi untuk Agent Antigravity IDE:**
> Bertindaklah sebagai Senior Flutter QA & Code Auditor. Lakukan audit menyeluruh terhadap proyek Flutter **`lean_bmi_calc`** di workspace ini (`D:\code-2026\flutter\lean_bmi_calc`) berdasarkan **10 Syarat Umum** dan **3 Kriteria Selesai** di bawah ini.
>
> **Cara Melakukan Audit:**
> 1. Periksa seluruh file di dalam folder `lib/` dan `pubspec.yaml`.
> 2. Jalankan perintah `flutter analyze` di terminal untuk memverifikasi tidak ada error.
> 3. Untuk setiap poin, berikan status: **`[PASS]`**, **`[PARTIAL]`**, atau **`[FAIL]`**.
> 4. Sertakan bukti nama file dan potongan baris kode/fungsi yang relevan.
> 5. Jika ada poin yang `[PARTIAL]` atau `[FAIL]`, langsung buat daftar perbaikan yang konkret (atau perbaiki langsung jika diminta pengguna).

---

## 1. Informasi Proyek
- **Nama Aplikasi:** Lean (Kalkulator BMI dengan Riwayat)
- **Framework:** Flutter & Dart
- **Target Device:** Android (Samsung SM A546E / Emulator Android)
- **Penyimpanan Lokal:** `shared_preferences` (serialisasi JSON)

---

## 2. Checklist Syarat Umum (Wajib 10 Poin)

| No | Syarat Umum (Sesuai Soal) | Kriteria Verifikasi di Kode | Status | Bukti / Catatan Audit |
| :- | :--- | :--- | :-: | :--- |
| **1** | **Dibuat dengan Flutter dan Dart, dan bisa dijalankan di emulator Android atau HP.** | Proyek memiliki struktur Flutter valid (`pubspec.yaml`, `lib/main.dart`, folder `android/`) dan bisa di-build/run tanpa crash. | `[ ]` | |
| **2** | **Minimal 3 halaman: daftar, form (tambah & ubah), dan detail. Navigasi memakai `Navigator.push` & `Navigator.pop` dengan kirim data antar halaman.** | Ada minimal 3 screen terpisah (misal: `HistoryListScreen`, `BmiFormScreen`, `BmiDetailScreen`). Perpindahan halaman memakai `Navigator.push` & `Navigator.pop`, serta membawa parameter data (misal: objek `BmiRecord`). | `[ ]` | |
| **3** | **Data utama bisa ditambah, dilihat, diubah, dan dihapus (CRUD).** | Fitur **Create** (tambah BMI baru), **Read** (lihat daftar & detail), **Update** (edit data lama & hitung ulang BMI), dan **Delete** (hapus data) berfungsi penuh dan langsung memperbarui UI. | `[ ]` | |
| **4** | **Daftar data ditampilkan dengan `ListView.builder`.** | Halaman daftar riwayat merender list item menggunakan widget `ListView.builder` (bukan `Column` atau `ListView` statis). | `[ ]` | |
| **5** | **Form memakai `Form` dan `TextFormField` dengan `validator`. Field wajib tidak boleh kosong, dan field angka harus berisi angka valid.** | `BmiFormScreen` memakai widget `Form` (`GlobalKey<FormState>`) dan `TextFormField` dengan fungsi `validator`:<br>• Nama tidak boleh kosong/spasi saja.<br>• Berat & tinggi harus angka valid (`double.tryParse`) dan `> 0`. | `[ ]` | |
| **6** | **Data disimpan dengan `shared_preferences` (simpan sebagai JSON), tetap ada setelah aplikasi ditutup dan dibuka lagi.** | Package `shared_preferences` terdaftar di `pubspec.yaml`. Data dikonversi memakai `jsonEncode` / `jsonDecode` dan disimpan/dimuat melalui `SharedPreferences` (bukan sekadar list *in-memory* dummy). | `[ ]` | |
| **7** | **Ada dialog konfirmasi sebelum data dihapus.** | Aksi hapus (baik dari kartu daftar maupun halaman detail) memunculkan `AlertDialog` konfirmasi (**Batal** / **Hapus**) sebelum menghapus data. | `[ ]` | |
| **8** | **Jika daftar masih kosong, tampilkan pesan yang jelas (misal: `Belum ada data`).** | Terdapat kondisi *empty state* ketika list riwayat kosong (`isEmpty`) yang menampilkan pesan teks jelas di layar (misal `"Belum ada data"`). | `[ ]` | |
| **9** | **Data dibuat sebagai class model di file sendiri, dengan method `toJson()` dan `fromJson()`.** | Terdapat file model terpisah (misal: `lib/models/bmi_record.dart`) berisi class model dengan atribut lengkap (`id`, `nama`, `berat`, `tinggi`, `nilaiBmi`, `kategori`, `tanggal`) serta method `toJson()` dan `factory fromJson(...)`. | `[ ]` | |
| **10** | **Nama aplikasi di AppBar sesuai ide masing-masing.** | AppBar / Header utama menampilkan nama aplikasi **`Lean`** (atau **`Lean - Kalkulator BMI`**). | `[ ]` | |

---

## 3. Checklist Kriteria Selesai (Wajib 3 Poin)

| No | Kriteria Selesai | Metode Pengujian | Status | Hasil |
| :- | :--- | :--- | :-: | :--- |
| **1** | **Aplikasi berjalan tanpa error, dan `flutter analyze` tidak menampilkan error.** | Jalankan `flutter analyze` di terminal dan pastikan **0 errors**. | `[ ]` | |
| **2** | **Semua fitur wajib bisa didemokan.** | Uji alur: Tambah data valid & tes validasi input kosong/huruf $\rightarrow$ Lihat di daftar $\rightarrow$ Buka Detail $\rightarrow$ Ubah data & cek BMI terhitung ulang $\rightarrow$ Hapus dengan dialog konfirmasi $\rightarrow$ Cek pesan kosong saat semua data dihapus. | `[ ]` | |
| **3** | **Data masih ada setelah aplikasi ditutup penuh lalu dibuka lagi.** | Tambah minimal 1 data $\rightarrow$ *force close* aplikasi di HP/Emulator $\rightarrow$ buka kembali aplikasi $\rightarrow$ pastikan data yang baru ditambahkan masih tampil di daftar. | `[ ]` | |

---

## 4. Format Laporan Akhir yang Harus Dihasilkan Agent
Setelah selesai memeriksa proyek, tampilkan ringkasan dengan format:
1. **Skor Kesiapan:** `X / 10 Syarat Umum` & `Y / 3 Kriteria Selesai`.
2. **Hasil `flutter analyze`:** Ringkasan error/warning/info.
3. **Tabel Audit Lengkap** yang sudah terisi status `[PASS]` / `[PARTIAL]` / `[FAIL]` beserta bukti path file.
4. **Rekomendasi Perbaikan Prioritas** (hanya untuk poin yang belum `[PASS]`).