
# Libra Mobile

Libra Mobile merupakan aplikasi perpustakaan digital berbasis Flutter yang dibuat untuk Project UAS Mobile Programming, sebagai pengembangan dari project UTS.

## Fitur
- Sign Up dan Login
- Home dan Exploration
- Pencarian buku lokal dan online menggunakan Open Library API
- Filter kategori buku
- Detail buku
- Koleksi buku
- Profil dan pengelolaan akun
- Active Rental

## Pengembangan UAS
- Penyimpanan akun menggunakan SharedPreferences.
- Integrasi Open Library API untuk pencarian buku online.
- Filter kategori pada halaman Exploration.
- Implementasi SQLite untuk penyimpanan koleksi buku.
- Perbaikan navigasi Active Rental.
- Penyempurnaan layout dan ukuran cover agar responsif.

## Teknologi
- Flutter
- Dart
- SharedPreferences
- HTTP
- SQLite (`sqflite`)
- Path

## Menjalankan Aplikasi

```bash
flutter pub get
flutter run
```

Untuk menjalankan melalui Chrome:

```bash
flutter run -d chrome --web-port=5000
```

## Repository

https://github.com/Vieratha/project_uas_MobileProgramming
