# Telkom Schools E-Dispen Mobile (Laravel 13 + PostgreSQL)

Aplikasi sistem dispensasi sekolah mobile-first berbasis **Laravel 13** dan **PostgreSQL** yang menghubungkan seluruh peran (**Siswa**, **Guru Piket**, **Guru Mapel**, dan **Wali Kelas**) secara real-time dalam satu database relasional.

## Alur Sistem Terhubung

1. **Siswa**: Mengajukan dispensasi (kategori, tanggal, jam, alasan, serta lampiran PDF/JPG/PNG), memantau status berjalan, membatalkan pengajuan yang masih `Menunggu`, melihat **QR Code Aktif**, serta mengunduh bukti izin (`.txt`).
2. **Guru Piket (Pemutus Utama & Penerbit QR)**: Memeriksa seluruh pengajuan masuk, melihat lampiran, lalu memutuskan **Setujui** (otomatis menerbitkan kode QR unik `DSP-YYYY-XXXX`) atau **Tolak** (dengan alasan penolakan), serta memantau daftar QR aktif/terpakai.
3. **Guru Mapel (Pemindai & Validator QR)**: Melihat daftar siswa ACC Guru Piket, memvalidasi kode QR siswa di kelas (via kamera / input kode token / tombol cepat), dan mencatat verifikasi kehadiran ke riwayat kelas.
4. **Wali Kelas (Pemantau Kelas & Laporan)**: Memantau daftar siswa binaan, status & riwayat pengajuan kelas secara read-only (termasuk status scan Guru Mapel), serta mengunduh rekap laporan kelas dalam format **CSV (Excel)** maupun **TXT**.

## Konfigurasi & Menjalankan dengan PostgreSQL

Cara tercepat di Windows (otomatis menyalakan PostgreSQL lokal, migrasi, seed jika kosong, dan membuka browser):
- Klik dua kali [start-edispen.bat](start-edispen.bat), lalu buka `http://127.0.0.1:8000`.

Atau jalankan secara manual:

1. Pastikan server **PostgreSQL** sudah aktif (misalnya melalui PostgreSQL Windows, pgAdmin, atau Laragon) dan buat database bernama `edispen`:
   ```sql
   CREATE DATABASE edispen;
   ```
2. Sesuaikan kredensial database pada file `.env` (default sudah disiapkan untuk `pgsql`):
   ```env
   DB_CONNECTION=pgsql
   DB_HOST=127.0.0.1
   DB_PORT=5432
   DB_DATABASE=edispen
   DB_USERNAME=postgres
   DB_PASSWORD=password_anda
   ```
3. Pastikan PHP memiliki ekstensi `pdo_pgsql` dan `pgsql` aktif (`php -m`), lalu jalankan migrasi, seeder akun demo, dan storage link:
   ```powershell
   php artisan migrate --seed
   php artisan storage:link
   ```
4. Jalankan server Laravel:
   ```powershell
   php artisan serve --host=127.0.0.1 --port=8000
   ```
5. Buka `http://127.0.0.1:8000` di browser (aktifkan mode perangkat mobile di DevTools `Ctrl+Shift+M` untuk simulasi ponsel).

## Akun Demo (Hasil Seeder)

Seluruh akun demo menggunakan kata sandi **`password123`**:

| Role | Email | Keterangan |
| :--- | :--- | :--- |
| **Siswa** | `541251004` s/d `541251302` (atau `siswa@sekolah.sch.id`) | Seluruh 29 siswa resmi `XI PPLG 4` (mis. `541251004` ACHMAD FANANI) |
| **Guru Piket** | `piket@sekolah.sch.id` | Ibu Sari Wijaya, S.Pd. (Pemutus & Penerbit QR) |
| **Guru Mapel** | `guru@sekolah.sch.id` | Budi Santoso, S.Pd. (Scan & Validasi QR) |
| **Wali Kelas** | `walikelas@sekolah.sch.id` | FIRDA AYU NIRMALA, S.Kom (Pemantau `XI PPLG 4` — 29 Siswa & Laporan) |

## Menjalankan Pengujian Otomatis

```powershell
php artisan test
```
