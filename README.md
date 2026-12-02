# Sistem Administrasi Ujian (SAS) — Format Resmi A4

**Aplikasi Web Terpadu Daftar Hadir & Berita Acara (DHBA), Rekap Kehadiran Harian per Tingkat, dan Pakta Integritas Ujian (Format A4 PDF, ZIP & Excel `.xlsx`)**  
**SMK NEGERI FYJ CHANNEL** — Berbasis **Google Apps Script** & **Google Spreadsheet Database Relasional** (`v2.0.2 / Build 76`).

---

## 🌟 Fitur Utama & Modul Aplikasi

### 1. Layanan Publik Pengawas & Panitia (Tanpa Login Google)
Dapat dibuka langsung dari **HP, Tablet, maupun Laptop/PC** melalui link Web App resmi **`.../exec`** (akses *Anyone Anonymous*):
- **Beranda Publik (`?page=index`)**: Antarmuka responsif desktop & grid ringkas mobile dengan bottom drawer navigation.
- **Formulir Terpadu DHBA — Daftar Hadir & Berita Acara (`?page=dhba`)**:
  - **Sekali Input untuk Dua Dokumen**: Pengawas cukup memilih jadwal, kelas, mata pelajaran, ruang, sesi, **Waktu Mulai - Selesai** *(bisa diketik langsung atau dipilih dari dropdown format 24 jam)*, menandai status kehadiran peserta (`H`, `D`, `I`, `S`, `A`), mencatat kejadian/blangko, mengunggah maksimal 4 foto dokumentasi, dan membubuhkan tanda tangan Pengawas 1 & 2.
  - **Sinkronisasi Otomatis**: Rekap hadir/tidak hadir dari Daftar Hadir otomatis mengisi jumlah peserta di Berita Acara.
  - **Pratinjau Kertas A4 Ganda**: Tersedia tombol switcher **Daftar Hadir (1 Halaman A4)** dan **Berita Acara (2 Halaman A4)** lengkap dengan tombol cetak/unduh PDF A4 serta ekspor Excel Daftar Hadir.
- **Pakta Integritas Ujian (`?page=pakta-integritas`)**: Surat pernyataan resmi Pengawas Ruang & Panitia Pelaksana berstandar A4 dengan tanda tangan digital, simpan PDF otomatis ke Google Drive, dan modal Arsip Pakta Integritas.
- **Arsip Dokumen Publik (`?page=arsip`)** & **Pratinjau Cetak A4 (`?page=preview`)**.

### 2. Panel Administrator (`?page=login` -> `?page=dashboard`)
- **Dashboard Sistem (`?page=dashboard`)**: Statistik real-time seluruh master data & sesi ujian, peringatan kelengkapan DH & BA, Ringkasan Kelas, Log Aktivitas Sistem, serta pintasan langsung ke Google Sheets & Google Drive.
- **Master Data**:
  - Kelas (`?page=kelas`), Siswa (`?page=siswa`), Guru & Pengawas (`?page=guru`), Mata Pelajaran (`?page=mapel`), dan Impor Massal Excel (`?page=import`).
- **Rekap dan Laporan**:
  - **Rekap Kehadiran (`?page=rekap-kehadiran`)**: Matriks rekap kehadiran per kelas lintas seluruh mata pelajaran, cetak matriks A4, & ekspor Excel.
  - **Rekap Kehadiran Harian per Tingkat (`?page=rekap-harian`)**: Pemantauan kehadiran siswa harian lintas kelas dalam tingkat yang sama (`X`, `XI`, `XII`), pill *Tanggal Ujian Terdata*, 5 filter mendatar (*Tanggal, Tingkat, Kelas, Status Tampil, Mata Pelajaran*), 7 kartu statistik berwarna, **Cetak Dokumen A4 (Portrait & Landscape)** dengan TTD rapi pada halaman yang tepat, & ekspor Excel.
  - **Arsip Daftar Hadir dan Berita Acara (`?page=arsip-dhba`)**: Gabungan terpadu *Arsip Daftar Hadir*, *Arsip Berita Acara*, dan *Audit & Rekonsiliasi Dokumen* dengan:
    - Filter jenis arsip (`Semua`, `DH`, `BA`, `Lengkap`, `Belum Lengkap`), tanggal, kelas, dan pencarian kata kunci.
    - **Auto-Refresh 15d** (tarik ulang otomatis data database setiap 15 detik).
    - **Unduh Sekaligus Berupa File ZIP**: Mengemas seluruh dokumen terpilih/terfilter menjadi berkas **PDF A4** lengkap dengan Kop Surat & TTD digital ke dalam 1 file `.zip` (`Daftar_Hadir/*.pdf` & `Berita_Acara/*.pdf`).
  - **Template Ujian & Redaksi Berita Acara (`?page=template`)**: Editor WYSIWYG redaksi Berita Acara ujian & aktivasi template ujian.
