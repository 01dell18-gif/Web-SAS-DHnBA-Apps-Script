# PANDUAN DEPLOYMENT & DOKUMENTASI LENGKAP SISTEM SAS APPS SCRIPT

Aplikasi Web **Sistem Administrasi Ujian (SAS)** — Generator Terpadu Daftar Hadir & Berita Acara (DHBA), Rekap Harian per Tingkat, & Pakta Integritas Format Resmi A4 (`PDF`, `ZIP` & `Excel .xlsx`)  
Berbasis **Google Apps Script & Google Spreadsheet Database** (`v2.0.2 / Build 76`)  
Sekolah: **SMK NEGERI FYJ CHANNEL**

---

## ⚡ 1. Arsitektur Performa & Pengambilan Data Cepat (*High-Speed Database Architecture*)

1. **Server-Side Script Cache (`CacheService.getScriptCache()`)**:
   - Membaca data master dan bundel awal dari cache memori Google Cloud (`< 10 ms`) serta mendukung *chunked cache* untuk gambar Kop Surat & Logo Base64 besar (`putLargeScriptCacheJson`).
   - Cache otomatis diinvalidasi setiap kali terjadi mutasi data (tambah, edit, hapus, simpan, atau reset).
2. **In-Memory Request Memoization (`_requestTableCache` & `_cachedSpreadsheet`)**:
   - Mencegah pembacaan sheet berulang dalam satu siklus eksekusi Google Apps Script.
3. **SSR Selektif & API Fleksibel (`apiGetInitialData` & `apiGetDataSlices`)**:
   - `apiGetInitialData()` menyertakan data master, pengaturan, template, dan ringkasan ringan dokumen (tanpa string Base64 TTD/foto), sementara halaman ringan (`Index`, `Login`, `Preview`, dll.) melewati SSR bundel penuh agar terbuka seketika. `apiGetDataSlices(slices, forceFresh)` memungkinkan client mengambil sebagian tabel tertentu secara fleksibel.
4. **Polling Cepat *Auto-Refresh 15d* & Unduh ZIP**:
   - Halaman **Arsip Pakta Integritas** (`apiGetPaktaIntegritasArchives`) dan **Arsip Daftar Hadir & Berita Acara** (`apiGetDHBAData`) langsung menarik baris ringkas terbaru dari cache/database setiap **15 detik** tanpa memuat ulang seluruh sheet master, ditambah endpoint `apiGetBulkDocumentsForZip` untuk mengemas PDF A4 massal ke file `.zip`.
5. **Resolusi URL `/exec` Aman Multi-Akun**:
   - Fungsi `getAppUrl()` di `Code.gs` dan `AppJS.html` selalu memprioritaskan URL **`.../exec`** dan menolak URL **`.../dev`** serta `appsscript.json` menggunakan `"access": "ANYONE_ANONYMOUS"` agar pengguna dan perangkat lain dapat mengakses Web App tanpa login Google.

---

## 🧭 2. Peta Halaman, Tombol, & Lokasi Penyimpanan Database

