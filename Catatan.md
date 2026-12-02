# CATATAN PENTING ARSITEKTUR & KONFIGURASI SISTEM (WAJIB BACA)

> [!CAUTION]
> **WAJIB DIBACA TERLEBIH DAHULU** sebelum melakukan pembaruan, penambahan fitur, atau deploy ulang aplikasi Web SAS SMK NEGERI FYJ CHANNEL.
> Semua pengaturan di bawah ini adalah penentu konektivitas lintas perangkat, akses publik tanpa login Google, ekspor PDF/ZIP, dan stabilitas database.

---

## 1. Aturan Wajib yang TIDAK BOLEH DIUBAH (Critical Non-Negotiables)

1. **Akses Publik Anonim di [`appsscript.json`](appsscript.json)**
   - Pastikan selalu:
     ```json
     "webapp": {
       "executeAs": "USER_DEPLOYING",
       "access": "ANYONE_ANONYMOUS"
     }
     ```
   - **Dilarang keras** mengubah ke `ANYONE` atau `DOMAIN`, karena akan memaksa perangkat lain login Google atau menampilkan halaman *"Anda perlu akses"*.
   - **URL Deploy Resmi (`/exec`)**:
     `https://script.google.com/macros/s/AKfycbw7URzke66K83oF5aqxu0qsj5Vb8V4wt_eWe7Knw54zs-jV4hkzsrvKi3WO-3-9_S5SnQ/exec`

2. **Resolusi URL `/exec` & Anti-Redirect ke `/dev`**
   - `getAppUrl()` di [`Code.gs`](Code.gs) dan [`AppJS.html`](AppJS.html) / [`StyleCSS.html`](StyleCSS.html) memprioritaskan `settings.web_app_url` -> `DEFAULT_WEB_APP_URL` -> menolak URL berakhiran `/dev`.
   - **Jangan** memanggil `ScriptApp.getService().getUrl()` langsung untuk navigasi klien tanpa melewati guard anti-`/dev`, karena pada container editor Apps Script URL `@HEAD` akan mengarah ke `/dev` yang tidak bisa diakses pengguna lain.

3. **Spreadsheet Database Relasional (`TARGET_SPREADSHEET_ID`)**
   - ID Spreadsheet Default di [`Code.gs`](Code.gs): `1IA6B5Mgt6kIYeV9c8ZdR9RliccV0U2OTlGJhsD30c2Y` (atau override dinamis via `CUSTOM_SPREADSHEET_ID` di `PropertiesService`).
   - Tetap mempertahankan **12 Sheet**: `Pengaturan`, `Kelas`, `Siswa`, `Guru`, `Mapel`, `TemplateUjian`, `Absensi`, `BeritaAcara`, `Users`, `ActivityLogs`, `PaktaIntegritas`, `TemplatePaktaIntegritas`.
   - Data terpadu **DHBA** (`apiSaveDHBA`) tetap menulis secara atomik ke `Absensi` dan `BeritaAcara` agar seluruh arsip lama, `RekapKehadiran`, `AdminRekapHarianTingkat`, dan `Preview` tetap kompatibel 100%.

4. **Rendering PDF A4, Kop Surat, & Unduh Massal ZIP**
   - Gambar Kop Surat dari Google Drive tidak boleh dirender mentah lewat URL eksternal ke `html2canvas` tanpa resolusi Base64 (`apiGetKopBase64`) + konversi ke `<canvas>` 2x, karena akan terkena *CORS tainting* (kop hilang di PDF).
   - Pada `html2pdf()`, container clone wajib diposisikan `(top: 0, left: 0)` saat `.toContainer()` agar PDF tidak kosong/terpotong.
   - Halaman [`AdminArsipDHBA.html`](AdminArsipDHBA.html) bergantung pada `jszip.min.js` + `html2pdf.bundle.min.js` + endpoint `apiGetBulkDocumentsForZip(items)`.

5. **Guard Autentikasi Halaman Admin (`StyleCSS.html` & `Sidebar.html`)**
   - Setiap rute halaman admin baru **WAJIB** didaftarkan di `authPages` pada [`StyleCSS.html`](StyleCSS.html), `routeMap` di [`Code.gs`](Code.gs), dan grup menu [`Sidebar.html`](Sidebar.html).

6. **Caching Server & Auto-Invalidasi (`CacheService`)**
   - Setiap fungsi mutasi di `Code.gs` (`save`, `delete`, `reset`, `update`) wajib memanggil `invalidateCaches()` atau `invalidateLogsCache()` agar **Auto-Refresh 15d** di [`AdminArsipDHBA.html`](AdminArsipDHBA.html) dan [`AdminArsipPaktaIntegritas.html`](AdminArsipPaktaIntegritas.html) selalu menarik data terbaru.