- **Pakta Integritas & Sistem**:
  - Arsip Pakta Integritas (`?page=arsip-pakta-integritas`, dilengkapi *Auto-Refresh 15d*), Template Pakta Integritas (`?page=template-pakta-integritas`), Pengaturan Sistem & Kop Surat (`?page=pengaturan`), Manajemen User RBAC (`?page=users`), dan Profil (`?page=profil`).

---

## 📱 Cara Penggunaan Lintas Perangkat (Laptop & Smartphone)

1. **Untuk Pengawas Ruang / Panitia (HP atau Laptop)**:
   - Buka link resmi Web App (`https://script.google.com/.../exec`) — **tidak memerlukan login akun Google** (berjalan sebagai *Execute as Me / Anyone Anonymous*).
   - Pilih **Daftar Hadir & Berita Acara (DHBA)** -> lengkapi jadwal (gunakan input atau dropdown waktu 24 jam), centang kehadiran siswa, isi catatan & unggah foto dokumentasi (bisa langsung dari kamera HP), tanda tangani, periksa **Pratinjau Kertas A4 (Daftar Hadir / Berita Acara)**, lalu klik **Simpan DHBA ke Database** atau **Cetak / Unduh PDF**.
2. **Untuk Operator / Administrator Sekolah**:
   - Buka menu **Admin** -> masuk dengan akun masing-masing (`admin` / `operator`).
   - Gunakan **Rekap Kehadiran Harian per Tingkat** untuk memantau siswa Sakit/Izin/Dispensasi/Alpha harian per jenjang kelas.
   - Gunakan **Arsip Daftar Hadir dan Berita Acara** untuk memverifikasi kelengkapan dokumen sesi secara real-time (**Auto-Refresh 15d**) serta mengunduh arsip PDF secara massal dalam 1 klik lewat tombol **Unduh Sekaligus File ZIP**.

---

## 🗄️ Arsitektur Cloud & Dokumentasi Teknis

- **Performa Cepat & Fleksibel**: `CacheService` (termasuk chunked cache gambar Base64 Kop Surat & Logo), SSR selektif (melewati bundel penuh pada halaman ringan), pemangkasan Base64 berat pada payload daftar ringkas, `AppStore` SWR berdeduplikasi, serta API fleksibel `apiGetDataSlices()` selain `apiGetInitialData()`, `apiSaveDHBA()`, `apiGetDHBAData()`, dan `apiGetBulkDocumentsForZip()`.
- **Anti-Redirect `/dev`**: Navigasi selalu dipaksa menuju `/exec` dari `web_app_url` atau fallback deployment resmi agar selalu bisa dibuka di perangkat lain.
- **Basis Data 12 Sheet Google Spreadsheet**: `Pengaturan`, `Kelas`, `Siswa`, `Guru`, `Mapel`, `TemplateUjian`, `Absensi`, `BeritaAcara`, `Users`, `ActivityLogs`, `PaktaIntegritas`, dan `TemplatePaktaIntegritas`.
- **Dokumen Referensi Proyek**:
  - [`Catatan.md`](Catatan.md) — **Wajib dibaca** sebelum modifikasi atau update kode
  - [`README_DEPLOY.md`](README_DEPLOY.md) — Panduan lengkap deploy ke Spreadsheet & Apps Script baru
  - [`SKEMA_DATABASE_SPREADSHEET.md`](SKEMA_DATABASE_SPREADSHEET.md) — Skema lengkap 12 tabel Spreadsheet
  - [`Push to Apps Script.cmd`](Push%20to%20Apps%20Script.cmd) — Skrip push otomatis Windows (Run as Administrator)

---

© 2026 SMK NEGERI FYJ CHANNEL — Sistem Administrasi Ujian (SAS) Berbasis Cloud.