| Halaman / Route | Tombol / Fitur Utama | Fungsi & Perilaku | Sheet / Layanan Penyimpanan |
| :--- | :--- | :--- | :--- |
| **Beranda** (`?page=index`) | Kartu Menu & Drawer Mobile | Akses cepat ke Formulir DHBA, Pakta Integritas, Arsip Publik, & Admin | - |
| **Formulir DHBA** (`?page=dhba`) | **Simpan DHBA ke Database**, **Dropdown Waktu 24 Jam**, **Switcher Pratinjau (DH / BA)**, **Cetak / Ekspor Excel** | Input terpadu satu kali untuk mencatat kehadiran siswa (`H/D/I/S/A`), catatan pelaksanaan, 4 foto dokumentasi, dan TTD pengawas lalu menyimpan sekaligus & mencetak A4 | Sheet `Absensi` & `BeritaAcara` |
| **Pakta Integritas** (`?page=pakta-integritas`) | **Simpan & Download Pakta Integritas (PDF)**, **Buka Arsip Pakta Integritas** | Membuat PDF A4 dengan kop surat & TTD digital, upload PDF ke Drive, simpan link di DB, & popup arsip publik | Sheet `PaktaIntegritas` & Google Drive |
| **Arsip Publik** (`?page=arsip`) | Filter & Pratinjau Sesi | Verifikasi kelengkapan Daftar Hadir & Berita Acara untuk pengawas | Sheet `Absensi` & `BeritaAcara` |
| **Dashboard** (`?page=dashboard`) | Statistik, Ringkasan Kelas, **Log Aktivitas**, **Bersihkan Log** | Ringkasan sistem 2 kolom sejajar, pintasan Google Sheets, & manajemen log aktivitas | Seluruh Sheet & `ActivityLogs` |
| **Master Kelas** (`?page=kelas`) | Tambah / Edit / Hapus Kelas | Mengelola daftar kelas, tingkat, dan program keahlian | Sheet `Kelas` |
| **Master Siswa** (`?page=siswa`) | Tambah / Edit / Hapus Siswa, **Hapus Kelas & Siswa**, Ekspor Excel | Mengelola data siswa & auto-register kelas baru | Sheet `Siswa` & `Kelas` |
| **Master Guru** (`?page=guru`) | Tambah / Edit / Hapus Guru, Ekspor/Impor | Mengelola data guru & pengawas ujian beserta NIP & jabatan | Sheet `Guru` |
| **Master Mapel** (`?page=mapel`) | Tambah / Edit / Hapus Mata Pelajaran | Mengelola kode, nama, dan kelompok mata pelajaran | Sheet `Mapel` |
| **Impor Excel** (`?page=import`) | Unggah `.xlsx` / `.xls` | Impor massal data siswa/kelas dari file Excel | Sheet `Siswa` & `Kelas` |
| **Rekap Kehadiran** (`?page=rekap-kehadiran`) | Matriks Kehadiran & Ekspor | Matriks status H/D/I/S/A per siswa per mata pelajaran | Sheet `Absensi` & `Siswa` |
| **Rekap Harian per Tingkat** (`?page=rekap-harian`) | **Tanggal Ujian Terdata**, Filter 5 Kolom, **Orientasi Portrait/Landscape**, **Cetak Dokumen (A4)**, **Ekspor Excel** | Pantau siswa tidak hadir (`S, I, D, A`) atau seluruh status lintas kelas dalam tingkat yang sama per hari & cetak A4 rapi | Sheet `Absensi`, `Kelas`, & `Mapel` |
| **Arsip Daftar Hadir & Berita Acara** (`?page=arsip-dhba`) | **Auto-Refresh 15d**, Filter Jenis Arsip (`Semua/DH/BA/Lengkap/Belum`), **Unduh Sekaligus File ZIP**, **Ekspor Excel**, **Reset Hapus Semua** | Gabungan Arsip DH, Arsip BA, & Audit Kelengkapan Sesi serta unduh PDF A4 massal dalam format `.zip` | Sheet `Absensi` & `BeritaAcara` |
| **Template Ujian & Redaksi BA** (`?page=template`) | Editor WYSIWYG Berita Acara | Mengubah redaksi Berita Acara & mengaktifkan template ujian (berada di grup *Rekap dan Laporan*) | Sheet `TemplateUjian` |
| **Arsip Pakta Admin** (`?page=arsip-pakta-integritas`) | **Auto-Refresh 15d**, **Ekspor Rekap Excel**, **Buka PDF Drive**, **Reset Hapus Semua Arsip** | Mengelola arsip pernyataan Pengawas & Panitia beserta file PDF Google Drive | Sheet `PaktaIntegritas` & Google Drive |
| **Template Pakta Integritas** (`?page=template-pakta-integritas`) | Editor WYSIWYG Pengawas & Panitia | Mengubah judul, subjudul, pembuka, poin ikrar, penutup, dan placeholder Pakta Integritas | Sheet `TemplatePaktaIntegritas` |
| **Pengaturan** (`?page=pengaturan`) | Kop Surat, Logo, Folder Drive, **Link Deploy `/exec` (`web_app_url`)**, **Ganti Database**, **Inisialisasi Ulang Database** | Konfigurasi sekolah, upload aset ke Drive, migrasi Spreadsheet target, dan seeding 12 sheet | Sheet `Pengaturan` & `ScriptProperties` |
| **User & Profil** (`?page=users`, `?page=profil`) | Kelola Akun & Ganti Profil/Password | Manajemen pengguna (`admin` & `operator`) serta informasi versi aplikasi | Sheet `Users` |

---

## 🚀 3. Panduan Menerapkan Web ke Database & Apps Script Baru

Proyek ini terdiri dari **29 berkas Apps Script** (`Code.gs`, `appsscript.json`, dan **27 berkas `.html`** — daftar lengkapnya diatur otomatis oleh `.claspignore`).

### Langkah 1: Siapkan Google Spreadsheet Database Baru

