@echo off
setlocal
set "SCRIPT_SELF=%~f0"
set "PROJECT_DIR=%~dp0"
if "%PROJECT_DIR:~-1%"=="\" set "PROJECT_DIR=%PROJECT_DIR:~0,-1%"
cd /d "%PROJECT_DIR%"

net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Meminta izin Administrator...
    powershell -NoProfile -Command "Start-Process -FilePath $env:SCRIPT_SELF -Verb RunAs"
    exit /b
)

powershell -NoProfile -ExecutionPolicy Bypass -Command "$lines = [System.IO.File]::ReadAllLines($env:SCRIPT_SELF, [System.Text.Encoding]::UTF8); $idx = [Array]::IndexOf($lines, '#__POWERSHELL__'); $tmp = [System.IO.Path]::Combine([System.IO.Path]::GetTempPath(), ('sas_push_' + [System.Guid]::NewGuid().ToString('N') + '.ps1')); try { [System.IO.File]::WriteAllLines($tmp, $lines[($idx + 1)..($lines.Length - 1)], (New-Object System.Text.UTF8Encoding($false))); & $tmp; exit $LASTEXITCODE } finally { if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue } }"
exit /b %errorlevel%

#__POWERSHELL__
$ErrorActionPreference = 'Continue'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$projectDir = $env:PROJECT_DIR
if (-not $projectDir) {
    $projectDir = Split-Path -Parent $env:SCRIPT_SELF
}
Set-Location -LiteralPath $projectDir

$Host.UI.RawUI.WindowTitle = "Push to Apps Script (Administrator)"

Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "   PUSH PROYEK SAS KE GOOGLE APPS SCRIPT (CLASP AUTO PUSH)" -ForegroundColor Cyan
Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "Folder Proyek : $projectDir" -ForegroundColor Gray

# Pastikan berjalan sebagai Administrator
$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "[ERROR] Skrip harus dijalankan sebagai Administrator." -ForegroundColor Red
    Read-Host "Tekan ENTER untuk keluar"
    exit 1
}
Write-Host "Status Hak    : Administrator (OK)" -ForegroundColor Green

# 1. Cek Node.js & npx
if (-not (Get-Command node -ErrorAction SilentlyContinue) -or -not (Get-Command npx -ErrorAction SilentlyContinue)) {
    Write-Host ""
    Write-Host "[ERROR] Node.js / npx tidak ditemukan di komputer ini." -ForegroundColor Red
    Write-Host "Silakan install Node.js LTS terlebih dahulu dari: https://nodejs.org" -ForegroundColor Yellow
    Read-Host "Tekan ENTER untuk keluar"
    exit 1
}