7. **Pengaturan Push `.claspignore` & Multi-Deployment (`scratch/redeploy_all.js`)**
   - File `.claspignore` memastikan hanya `Code.gs`, `appsscript.json`, dan seluruh berkas `.html` (saat ini **29 berkas Apps Script**: `Code.gs`, `appsscript.json`, dan `27` file `.html`) yang ter-push. Skrip utilitas lokal berada di `scratch/` dan dokumentasi di `.md`.
   - Setelah `npx @google/clasp push --force` dan `npx @google/clasp version <desc>`, selalu perbarui deployment aktif menggunakan [`scratch/redeploy_all.js`](scratch/redeploy_all.js) ke nomor versi terbaru.

---

## 2. Riwayat & Ringkasan Update Terakhir (`v2.0.0 / Build 74` — 2 Desember 2026)

- **Penggabungan Form DHBA ([`DHBA.html`](DHBA.html), `?page=dhba`)**:
  - Menggabungkan menu *Daftar Hadir* dan *Berita Acara* menjadi 1 menu **Daftar Hadir & Berita Acara (DHBA)** dengan input satu kali via `apiSaveDHBA(payload)`.
  - Menambahkan tombol switcher pratinjau A4 (**Daftar Hadir** 1 halaman & **Berita Acara** 2 halaman) dan dukungan cetak langsung sesuai tab pratinjau aktif.
  - Kolom **Waktu Mulai - Selesai** mendukung ketik manual **sekaligus dropdown daftar waktu format 24 jam (`06:30`–`17:30`)**.
- **Penggabungan Arsip Admin ([`AdminArsipDHBA.html`](AdminArsipDHBA.html), `?page=arsip-dhba`)**:
  - Menggabungkan *Arsip Daftar Hadir*, *Arsip Berita Acara*, dan *Audit & Rekonsiliasi Dokumen* menjadi 1 menu **Arsip Daftar Hadir dan Berita Acara** pada grup *Rekap dan Laporan*.
  - Dilengkapi filter jenis arsip (`Semua Arsip`, `DH`, `BA`, `Lengkap`, `Belum Lengkap`), **Auto-Refresh 15d** (`apiGetDHBAData`), serta fitur **Unduh Sekaligus Berupa File ZIP** berisi PDF A4 lengkap dengan Kop Surat & tanda tangan digital.
- **Menu Baru ([`AdminRekapHarianTingkat.html`](AdminRekapHarianTingkat.html), `?page=rekap-harian`)**:
  - Ditambahkan pada grup *Rekap dan Laporan* dengan nama **Rekap Kehadiran Harian per Tingkat**.
  - Menampilkan pill *Tanggal Ujian Terdata*, filter 5 kolom (*Tanggal Ujian, Tingkat Kelas, Kelas, Status Tampil, Mata Pelajaran*), 7 kartu statistik, tabel terkelompok per tingkat & kelas, Cetak Dokumen A4, dan Ekspor Excel.
- **Pembersihan File Lama**:
  - Menghapus `Absensi.html`, `BeritaAcara.html`, `AdminArsipAbsensi.html`, `AdminArsipBeritaAcara.html`, dan `AdminRekonsiliasi.html`, serta memperbarui seluruh menu navigasi publik, mobile drawer, dan sidebar admin.
  - Route alias lama di `Code.gs` (`absensi`, `berita-acara`, `admin-absensi`, `admin-berita-acara`, `rekonsiliasi`) diarahkan otomatis ke `DHBA` / `AdminArsipDHBA`.

---

## 3. Ringkasan Perbaikan Terbaru (`v2.0.1 / Build 75` — 2 Desember 2026)

- **DHBA Dropdown Waktu, TTD Tanpa Underline, & Pagination Cetak A4 ([`DHBA.html`](DHBA.html), [`PreviewA4CSS.html`](PreviewA4CSS.html), [`Preview.html`](Preview.html))**:
  - `.card-identitas-dhba` diset `overflow: visible !important` dan dropdown waktu 24 jam menggunakan `position: fixed; z-index: 99999` berdasar `getBoundingClientRect()` (otomatis terbalik ke atas jika mepet bawah layar) agar tidak pernah terpotong oleh batas card.
  - Seluruh nama guru/pengawas/kepala sekolah pada blok TTD di semua dokumen (`DHBA.html`, `Preview.html`, `AdminArsipDHBA.html`, `PreviewA4CSS.html`, `PaktaIntegritas.html`, `AdminTemplatePakta.html`, `AdminRekapHarianTingkat.html`) tidak lagi memakai garis bawah (`text-decoration: underline`).
  - Daftar Hadir otomatis memakai kepadatan pintar (`.dh-fit-normal` <= 28 siswa, `.dh-fit-compact` 29–38 siswa agar muat 1 lembar A4 bersama rekap & TTD, `.dh-fit-multipage` > 38 siswa dengan header tabel berulang di halaman 2). Halaman 2 Berita Acara (`#printableA4AreaBA2`) dipastikan selalu mulai di halaman 2 (`a4-page-break-before`) dengan grid foto proporsional.
