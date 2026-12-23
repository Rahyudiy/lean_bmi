# MASTER CONTROL PROMPT (MCP) — LEAN UI REDESIGN (AIRY BLUE & GLASSMORPHISM)

Bertindaklah sebagai Senior Flutter UI/UX Engineer. Rombak dan bangun seluruh tampilan antarmuka aplikasi **Lean** (`lean_bmi_calc`) dengan mengadopsi estetika visual yang bersih, lega (*generous whitespace*), gradasi biru langit lembut di area atas, lapisan *glassmorphism*, serta aksen hitam *charcoal* yang natural.

---

## 1. DESIGN SYSTEM & TOKENS (`lib/core/constants/app_colors.dart`)

### A. Palet Warna
- **Canvas & Whitespace:**
  - `bgPrimary`: `#F7F9FC` (putih kebiruan sangat lembut sebagai dasar layar)
  - `surfacePure`: `#FFFFFF`
- **Ambient Blue Gradient (Header Wash):**
  - `skyGlowTop`: `#CFE2FF`
  - `skyGlowMid`: `#E6F0FF`
  - Fade transparan ke `#F7F9FC` di bagian tengah layar.
- **Charcoal Natural Black (Teks & Tombol Utama):**
  - `charcoal`: `#16181D` (pengganti hitam pekat `#000000` agar terlihat lembut dan organik untuk heading `"Lean"`, angka utama, dan tombol CTA)
  - `charcoalSoft`: `#262932`
  - `textSecondary`: `#68707E`
  - `textMuted`: `#9BA3B0`
- **Glassmorphism & Border:**
  - `glassFill`: `Colors.white.withValues(alpha: 0.72)`
  - `glassBorder`: `Colors.white.withValues(alpha: 0.90)` (ketebalan `1.2px`)
  - `cardShadow`: `Color(0xFF1E293B).withValues(alpha: 0.05)` (`blurRadius: 24`, `offset: Offset(0, 8)`)
- **Aksen Biru Glowing (Tombol Aksi Utama & Highlight):**
  - `periwinkleStart`: `#6B9EFF`
  - `periwinkleEnd`: `#9EC0FF`
- **Badge Semantik Kategori BMI (Soft Pill):**
  - `Kurus` ($< 18.5$): Teks `#0284C7`, Fill `#E0F2FE`
  - `Normal` ($18.5 - 24.9$): Teks `#15803D`, Fill `#DCFCE7`
  - `Gemuk` ($25.0 - 29.9$): Teks `#B45309`, Fill `#FEF3C7`
  - `Obesitas` ($\ge 30.0$): Teks `#B91C1C`, Fill `#FEE2E2`

### B. Tipografi (`google_fonts`)
- Gunakan `GoogleFonts.plusJakartaSans` (atau `GoogleFonts.poppins`) di seluruh aplikasi.
- **Heading Halaman Utama:** Selalu menampilkan nama aplikasi **"Lean"** (`fontSize: 24`, `FontWeight.w700`, warna `#16181D`, `letterSpacing: -0.6`) didampingi ikon vektor minimalis (`Icons.spa_rounded` atau `Icons.monitor_weight_outlined` — **jangan gunakan emoji** pada komponen UI).

---

## 2. KOMPONEN GLASSMORPHISM REUSABLE (`lib/widgets/glass_container.dart`)
Buat widget pembungkus `GlassContainer` menggunakan `ClipRRect` + `BackdropFilter(filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16))` dengan `borderRadius: BorderRadius.circular(24)`, background `glassFill`, border putih tipis `glassBorder`, dan bayangan halus `cardShadow`.

---

## 3. SPESIFIKASI HALAMAN (SCREENS)

### 1. `lib/screens/splash_screen.dart` (Layar Pembuka)
- **Header Gradient:** Area atas (45% layar) memakai radial/linear gradient biru lembut (`#CFE2FF` -> `#E6F0FF` -> `#F7F9FC`) dengan logo `"Lean"` di bagian atas tengah (`#16181D`, `w700`).
- **Center Card / Visual:** Elemen ilustrasi/ikon kesehatan bertumpuk dengan bingkai putih membulat (*rounded pill frames*) dan bayangan lembut di tengah layar.
- **Bottom Section:** Heading `"Pantau indeks massa tubuh lebih mudah."` (`#16181D`, `24px`, `w700`), subteks singkat (`#68707E`), dan tombol penuh berbentuk kapsul (*stadium border*) berwarna solid charcoal `#16181D` bertuliskan `"Mulai Sekarang"` yang mengarah ke `HistoryListScreen`.

### 2. `lib/screens/history_list_screen.dart` (Halaman Utama & Daftar Riwayat)
- **Background Stack:** Lapisan paling bawah memiliki gradasi biru langit lembut di 35% bagian atas layar yang memudar ke `#F7F9FC`.
- **Top Header (`SafeArea`):**
  - Kiri: Ikon brand + Heading **"Lean"** (`24px`, `w700`, `#16181D`) dengan sublabel kecil di atasnya (misal `"Personal Body Tracker"`).
  - Kanan: Tombol lingkaran *glass* (`42x42`) dengan ikon filter/reset.