1. Buka [Google Sheets](https://sheets.new) menggunakan akun Google tujuan untuk membuat file Spreadsheet kosong baru.
2. Beri nama file, misalnya: `DB_ADMINISTRASI_UJIAN_SAS`.
3. Salin **Spreadsheet ID** dari address bar browser:
   ```text
   https://docs.google.com/spreadsheets/d/[SALIN_SPREADSHEET_ID_DISINI]/edit
   ```
4. *(Pilih salah satu cara koneksi)*:
   - **Cara 1 (Langsung di kode)**: Buka file `Code.gs` baris 9, lalu ganti nilai `TARGET_SPREADSHEET_ID`:
     ```javascript
     var TARGET_SPREADSHEET_ID = 'TEMPELKAN_ID_SPREADSHEET_BARU_DISINI';
     ```
     *(Atau kosongkan `''` jika project Apps Script dibuat langsung lewat menu **Ekstensi > Apps Script** dari dalam Spreadsheet tersebut).*
   - **Cara 2 (Tanpa edit kode)**: Biarkan `Code.gs` apa adanya, deploy dulu web app, lalu ganti target Spreadsheet kapan saja lewat menu **Pengaturan > Bagian 5 (Ganti Target Database Google Spreadsheet)**.

### Langkah 2: Siapkan Folder Google Drive & Akses API

1. **(Opsional) Folder Arsip Drive**: Buat folder di Google Drive untuk menyimpan file upload Logo, Kop Surat, dan PDF Pakta Integritas, lalu salin ID/URL foldernya (dapat diisi nanti di menu **Pengaturan**).
2. **Aktifkan Google Apps Script API** (wajib jika menggunakan `Push to Apps Script.cmd` atau `clasp`):
   - Buka [https://script.google.com/home/usersettings](https://script.google.com/home/usersettings) dengan akun Google pemilik project Apps Script baru.
   - Ubah sakelar **Google Apps Script API** menjadi **Aktif (ON)**.
3. **Buat Project Apps Script Baru**:
   - Buka [https://script.google.com/home](https://script.google.com/home) -> klik **Proyek baru** (atau melalui menu **Ekstensi > Apps Script** di Spreadsheet baru).
   - Salin **URL editor Apps Script** di address bar browser (contoh: `https://script.google.com/home/projects/1AbCdEfG.../edit`) atau **Script ID** dari **Setelan Proyek**.

### Langkah 3: Masukkan Seluruh 29 Berkas Kode ke Apps Script Baru

Pilih salah satu dari 3 metode berikut:

#### ⚡ Opsi A (Paling Mudah & Otomatis — Rekomendasi): Menggunakan `Push to Apps Script.cmd`
1. Pastikan **Node.js (LTS)** sudah terpasang di komputer Windows ([https://nodejs.org](https://nodejs.org)).
2. Klik dua kali file **[`Push to Apps Script.cmd`](Push%20to%20Apps%20Script.cmd)** di folder utama proyek ini (skrip otomatis meminta izin **Administrator** dan membuka PowerShell di folder proyek).
3. Ketika diminta **"Tempel (Paste) Link URL Apps Script atau Script ID"**:
   - Tempelkan link URL project Apps Script baru Anda (misal `https://script.google.com/home/projects/1AbCd.../edit`), **bukan** link `/macros/s/.../exec`.
4. Jika belum login atau ingin pindah ke akun Google pemilik project baru, ketik `Y` saat ditanya login akun Google Clasp, lalu selesaikan otorisasi di browser.
5. Skrip akan memperbarui `.clasp.json` dan menjalankan `npx @google/clasp push --force` untuk mengirim serta menggantikan seluruh **29 berkas** ke project Apps Script baru secara otomatis.

#### 🛠️ Opsi B (Manual via Terminal PowerShell / CMD)
1. Buka file `.clasp.json` di folder proyek dan ganti `"scriptId"` dengan Script ID project Apps Script baru Anda.
2. Buka PowerShell di folder proyek, lalu jalankan:
   ```powershell
   npx @google/clasp login
   npx @google/clasp push --force
   ```

#### 🌐 Opsi C (Ekstensi Browser / Salin Manual)
- **Ekstensi Chrome**: Gunakan *Google Apps Script GitHub Assistant*, hubungkan repositori `01dell18-gif/Web-SAS-DHnBA-Apps-Script` branch `main`, lalu klik **Pull**.
- **Salin Manual**: Aktifkan manifes `appsscript.json` di Setelan Proyek, salin isi `appsscript.json` dan `Code.gs`, lalu buat seluruh 27 file HTML satu per satu tanpa ekstensi `.html` (misal `Index`, `DHBA`, `AdminArsipDHBA`, `AdminRekapHarianTingkat`, `PaktaIntegritas`, `StyleCSS`, `PreviewA4CSS`, `AppJS`, dst.).

### Langkah 4: Inisialisasi Database (Seeder 12 Sheet)

1. Buka editor Apps Script baru di browser lalu refresh halaman (pastikan 29 berkas sudah muncul di panel kiri).
2. Di bilah fungsi bagian atas `Code.gs`, pilih **`setupSpreadsheetDatabase`**, lalu klik **Jalankan (Run)**.
3. Saat diminta otorisasi Google: klik **Review Permissions** -> pilih akun Google Anda -> **Advanced** -> **Go to ... (unsafe)** -> **Allow**.
4. Sistem otomatis membuat dan mengisi seluruh **12 sheet** di Spreadsheet (`Pengaturan`, `Kelas`, `Siswa`, `Guru`, `Mapel`, `TemplateUjian`, `Absensi`, `BeritaAcara`, `Users`, `ActivityLogs`, `PaktaIntegritas`, `TemplatePaktaIntegritas`).

### Langkah 5: Deploy sebagai Web App (`/exec`) & Simpan Link Deploy

1. Di pojok kanan atas editor Apps Script, klik **Terapkan (Deploy)** > **Penerapan baru (New deployment)**.
2. Klik ikon roda gigi di samping *Pilih jenis* > pilih **Aplikasi Web (Web App)**.
3. Atur konfigurasi wajib berikut:
   - **Deskripsi**: misal `Produksi v2.0.2`
   - **Jalankan sebagai (*Execute as*)**: **Saya (*Me*)** *(wajib agar seluruh pengawas/siswa publik dapat membaca & menyimpan dokumen lewat izin pemilik)*
   - **Yang memiliki akses (*Who has access*)**: **Siapa saja (*Anyone*)**
4. Klik **Terapkan (Deploy)**, lalu salin **URL Aplikasi Web** yang berakhiran **`/exec`**:
   ```text
   https://script.google.com/macros/s/AKfycb.../exec
   ```
5. **Wajib Simpan URL `/exec` ke Pengaturan Web**:
   - Buka URL `/exec` tersebut di browser.
   - Klik **Admin** -> login memakai akun bawaan -> buka menu **Pengaturan** -> gulir ke **Bagian 5 (Database Relasional & Link Deploy)**.
   - Tempelkan URL **`.../exec`** yang baru disalin ke kolom **Link Deploy Web App (`web_app_url`)**, pastikan **tidak** berakhiran `/dev`.
   - Klik **Perbarui Seluruh Pengaturan Sistem**.

> [!IMPORTANT]
> **Kenapa `web_app_url` harus diisi link `/exec`?**
> Pada Apps Script, pemanggilan `ScriptApp.getService().getUrl()` sering mengembalikan URL `@HEAD` yang berakhiran `/dev` (hanya dapat dibuka oleh pemilik script). Dengan menyimpan link resmi **`.../exec`** di `web_app_url`, seluruh navigasi lintas halaman (Beranda, Daftar Hadir, Login, hingga Dashboard Admin) selalu berjalan di `/exec` sehingga bisa diakses oleh akun Google lain maupun perangkat pengawas tanpa error izin akses.

---

### 💡 Tips Pembaruan Kode di Masa Depan

Jika melakukan pembaruan kode ke deployment yang sudah berjalan:
- Jangan membuat *New Deployment* baru jika ingin mempertahankan URL lama.
- Di Apps Script, klik **Terapkan > Kelola penerapan > ikon Pensil (Edit) > pilih Versi baru > Terapkan** (atau gunakan skrip Clasp deploy ke deployment ID aktif).

---

## 🔑 4. Akun & Kredensial Bawaan (`Users`)

Setelah menjalankan `setupSpreadsheetDatabase()`, tersedia 2 akun bawaan pada sheet `Users` (disarankan langsung mengganti password melalui menu **Manajemen User** atau **Profil**):

- **Super Admin**: Username `admin` / Password `admin123` (role: `admin`)
- **Operator**: Username `operator` / Password `operator123` (role: `operator`)

---

## 🖼️ 5. Aset & Target Default Bawaan (`Code.gs`)

- **Logo Sekolah Default**: `https://drive.google.com/thumbnail?id=1GUfUommgYjV-cnhU0tTB8kRJy8iXagkI&sz=w1600`
- **Kop Surat Banner Default**: `https://drive.google.com/thumbnail?id=1QXtnYwIrCc-pihDUoidjkRW5UVWykOn-&sz=w1600`
- **Folder Google Drive Default**: `https://drive.google.com/drive/folders/19fGt2rXhNLL_N-vCLUXC_CmSiwi7UzGR`
