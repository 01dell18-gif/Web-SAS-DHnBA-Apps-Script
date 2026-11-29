# Sistem Administrasi Ujian (SAS) — Format Resmi A4

**Generator Daftar Hadir, Berita Acara, dan Pakta Integritas Ujian (Format A4 PDF & Excel `.xlsx`)**  
**SMK NEGERI FYJ CHANNEL** — Berbasis **Google Apps Script** & **Google Spreadsheet Database Relasional** (`v1.6.9 / Build 70`).

---

## 🌟 Fitur Utama

1. **Multi-Page Web App Google Apps Script (Web Publik & Panel Admin)**
   - **Web Publik**:
     - Beranda Publik (`?page=index`) — responsif desktop & grid 2 kolom ringkas di mobile
     - Generator Daftar Hadir Ujian Resmi A4 (`?page=absensi`)
     - Generator Berita Acara Ujian Resmi A4 (`?page=berita-acara`) — 2 halaman A4 dengan unggah foto bukti pengawasan
     - Formulir Pakta Integritas Pengawas Ruang & Panitia Pelaksana (`?page=pakta-integritas`) — ekspor PDF ke perangkat & Google Drive + popup Arsip Pakta Integritas
     - Arsip Dokumen Publik Pengawas (`?page=arsip`)
     - Pratinjau & Cetak Dokumen A4 (`?page=preview`)
   - **Panel Administrator** (`?page=login` -> `?page=dashboard`):
     - Dashboard Sistem (`?page=dashboard`) — statistik real-time, Ringkasan Kelas & Catatan Aktivitas Sistem sejajar 2 kolom
     - Master Data: Kelas (`?page=kelas`), Siswa (`?page=siswa`), Guru & Pengawas (`?page=guru`), Mata Pelajaran (`?page=mapel`), dan Impor Excel (`?page=import`)
     - Rekap & Laporan: Rekap Kehadiran (`?page=rekap-kehadiran`), Arsip Daftar Hadir (`?page=admin-absensi`), Arsip Berita Acara (`?page=admin-berita-acara`), dan Audit & Rekonsiliasi Dokumen (`?page=rekonsiliasi`, dilengkapi **Auto-Refresh 15d**)
     - Pakta Integritas: Arsip Pakta Integritas (`?page=arsip-pakta-integritas`, dilengkapi **Auto-Refresh 15d**) dan Manajemen Template Pakta Integritas (`?page=template-pakta-integritas`)
     - Sistem: Manajemen Template Berita Acara (`?page=template`), Pengaturan Sekolah, Kop Surat, Drive & Link `/exec` (`?page=pengaturan`), Manajemen User RBAC (`?page=users`), dan Profil (`?page=profil`)

2. **Pratinjau & Ekspor PDF Kertas A4 Akurat**
   - Mode **Full Layar** & **Pas Layar** otomatis menyesuaikan lebar layar di desktop maupun smartphone.
   - Konversi aset Kop Surat & Logo ke **Base64 / Canvas** sehingga kop surat dan tanda tangan digital tampil konsisten di pratinjau, cetak browser, maupun ekspor PDF (`html2pdf` + arsip Google Drive).

3. **Arsitektur Kecepatan Tinggi & Sinkronisasi Cloud**
   - **Server ScriptCache (`CacheService`)**: Cache memori script dengan auto-invalidasi saat mutasi data serta chunking cache besar untuk gambar Base64 (`sas_kop_base64`, `sas_logo_base64`, `sas_initial_data_bundle`).
   - **Single-Trip Initial RPC (`apiGetInitialData`)**: Mengambil seluruh master data, pengaturan, template, dan riwayat dokumen dalam 1 kali panggilan server, ditambah `apiGetRekonsiliasiData()` & `apiGetPaktaIntegritasArchives()` untuk *Auto-Refresh 15d* yang ringan.
   - **Resolusi URL `/exec` Otomatis**: Sistem memprioritaskan URL deploy `/exec` dan mencegah pengalihan ke `/dev` saat berpindah halaman atau masuk ke Dashboard Admin.

4. **Basis Data Google Spreadsheet Relasional (12 Sheet)**
   - `Pengaturan`, `Kelas`, `Siswa`, `Guru`, `Mapel`, `TemplateUjian`, `Absensi`, `BeritaAcara`, `Users`, `ActivityLogs`, `PaktaIntegritas`, dan `TemplatePaktaIntegritas`.

5. **Dokumentasi Proyek**
   - [Panduan Lengkap Penerapan ke Database & Apps Script Baru (`README_DEPLOY.md`)](README_DEPLOY.md)
   - [Skema Lengkap 12 Sheet Database Spreadsheet (`SKEMA_DATABASE_SPREADSHEET.md`)](SKEMA_DATABASE_SPREADSHEET.md)
   - Skrip Push Otomatis Windows: [`Push to Apps Script.cmd`](Push%20to%20Apps%20Script.cmd)

---

## 🚀 Ringkasan Cepat Penerapan (Deploy ke Akun / Sekolah Baru)

1. Buat Google Spreadsheet kosong di [Google Sheets](https://sheets.new), salin **Spreadsheet ID**-nya, lalu tempel ke `TARGET_SPREADSHEET_ID` di [Code.gs](Code.gs) *(atau ubah nanti langsung lewat menu **Pengaturan** di web tanpa edit kode)*.
2. Siapkan project Apps Script baru dan aktifkan **Google Apps Script API** di [script.google.com/home/usersettings](https://script.google.com/home/usersettings).
3. Jalankan [`Push to Apps Script.cmd`](Push%20to%20Apps%20Script.cmd) (otomatis *Run as Administrator*), tempelkan URL Project Apps Script baru Anda, lalu tunggu `31` file proyek (`Code.gs`, `appsscript.json`, dan `29` file `.html`) ter-push otomatis.
4. Di editor Apps Script, jalankan fungsi **`setupSpreadsheetDatabase`** sekali untuk membuat 12 sheet & mengisi data awal.
5. Klik **Terapkan (*Deploy*) > Penerapan baru (*New deployment*) > Aplikasi Web (*Web App*)** dengan **Execute as: `Me`** dan **Who has access: `Anyone`**.
6. Salin link **`.../exec`** yang muncul, buka Web App, login Admin (`admin` / `admin123`), lalu simpan link **`.../exec`** tersebut di **Pengaturan > Link Deploy Web App (`web_app_url`)**.

Panduan langkah demi langkah lengkap beserta pemetaan tombol tersedia di [README_DEPLOY.md](README_DEPLOY.md).

---

© 2026 SMK NEGERI FYJ CHANNEL — Sistem Administrasi Ujian (SAS) Berbasis Cloud.
