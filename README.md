<p align="center"><img src="assets/branding/studylog_icon_1024.png" width="112" alt="Ikon StudyLog"></p>
<h1 align="center">StudyLog</h1>
<p align="center">Catatan kuliah yang mengikuti jadwalmu dan tetap bisa digunakan tanpa internet.</p>
<p align="center"><a href="https://drive.google.com/file/d/1VawqErV_PF8KuG7oNVX-FZudcpfxo3sF/view?usp=sharing">Video demo</a> · <a href="#cuplikan-layar">Cuplikan layar</a> · <a href="#instalasi">Instalasi</a> · <a href="https://github.com/nandarifaldo9-sudo/StudyLog">Repositori</a></p>
<p align="center">Tugas UTS kelompok · Pemrograman Aplikasi Bergerak · Universitas Mulia</p>

StudyLog adalah aplikasi pendamping akademik Android yang dibangun dengan Flutter. Jadwal, catatan, profil, dan prestasi tersimpan di perangkat. Catatan memakai SQLite lokal sehingga tetap tersedia setelah aplikasi ditutup.

---

## Integrasi Profil Mahasiswa

Fitur dari proyek [Tugas Aplikasi Profile Mahasiswa](https://github.com/nandarifaldo9-sudo/Tugas-Aplikasi-Profile-Mahasiswa) telah disatukan ke navigasi StudyLog. Kode sumber profil dipelajari dari salinan lokal proyek tersebut; antarmuka dan penyimpanannya diimplementasikan ulang agar mengikuti data StudyLog.

- **Profil mahasiswa**: nama, NIM, program studi, kampus, email opsional, dan foto dari galeri. Sebelum disimpan, foto dapat digeser, diperbesar, diperkecil, dan dimiringkan dalam bingkai tetap 1:1. Form memvalidasi isian wajib dan format email. Identitas disimpan dengan `shared_preferences`; foto hasil edit disalin ke penyimpanan aplikasi di perangkat.
- **Mata kuliah saya**: katalog mengikuti jadwal yang aktif dan catatan tersimpan, termasuk catatan dari kelas yang sudah tidak terjadwal. Detail menampilkan jadwal mingguan dan membuka daftar catatan dengan filter mata kuliah.
- **Prestasi saya**: tambah, ubah, dan hapus pencapaian dengan judul, tingkat, tahun, dan keterangan. Data tersimpan lokal; aplikasi tidak menampilkan prestasi contoh sebagai data pengguna.
- **Dashboard**: menampilkan nama mahasiswa setelah profil diisi, dengan akses cepat ke halaman Profil melalui ikon di AppBar.

Profil dan prestasi disimpan di perangkat yang sama. Foto profil dapat diganti atau dihapus dari form Ubah Profil. Belum ada sinkronisasi akun atau cadangan otomatis. Fitur lanjutan yang paling berguna untuk mahasiswa adalah pengingat tenggat tugas, ekspor/impor cadangan data, dan sinkronisasi antarperangkat jika layanan akun tersedia.

Untuk mengisi foto: buka **Profil Mahasiswa → Isi profil/Ubah profil → Pilih foto profil**, pilih gambar dari galeri, sesuaikan posisi dan kemiringannya, lalu konfirmasi editor. Periksa pratinjau, lengkapi identitas, dan tekan **Simpan profil**. Tombol **Sesuaikan lagi** membuka ulang editor sebelum menyimpan; foto juga dapat diganti atau dihapus dari form yang sama. Membatalkan editor tidak mengubah foto sebelumnya.

---

## Identitas Visual

Antarmuka memakai konsep **Modern Academic Heritage**: Oxford Blue (`#002147`), latar ivory (`#F7F5EF`), aksen muted gold (`#B5A27A`), dan crimson (`#A51C30`) secara terbatas. Judul memakai Libre Baskerville; teks fungsional memakai Source Sans 3. Keduanya dibundel sebagai aset lokal agar tetap tampil saat perangkat tanpa internet. Lisensi OFL tersedia di `assets/fonts/`.

Ikon StudyLog memakai buku berwarna ivory dengan penanda crimson di atas latar navy. Aset yang sama digunakan pada header aplikasi dan ikon Android, termasuk ikon adaptif pada Android 8 dan versi yang lebih baru. Logo universitas lain tidak digunakan. Warna identitas tiap mata kuliah tetap mengikuti data aplikasi.

Sumber font: [Libre Baskerville](https://github.com/google/fonts/tree/main/ofl/librebaskerville) dan [Source Sans 3](https://github.com/google/fonts/tree/main/ofl/sourcesans3).

---

## Penyempurnaan Pengalaman Pengguna

- Seluruh layar memakai jarak, sudut, warna, input, dan tombol yang konsisten. Kartu dipakai untuk informasi yang perlu dikelompokkan; detail catatan dan editor memberi lebih banyak ruang baca dan tulis. Dashboard memadatkan kartu kelas dan ringkasan agar jadwal lebih cepat terlihat pada ponsel kecil; daftar kosong menonjolkan cara memulai catatan.
- Halaman jadwal, kelola jadwal, mata kuliah, dan prestasi memberi petunjuk singkat. Pada detail catatan, **Ubah** menjadi aksi utama dan **Hapus** tampil sebagai aksi sekunder dengan warna peringatan.
- Navigasi utama terdiri dari **Hari Ini, Jadwal, dan Catatan**, dengan garis emas tipis di atas menu aktif. Profil tetap tersedia dari ikon di halaman Hari Ini.
- Dashboard menampilkan kuliah berikutnya atau yang sedang berlangsung, empat angka harian dalam satu panel ringkas, serta urutan kelas hari ini dengan status teks dan ikon.
- Tombol Tambah catatan pada jadwal memakai navy; warna mata kuliah tetap terlihat pada garis aksen. Katalog Mata Kuliah Saya memakai daftar dengan pemisah tipis.
- Editor menampilkan jumlah kata, status dan waktu simpan draft. Saat menekan Back, perubahan draft terbaru disimpan terlebih dahulu; perubahan catatan yang belum disimpan meminta konfirmasi.
- Riwayat catatan dapat dicari melalui judul, isi, dan mata kuliah, lalu difilter berdasarkan mata kuliah atau favorit, diurutkan berdasarkan tanggal, serta dikelompokkan per mata kuliah.
- Favorit dan waktu simpan draft memakai `shared_preferences`; tabel SQLite catatan tidak diubah. Draft terakhir yang masih memiliki jadwal dapat dibuka kembali dari Dashboard.

---

## Fitur

### Dashboard (Beranda)
- Menampilkan **hanya mata kuliah yang berlangsung hari ini**, mengikuti hari pada perangkat secara real time, lengkap dengan **kode mata kuliah dan jam kuliah**.
- Info hari, tanggal, dan jam yang diperbarui setiap menit dan saat aplikasi dibuka kembali.
- **Status kuliah otomatis**: *Akan datang*, *Sedang berlangsung*, atau *Selesai*, mengikuti jam saat ini.
- **Kartu "Kuliah saat ini"** dengan tombol **CATAT SEKARANG** yang langsung membuka form untuk mata kuliah yang sedang berlangsung.
- Setiap mata kuliah punya **card dengan warna khas**, jumlah catatan, dan tombol **TAMBAH CATATAN**.
- Penanda **"Ada draft"** pada mata kuliah yang masih punya catatan belum selesai.
- Jadwal awal pada **Sabtu dan Minggu** kosong; mahasiswa tetap dapat menambahkan kelas pada hari tersebut melalui menu Jadwal.

### Catatan: Create, Read, Update, Delete (CRUD)
| Operasi | Cara |
|---|---|
| **Create** | TAMBAH CATATAN atau CATAT SEKARANG → isi judul dan isi → SIMPAN |
| **Read** | LIHAT SEMUA CATATAN → ketuk catatan untuk membuka layar Detail |
| **Update** | Detail → UBAH → ubah judul/isi → SIMPAN PERUBAHAN |
| **Delete** | Detail → HAPUS → dialog konfirmasi (BATAL / HAPUS) |

- Mata kuliah otomatis mengikuti kartu yang dipilih di Dashboard atau Jadwal; tab Catatan juga menyediakan pemilihan mata kuliah berdasarkan tanggal.
- **Validasi**: field kosong dan field yang hanya berisi spasi ditolak (memakai `trim()`).
- **Tanggal dan jam pembuatan** tampil lengkap pada card dan Detail, contoh: `Jumat, 30 Okt 2026 • 19:28`.
- **Umpan balik**: `SnackBar` untuk status berhasil maupun gagal, serta dialog konfirmasi sebelum menghapus.
- **Draft otomatis** per mata kuliah, tersimpan saat mengetik, saat keluar dari halaman, dan saat aplikasi ditinggalkan. Draft dipulihkan ketika form dibuka lagi, walau aplikasi sempat ditutup total.
- **Penyimpanan permanen di SQLite**: catatan tetap ada setelah aplikasi ditutup total dan dibuka kembali.

### Pengembangan pilihan (PjBL)

**1. Pencarian**
- Kolom cari di layar **Semua Catatan**, dengan tombol hapus pencarian (✕).
- Mencocokkan **judul, isi, atau mata kuliah**, tidak membedakan huruf besar/kecil.
- Hasil langsung berubah saat mengetik, dengan jumlah hasil dan pesan saat tidak ada yang cocok.
- Logika ada di `CatatanViewModel.telusuri()`, sehingga layar tidak berisi logika pencarian.

**2. Urutkan catatan**
- Ikon urut di AppBar layar **Semua Catatan** memilih **Terbaru dulu** atau **Terlama dulu**.
- Urutan berlaku bersama pencarian, filter mata kuliah, dan filter favorit.
- Logika ada di `CatatanViewModel.telusuri(..., urutan:)` dan enum `UrutanCatatan`.

---

## Cuplikan Layar

Dua belas tangkapan layar berikut diambil langsung dari perangkat Android. Sepuluh layar awal berasal dari APK debug sebelumnya; form dan editor foto profil berasal dari APK release terbaru. Editor memakai ikon StudyLog sebagai gambar uji, tanpa foto pribadi.

| Hari Ini | Jadwal | Semua Catatan |
|:---:|:---:|:---:|
| <img src="screenshots/modern-academic-heritage/dashboard.png" width="190" alt="Dashboard Hari Ini StudyLog"> | <img src="screenshots/modern-academic-heritage/jadwal.png" width="190" alt="Jadwal kuliah"> | <img src="screenshots/modern-academic-heritage/catatan.png" width="190" alt="Daftar Semua Catatan dalam keadaan kosong"> |
| Editor Catatan | Kelola Jadwal | Form Tambah Mata Kuliah |
| <img src="screenshots/modern-academic-heritage/editor.png" width="190" alt="Editor Tambah Catatan"> | <img src="screenshots/modern-academic-heritage/kelola_jadwal.png" width="190" alt="Halaman Kelola Jadwal"> | <img src="screenshots/modern-academic-heritage/form_jadwal.png" width="190" alt="Form menambah mata kuliah pada jadwal"> |
| Profil Mahasiswa | Mata Kuliah Saya | Detail Mata Kuliah |
| <img src="screenshots/modern-academic-heritage/profil.png" width="190" alt="Profil Mahasiswa yang belum diisi"> | <img src="screenshots/modern-academic-heritage/mata_kuliah.png" width="190" alt="Katalog Mata Kuliah Saya"> | <img src="screenshots/modern-academic-heritage/detail_mata_kuliah.png" width="190" alt="Detail jadwal dan catatan mata kuliah"> |
| Prestasi Saya | Form Foto Profil | Editor Foto 1:1 |
| <img src="screenshots/modern-academic-heritage/prestasi.png" width="190" alt="Daftar Prestasi Saya dalam keadaan kosong"> | <img src="screenshots/modern-academic-heritage/form_profil_foto.png" width="190" alt="Form Ubah Profil dengan tombol Pilih foto profil"> | <img src="screenshots/modern-academic-heritage/editor_foto_profil.png" width="190" alt="Editor foto profil dengan rasio 1:1 dan kontrol kemiringan"> |

---

## Video Demo

- **Tautan:** https://drive.google.com/file/d/1VawqErV_PF8KuG7oNVX-FZudcpfxo3sF/view?usp=sharing
- **Durasi:** 4 Menit 55 Detik
- **Isi video:** Create, Read, Update, Delete, membuka ulang aplikasi untuk membuktikan data tetap ada, lalu dua fitur tambahan (Pencarian dan Urutkan).

> Catatan: tanggal perangkat saat merekam sengaja diatur ke hari kuliah (Senin–Jumat) supaya dashboard menampilkan mata kuliah hari itu.

---

## Instalasi

### Prasyarat

| Kebutuhan | Keterangan |
|---|---|
| Flutter SDK | Dikembangkan dengan Flutter 3.47.4 (channel stable) |
| Android Studio | Dengan plugin **Flutter** dan **Dart** |
| Android SDK | Beserta emulator (AVD), atau HP Android dengan USB debugging aktif |
| Git | Untuk mengambil kode dari GitHub |

Periksa kesiapan lingkungan:

```bash
flutter doctor
```

Bagian Flutter, Android toolchain, dan Android Studio harus bertanda ✓.

### Langkah instalasi

```bash
# 1. Ambil kode
git clone https://github.com/nandarifaldo9-sudo/StudyLog.git
cd StudyLog

# 2. Ambil dependensi
flutter pub get
```

Dependensi utama di `pubspec.yaml`:

| Paket | Fungsi |
|---|---|
| `provider` | State management (`ChangeNotifier`) |
| `sqflite`, `path` | Database SQLite lokal |
| `shared_preferences` | Penyimpanan draft, jadwal, profil, prestasi, dan favorit |
| `image_picker`, `image_cropper`, `path_provider` | Memilih, menyesuaikan, dan menyimpan foto profil di direktori aplikasi |

---

## Cara Menjalankan

### 1. Siapkan perangkat

- **Emulator:** Android Studio → **Tools → Device Manager** → buat dan jalankan Virtual Device.
- **HP Android:** aktifkan *Developer options* dan *USB debugging*, sambungkan lewat USB, lalu setujui kotak "Allow USB debugging".

Pastikan perangkat terbaca:

```bash
flutter devices
```

### 2. Jalankan aplikasi

```bash
flutter run
```

Atau di Android Studio: pilih perangkat di toolbar, lalu klik tombol hijau **▶ Run** (`Shift+F10`).

### 3. Perintah berguna

| Perintah | Fungsi |
|---|---|
| `r` (di terminal `flutter run`) | Hot reload |
| `R` | Hot restart |
| `flutter analyze` | Analisis statis kode |
| `flutter test` | Menjalankan seluruh pengujian |
| `flutter clean` | Membersihkan cache build |
| `flutter run --release` | Jalankan mode release (tanpa koneksi debug) |

### Build dan instal APK release

```bash
flutter build apk --release
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

APK release tersedia di `build/app/outputs/flutter-apk/app-release.apk`. Konfigurasi Android saat ini menandatangani build release dengan kunci debug untuk pengujian langsung di perangkat; distribusi publik memerlukan kunci rilis milik pengembang.

### 4. Mencoba aplikasi pada hari non-kuliah

Aplikasi membaca hari dan jam dari perangkat. Di luar hari kuliah, tombol tambah catatan tidak tersedia. Untuk mencoba:

1. Buka **Settings → Date & time**, matikan pengaturan tanggal dan waktu otomatis.
2. Atur ke hari kuliah, misalnya **Jumat pukul 19:30** (Jaringan Nirkabel sedang berlangsung).
3. Tutup total lalu buka kembali aplikasi.
4. Setelah selesai, nyalakan lagi pengaturan otomatis.

## Struktur Proyek

> Susunan berikut disesuaikan dengan isi repository. Jalankan `tree lib /F` untuk memeriksa susunan terbaru.

```text
StudyLog/
├── android/                          # Konfigurasi platform Android
├── lib/
│   ├── main.dart                     # Titik masuk: ViewModel + repository SQLite + Provider
│   ├── data/
│   │   ├── jadwal.dart               # Jadwal kuliah, status, format tanggal dan jam
│   │   ├── draft_keys.dart           # Kunci penyimpanan draft per mata kuliah
│   │   ├── database_helper.dart      # Membuka studylog.db, membuat dan memigrasi tabel
│   │   ├── catatan_repository.dart   # Kontrak CRUD + SqliteCatatanRepository
│   │   └── memori_catatan_repository.dart  # Repository memori untuk pengujian
│   ├── models/
│   │   └── catatan.dart              # Model catatan + toMap()/fromMap()
│   ├── theme/
│   │   ├── desain.dart
│   │   └── warna_mata_kuliah.dart    # Warna unik setiap mata kuliah
│   ├── viewmodels/
│   │   ├── catatan_view_model.dart   # CatatanViewModel (ChangeNotifier), UrutanCatatan
│   │   ├── jadwal_view_model.dart    # JadwalViewModel (ChangeNotifier)
│   ├── screens/
│   │   ├── dashboard_page.dart       # Beranda: jam real time, mata kuliah hari ini
│   │   ├── daftar_catatan_page.dart  # Semua Catatan: cari + urutkan
│   │   ├── detail_catatan_page.dart  # Detail: isi lengkap, UBAH, HAPUS
│   │   ├── tambah_catatan_page.dart  # Form tambah/ubah, validasi, draft
│   │   ├── home_shell.dart 
│   │   ├── jadwal_page.dart
│   │   ├── kelola_jadwal_page.dart
│   │   └── tambah_dari_daftar.dart
│   └── widgets/
│       ├── mata_kuliah_card.dart     # Card mata kuliah + tombol tambah catatan
│       ├── dialog_pindah_kelas.dart
│       ├── editor_jadwal_dialog.dart
│       ├── pemilih_tanggal.dart
│       └── catatan_card.dart         # Card catatan berwarna (dapat diketuk)
├── test/                             # Pengujian unit dan widget (lihat bagian Pengujian)
├── screenshots/                      # Bukti tangkapan layar
├── pubspec.yaml                      # Dependensi proyek
└── README.md
```

---

## Pengujian

```bash
flutter analyze
flutter test
```

Jalankan `flutter test` untuk melihat jumlah dan hasil seluruh pengujian otomatis.

### Pengujian otomatis (folder `test/`)

| Area | Cakupan |
|---|---|
| Jadwal | Batas jam status kuliah (18:59, 19:00, 20:29, 20:30), tidak ada jadwal akhir pekan, warna unik, sesi tidak bertabrakan |
| Model | `catatan_model_test.dart`: konversi model ke/dari map SQLite |
| ViewModel | Tambah, ubah, hapus, muat, galat, dan persistensi memakai repository memori |
| Navigasi | Alur antarlayar, ubah, dan hapus |
| Pencarian | `pencarian_test.dart`: judul, mata kuliah, tidak ditemukan, hapus pencarian |
| Urutkan | `urutan_test.dart`: terbaru dulu, terlama dulu, urutan bersama pencarian |
| Widget | Dashboard per hari dan jam, form, validasi, draft |

### Matriks uji manual

Isi kolom **Hasil** (Lulus / Gagal) dan **Catatan kendala** setelah mencoba di perangkat.

#### CRUD dan SQLite

| ID | Skenario | Langkah | Ekspektasi | Hasil | Catatan kendala |
|----|----------|---------|------------|-------|-----------------|
| T1 — Create | Tambah catatan | Isi judul + isi → SIMPAN | Item baru muncul | | |
| T2 — Read | Buka daftar dan detail | LIHAT SEMUA CATATAN → buka catatan | Data sesuai input | | |
| T3 — Update | Ubah judul | Detail → UBAH → SIMPAN PERUBAHAN | Data terbaru tampil | | |
| T4 — Delete batal | Hapus lalu Batal | HAPUS → BATAL | Item tidak dihapus | | |
| T5 — Delete setuju | Hapus lalu konfirmasi | HAPUS → HAPUS | Item hilang | | |
| T6 — Persistence | Tutup total dan buka lagi | Swipe dari recent apps, buka lagi | Data masih tersedia | | |
| T7 — Validasi | Simpan field kosong | SIMPAN dengan judul kosong | Pesan validasi tampil | | |

#### Pencarian

| ID | Skenario | Langkah | Yang diharapkan | Hasil | Catatan kendala |
|----|----------|---------|-----------------|-------|-----------------|
| T9 | Cari judul | Daftar → ketik sebagian judul | Hanya catatan yang cocok tampil | | |
| T10 | Cari mata kuliah | Daftar → ketik sebagian nama mata kuliah | Semua catatan mata kuliah itu tampil | | |
| T11 | Tidak ditemukan | Daftar → ketik kata acak | Pesan "Tidak ada catatan yang cocok" | | |
| T12 | Hapus pencarian | Tekan ✕ pada kolom cari | Semua catatan tampil kembali | | |
| T13 | Pencarian + CRUD | Cari → buka Detail → UBAH/HAPUS → kembali | Daftar hasil ikut diperbarui | | |

#### Urutkan

| No | Skenario | Langkah | Yang diharapkan | Hasil | Catatan kendala |
|----|----------|---------|-----------------|-------|-----------------|
| 1 | Terlama dulu | Daftar → ikon urut → Terlama dulu | Catatan terlama di atas | | |
| 2 | Kembali terbaru | Ikon urut → Terbaru dulu | Catatan terbaru di atas | | |
| 3 | Urut + cari | Pilih Terlama dulu → ketik kata kunci | Hasil terfilter dan urut terlama | | |

#### Dashboard, draft, dan tanggal

| ID | Skenario | Langkah | Yang diharapkan | Hasil | Catatan kendala |
|----|----------|---------|-----------------|-------|-----------------|
| D1 | Mata kuliah hari ini | Buka aplikasi pada hari kuliah | Hanya mata kuliah hari itu tampil, lengkap dengan kode dan jam | | |
| D2 | Kuliah saat ini | Atur jam ke dalam sesi kuliah | Kartu "Kuliah saat ini" muncul; CATAT SEKARANG membuka form | | |
| D3 | Akhir pekan | Atur tanggal ke Sabtu | Keterangan tidak ada kuliah, tanpa tombol tambah | | |
| D4 | Draft | Ketik sebagian, tekan Back, buka form lagi | "Ada draft" tampil, isian pulih | | |
| D5 | Tanggal catatan | Simpan catatan, lihat card dan Detail | Tampil `Hari, tgl bln thn • jam` | | |

---

## Riwayat Pengembangan per Milestone

| Milestone | Isi | Berkas utama |
|---|---|---|
| **M1** | Form tambah catatan, validasi, `setState`, `SnackBar`, dashboard jadwal, draft | `dashboard_page.dart`, `tambah_catatan_page.dart`, `data/jadwal.dart` |
| **M2** | Empat layar (Beranda, Daftar, Detail, Form), `Navigator`, state lintas layar dengan `ChangeNotifier` + `Provider` | `daftar_catatan_page.dart`, `detail_catatan_page.dart`, `viewmodels/` |
| **M3** | Penyimpanan permanen SQLite dan CRUD, repository, migrasi database | `database_helper.dart`, `catatan_repository.dart`, `memori_catatan_repository.dart` |
| **Pengembangan** | Pencarian dan Urutkan catatan | `catatan_view_model.dart`, `daftar_catatan_page.dart`, `pencarian_test.dart`, `urutan_test.dart` |
| **Tambahan** | Tanggal lengkap pada catatan, dokumentasi, screenshot | `data/jadwal.dart`, `catatan_card.dart`, `README.md`, `screenshots/` |

## Kontribusi Anggota

> **Isi sebelum dikumpulkan.** Nama, NIM, dan bagian pekerjaan harus sesuai kenyataan. Bukti kontribusi bisa dilihat di riwayat commit dan pull request GitHub.

| No | Nama                   | NIM     | Peran / bagian yang dikerjakan          |
|----|------------------------|---------|-----------------------------------------|
| 1 | Rifaldo Ikhwan Nanda   | 2411026 | M2 - NAVIGASI & STATE (urutan)          | 
| 2 | Fachrel Kiesha Safyolla | 2411018 | M1 - Interaksi Pengguna dan dokumentasi |
| 3 | Dimas Putra Wijaya     | 2411031 | M3 -  LOCAL DATABASE (pencarian)        |