# 2. Pastikan .claspignore tersedia agar hanya file Apps Script yang di-push
$claspIgnorePath = Join-Path $projectDir ".claspignore"
if (-not (Test-Path -LiteralPath $claspIgnorePath)) {
    $defaultIgnore = "**/**`n!Code.gs`n!appsscript.json`n!*.html`n"
    [System.IO.File]::WriteAllText($claspIgnorePath, $defaultIgnore, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "Info          : File .claspignore dibuat otomatis." -ForegroundColor Yellow
}

# Hitung file yang akan dikirim & verifikasi manifes akses anonim
$htmlCount = @(Get-ChildItem -LiteralPath $projectDir -Filter "*.html" -File).Count
$hasCode = Test-Path -LiteralPath (Join-Path $projectDir "Code.gs")
$manifestPath = Join-Path $projectDir "appsscript.json"
$hasManifest = Test-Path -LiteralPath $manifestPath
$totalFiles = $htmlCount + $(if ($hasCode) { 1 } else { 0 }) + $(if ($hasManifest) { 1 } else { 0 })
Write-Host "Berkas Target : $totalFiles file (Code.gs, appsscript.json, $htmlCount file HTML)" -ForegroundColor Gray

if ($hasManifest) {
    try {
        $manifestRaw = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8
        if ($manifestRaw -match '"access"\s*:\s*"ANYONE_ANONYMOUS"') {
            Write-Host "Akses Web App : ANYONE_ANONYMOUS (OK - Bebas akses lintas akun/perangkat)" -ForegroundColor Green
        } else {
            Write-Host "[PERINGATAN] appsscript.json tidak diset ke ANYONE_ANONYMOUS!" -ForegroundColor Red
        }
    } catch {}
}

# 3. Baca Script ID saat ini dari .clasp.json
$claspJsonPath = Join-Path $projectDir ".clasp.json"
$currentScriptId = ""
if (Test-Path -LiteralPath $claspJsonPath) {
    try {
        $claspObj = Get-Content -LiteralPath $claspJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($claspObj.scriptId) {
            $currentScriptId = [string]$claspObj.scriptId
        }
    } catch {}
}
if ($currentScriptId) {
    Write-Host "Script ID Aktif: $currentScriptId" -ForegroundColor Gray
}

Write-Host ""
Write-Host "-----------------------------------------------------------------" -ForegroundColor DarkGray
Write-Host "LANGKAH 1: MASUKKAN LINK / URL ATAU SCRIPT ID APPS SCRIPT TUJUAN" -ForegroundColor Yellow
Write-Host "Contoh format yang diterima:" -ForegroundColor Gray
Write-Host "  - https://script.google.com/home/projects/1abc.../edit" -ForegroundColor DarkGray
Write-Host "  - https://script.google.com/d/1abc.../edit" -ForegroundColor DarkGray
Write-Host "  - Atau langsung Script ID (misal: 10Slz1gd66fK...)" -ForegroundColor DarkGray
if ($currentScriptId) {
    Write-Host "  - Tekan ENTER kosong untuk memakai Script ID aktif di atas" -ForegroundColor DarkGray
}
Write-Host ""

$targetScriptId = ""
while (-not $targetScriptId) {
    $rawInput = Read-Host "Tempel (Paste) Link URL Apps Script atau Script ID"
    $rawInput = $rawInput.Trim()

    if ([string]::IsNullOrWhiteSpace($rawInput)) {
        if ($currentScriptId) {
            $targetScriptId = $currentScriptId
            break
        } else {
            Write-Host "[!] Input tidak boleh kosong karena .clasp.json belum memiliki Script ID." -ForegroundColor Red
            continue
        }
    }

    if ($rawInput -match "/macros/s/") {
        Write-Host "[!] Link tersebut adalah URL Web App (/macros/s/.../exec), bukan URL Project Apps Script." -ForegroundColor Red
        Write-Host "    Buka editor Apps Script lalu salin URL dari address bar (.../home/projects/<ID>/edit) atau Salin Script ID di Setelan Proyek." -ForegroundColor Yellow
        continue
    }

    if ($rawInput -match "/projects/([A-Za-z0-9_-]{15,})") {
        $targetScriptId = $Matches[1]
    } elseif ($rawInput -match "/d/([A-Za-z0-9_-]{15,})") {
        $targetScriptId = $Matches[1]
    } elseif ($rawInput -match "^[A-Za-z0-9_-]{20,}$") {
        $targetScriptId = $rawInput
    } else {
        Write-Host "[!] Format Link URL / Script ID tidak dikenali. Silakan periksa dan tempel ulang." -ForegroundColor Red
    }
}

# Simpan .clasp.json (UTF-8 tanpa BOM)
$claspJsonContent = @"
{
  "scriptId": "$targetScriptId",
  "rootDir": "."
}
"@ + "`n"
[System.IO.File]::WriteAllText($claspJsonPath, $claspJsonContent, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "[OK] .clasp.json diperbarui -> Script ID: $targetScriptId" -ForegroundColor Green

# 4. Cek Login Clasp
Write-Host ""
Write-Host "-----------------------------------------------------------------" -ForegroundColor DarkGray
Write-Host "LANGKAH 2: VERIFIKASI AKUN GOOGLE CLASP" -ForegroundColor Yellow
$claspRcPath = Join-Path $env:USERPROFILE ".clasprc.json"
$needLogin = -not (Test-Path -LiteralPath $claspRcPath)

if (-not $needLogin) {
    $switchAcc = Read-Host "Akun Clasp sudah tersimpan. Login ulang / ganti akun Google? (Y = Ya, ENTER = Lanjut)"
    if ($switchAcc.Trim().ToUpper() -eq "Y") {
        $needLogin = $true
    }
} else {
    Write-Host "Belum ada sesi login Clasp. Browser akan dibuka untuk login Google..." -ForegroundColor Yellow
}

if ($needLogin) {
    Write-Host "Menjalankan: npx @google/clasp login ..." -ForegroundColor Cyan
    & npx --yes @google/clasp login
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[ERROR] Proses login Clasp gagal atau dibatalkan." -ForegroundColor Red
        Read-Host "Tekan ENTER untuk keluar"
        exit 1
    }
}

# 5. Push paksa seluruh file ke Apps Script
Write-Host ""
Write-Host "-----------------------------------------------------------------" -ForegroundColor DarkGray
Write-Host "LANGKAH 3: MENGIRIM & MENGGANTIKAN SELURUH KODE KE APPS SCRIPT..." -ForegroundColor Yellow
Write-Host "Menjalankan: npx @google/clasp push --force" -ForegroundColor Cyan
Write-Host ""

$pushExit = 1
try {
    & npx --yes @google/clasp push --force
    $pushExit = $LASTEXITCODE
} catch {
    Write-Host "[ERROR] Terjadi kendala saat menjalankan Clasp: $($_.Exception.Message)" -ForegroundColor Red
    $pushExit = 1
}

Write-Host ""
if ($pushExit -eq 0) {
    Write-Host "=================================================================" -ForegroundColor Green
    Write-Host "   BERHASIL! SELURUH KODE SUDAH DI-PUSH KE GOOGLE APPS SCRIPT!" -ForegroundColor Green
    Write-Host "=================================================================" -ForegroundColor Green
    Write-Host "URL Editor Apps Script:" -ForegroundColor Gray
    Write-Host "https://script.google.com/home/projects/$targetScriptId/edit" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Langkah berikutnya di browser Apps Script:" -ForegroundColor Yellow
    Write-Host "1. Refresh halaman editor Apps Script untuk melihat seluruh $totalFiles berkas." -ForegroundColor White
    Write-Host "2. Jika proyek/database baru, jalankan fungsi 'setupSpreadsheetDatabase' sekali." -ForegroundColor White
    Write-Host "3. Deploy Aplikasi Web: 'Terapkan' -> 'Penerapan baru' (atau 'Kelola penerapan' -> Versi baru), Execute as: Me, Who has access: Anyone." -ForegroundColor White
    Write-Host "4. Salin URL .../exec dan simpan di menu Admin -> Pengaturan -> web_app_url." -ForegroundColor White
} else {
    Write-Host "=================================================================" -ForegroundColor Red
    Write-Host "   GAGAL PUSH KE APPS SCRIPT (Exit Code: $pushExit)" -ForegroundColor Red
    Write-Host "=================================================================" -ForegroundColor Red
    Write-Host "Periksa hal berikut jika gagal:" -ForegroundColor Yellow
    Write-Host "1. Aktifkan Google Apps Script API di: https://script.google.com/home/usersettings" -ForegroundColor White
    Write-Host "2. Pastikan akun Google yang login Clasp memiliki akses Editor ke Script ID:" -ForegroundColor White
    Write-Host "   $targetScriptId" -ForegroundColor Gray
    Write-Host "3. Pastikan koneksi internet aktif." -ForegroundColor White
}

Write-Host ""
Read-Host "Tekan ENTER untuk menutup jendela ini"
exit $pushExit