- **Rekap Kehadiran Harian per Tingkat & Normalisasi Status Database ([`AdminRekapHarianTingkat.html`](AdminRekapHarianTingkat.html), [`AdminArsipDHBA.html`](AdminArsipDHBA.html), [`Code.gs`](Code.gs))**:
  - Menambahkan `normalizeAttendanceStatusCode()` untuk membaca status `'Hadir'`, `'Sakit'`, `'Izin'`, `'Dispensasi'`, `'Tidak Hadir'`/`'Alpha'` secara akurat (sebelumnya `'Hadir'` terbaca sebagai `Alpha`), serta fallback ringkasan angka sesi jika `data_siswa` kosong.
  - Menambahkan pilihan orientasi cetak (`Pilih di Printer`, `A4 Portrait`, `A4 Landscape`) dan menghapus kunci `A4 portrait` bawaan agar dialog print browser dapat mencetak **Portrait maupun Landscape**, serta menyembunyikan `.admin-bottom-nav` saat mencetak.
  - `apiGetDHBAData()` kini membersihkan `ScriptCache` tabel `Absensi`, `BeritaAcara`, dan `Kelas` agar data yang tampil selalu sinkron dengan sheet Google Spreadsheet.
- **Struktur Menu Sidebar ([`Sidebar.html`](Sidebar.html))**:
  - Memindahkan menu **Template Ujian & Redaksi Berita Acara** (`?page=template`) ke grup **Rekap dan Laporan**.

---

## 4. Ringkasan Update (`v2.0.2 / Build 76` — 2 Desember 2026)

- **Cetak A4 & TTD Rekap Kehadiran Harian per Tingkat ([`AdminRekapHarianTingkat.html`](AdminRekapHarianTingkat.html))**:
  - Mereset `min-height: 0`, `overflow: visible`, dan menonaktifkan animasi transform saat `@media print` agar tinggi halaman fleksibel baik Portrait maupun Landscape.
  - Mengubah `.harian-print-footer` menjadi `display: block; text-align: right;` dengan `.harian-sign-box { display: inline-block; page-break-inside: avoid; }` agar TTD Kepala Sekolah tidak pernah terdorong ke halaman baru secara yatim maupun terpotong di batas halaman.
  - Menambahkan `<script type="text/template" id="serverDataPayload">` dan `apiGetDHBAData(true)` saat klik tombol Refresh manual.
- **Pengambilan Data Cepat & Fleksibel ([`Code.gs`](Code.gs), [`AppJS.html`](AppJS.html), [`AdminArsipDHBA.html`](AdminArsipDHBA.html))**:
  - `renderTemplate()` melewati `apiGetInitialData()` pada halaman ringan (`Index`, `Login`, `AdminImport`, `AdminProfil`, `Preview`, `AdminArsipPaktaIntegritas`).
  - `apiGetInitialData()` dan `apiGetDHBAData(forceFresh)` memakai helper `toLightAbsensiRecord()` & `toLightBeritaAcaraRecord()` untuk memangkas string Base64 TTD/foto pada payload ringkas sambil mempertahankan `photo_count` dan `has_ttd_1/2`.
  - Menambahkan `apiGetDataSlices(slices, forceFresh)` di `Code.gs` + `window.AppStore.fetchSlices()` / `subscribe()` + deduplikasi in-flight request di `AppJS.html`, serta menyinkronkan `<script id="serverDataPayload">` di `AdminArsipDHBA.html`.
- **Keselarasan Dokumentasi & Skrip ([`Push to Apps Script.cmd`](Push%20to%20Apps%20Script.cmd), [`README.md`](README.md), [`README_DEPLOY.md`](README_DEPLOY.md), [`SKEMA_DATABASE_SPREADSHEET.md`](SKEMA_DATABASE_SPREADSHEET.md))**:
  - Menambahkan pengecekan otomatis `ANYONE_ANONYMOUS` & instruksi deploy terbaru di `Push to Apps Script.cmd`, serta menyelaraskan seluruh file `.md` ke `v2.0.2 / Build 76`.
