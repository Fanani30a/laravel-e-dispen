@echo off
setlocal
cd /d "%~dp0"

set "PHP_BIN=D:\Laragon\laragon\bin\php\php-8.3.30-Win32-vs16-x64\php.exe"
if not exist "%PHP_BIN%" set "PHP_BIN=php"

set "PG_BIN=D:\AuraDose1\pgsql\bin"
set "PG_DATA=D:\AuraDose1\pgsql\data"
set "PG_LOG=D:\AuraDose1\pgsql\logfile.log"

echo ====================================================
echo   Menjalankan E-DISPEN Mobile (Laravel + PostgreSQL)
echo ====================================================
echo.

if exist "%PG_BIN%\pg_isready.exe" (
    "%PG_BIN%\pg_isready.exe" -h 127.0.0.1 -p 5432 >nul 2>&1
    if errorlevel 1 (
        echo [1/4] Menyalakan server PostgreSQL 16...
        "%PG_BIN%\pg_ctl.exe" -D "%PG_DATA%" -l "%PG_LOG%" start
        timeout /t 2 /nobreak >nul
    ) else (
        echo [1/4] PostgreSQL 16 sudah aktif di port 5432.
    )

    for /f %%i in ('"%PG_BIN%\psql.exe" -h 127.0.0.1 -p 5432 -U postgres -tAc "SELECT 1 FROM pg_database WHERE datname = 'edispen'" 2^>nul') do set "DB_EXISTS=%%i"
    if not defined DB_EXISTS (
        echo [2/4] Membuat database edispen...
        "%PG_BIN%\psql.exe" -h 127.0.0.1 -p 5432 -U postgres -c "CREATE DATABASE edispen;"
    ) else (
        echo [2/4] Database edispen siap digunakan.
    )
) else (
    echo [1/4] Melewati cek PostgreSQL portabel ^(pastikan PostgreSQL aktif di port 5432^).
)

echo [3/4] Memastikan migrasi dan seeder akun demo...
"%PHP_BIN%" artisan migrate --force
"%PHP_BIN%" -r "require 'vendor/autoload.php'; $app = require 'bootstrap/app.php'; $app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap(); if (\App\Models\User::count() === 0) { \Illuminate\Support\Facades\Artisan::call('db:seed', ['--force' => true]); echo 'Seeder demo selesai.' . PHP_EOL; }"

echo [4/4] Menjalankan server Laravel di http://127.0.0.1:8000 ...
echo       Tekan Ctrl+C di jendela ini untuk menghentikan server.
echo.
start "" "http://127.0.0.1:8000"
"%PHP_BIN%" artisan serve --host=127.0.0.1 --port=8000

endlocal