- **Hero Summary Card (Glassmorphism):**
  - Kartu kaca di bagian atas menampilkan ringkasan skor BMI terakhir (atau ajakan hitung pertama jika masih kosong), lengkap dengan ikon bulat bergradasi biru di kiri atas dan dua tombol kapsul berdampingan di bawahnya:
    - Kiri: Tombol kapsul solid charcoal (`#16181D`) `"Hitung BMI"` $\rightarrow$ buka `BmiFormScreen`.
    - Kanan: Tombol kapsul putih transparan `"Info Kategori"` $\rightarrow$ tampilkan bottom sheet panduan kategori BMI.
- **Section "Riwayat Pengukuran" + Filter Pills:**
  - Deretan *horizontal filter chips* berbentuk kapsul (`Semua`, `Kurus`, `Normal`, `Gemuk`, `Obesitas`). Chip aktif berwarna solid charcoal (`#16181D`, teks putih); chip non-aktif berwarna putih *glass* dengan teks `#16181D`.
- **Daftar Kartu (`ListView.builder`):**
  - Setiap item memakai `GlassContainer` (`radius: 22`, padding `16`) berisi: avatar inisial/ikon kategori berbingkai bulat, Nama lengkap (`#16181D`, `w700`), tanggal & detail `berat kg • tinggi cm` (`#68707E`), skor BMI (`22px`, `w800`, `#16181D`), pill badge kategori, serta tombol aksi **Ubah** dan **Hapus** yang rapi.
  - Jika kosong, tampilkan *empty state* bersih bertuliskan `"Belum ada data"` di dalam `GlassContainer`.
- **Floating Bottom Dock:**
  - Di bagian bawah layar (`Positioned` melayang), tampilkan bar navigasi kapsul *glassmorphism* (untuk switch tampilan `Semua Riwayat` & `Statistik Ringkas`) yang berdampingan dengan tombol lingkaran besar (`56x56`) bergradasi biru glowing (`#6B9EFF` -> `#9EC0FF`) berisi ikon `+` putih untuk menambah data baru.

### 3. `lib/screens/bmi_form_screen.dart` (Halaman Form Hitung & Ubah)
- **Layout:** Latar `#F7F9FC` dengan ambient blue wash di bagian atas.
- **Header:** Tombol kembali lingkaran *glass* (`42x42`) di kiri, Heading **"Lean"** di tengah/kiri, dan subjudul mode (`"Hitung BMI Baru"` atau `"Ubah Data BMI"`).
- **Form Container (`GlassContainer`):**
  - Bungkus input di dalam kartu kaca ber-padding lega (`20px`).
  - Gunakan `Form` (`GlobalKey<FormState>`) dan `TextFormField` dengan gaya *filled white* (`#FFFFFF`), sudut membulat (`16px`), border halus `#E2E8F0`, dan label tegas berwarna `#16181D`:
    1. **Nama Lengkap** (wajib diisi)
    2. **Berat Badan (kg)** (numerik desimal, validasi $> 0$)
    3. **Tinggi Badan (cm)** (numerik desimal, validasi $> 0$)
    4. **Tanggal** (read-only dengan `showDatePicker`)
- **Submit Button:** Tombol kapsul penuh (`height: 54`) berwarna solid charcoal `#16181D` bertuliskan `"Simpan Hasil BMI"`.

### 4. `lib/screens/bmi_detail_screen.dart` (Halaman Detail Riwayat)
- **Header:** Tombol kembali lingkaran *glass* + Heading **"Lean"** dan subjudul `"Detail Pengukuran"`.
- **Hero Score Card (`GlassContainer`):**
  - Kartu kaca besar di tengah atas dengan latar gradasi biru lembut internal, menampilkan label `"INDEKS MASSA TUBUH"`, skor BMI besar (`56px`, `w800`, `#16181D`), dan badge kategori berbentuk pill.
- **Detail Metrics Grid / Card:**
  - Kartu putih/kaca berisi rincian `Nama`, `Tanggal`, `Berat Badan (kg)`, dan `Tinggi Badan (cm)` dengan jarak lega (`16px` antar baris).
- **Bottom Action Buttons:**
  - Dua tombol kapsul berdampingan: **"Ubah Data"** (putih *glass* dengan border `#16181D`) dan **"Hapus Riwayat"** (solid charcoal `#16181D` atau merah lembut `#DC2626` dengan dialog konfirmasi `AlertDialog`).

---

## 4. BATASAN TEKNIS
- Gunakan `google_fonts` (`GoogleFonts.plusJakartaSansTextTheme()`) di `lib/main.dart` agar tidak ada error aset font lokal.
- Gunakan `List` state sementara di `HistoryListScreen` agar seluruh interaksi (filter chip, tambah, detail, ubah, hapus dengan konfirmasi dialog) berjalan interaktif di perangkat Android (`SM A546E`) sebelum tahap integrasi `shared_preferences`.
- Pastikan tidak ada deprecated API (`withOpacity` diganti `.withValues(alpha: ...)`) dan lolos `flutter analyze`.