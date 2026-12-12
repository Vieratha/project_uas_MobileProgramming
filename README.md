# Libra Mobile

Proyek UAS mata kuliah Mobile Programming, Program Studi Sistem Informasi, Universitas Tarumanagara. Dikembangkan oleh Indra Kurniawan (@Vieratha).

Libra Mobile adalah aplikasi pustaka digital berbasis Flutter yang dibuat untuk Project UAS Mobile Programming, sebagai pengembangan dari project UTS. Pengguna dapat mencari buku, melihat detail, membeli (E-Book atau buku fisik), merental buku, dan mengelola koleksinya.

## Fitur

- **Akun**: Sign Up, Login, dan Logout. Data akun disimpan di perangkat.
- **Profil**: ubah informasi akun, ganti password, ganti foto profil (galeri), dan Pusat Bantuan.
- **Home**: buku populer, rekomendasi, kategori (Fiksi, Non-Fiksi, Bisnis, Teknologi, Pendidikan), dan ringkasan rental aktif.
- **Eksplorasi**: pencarian buku berdasarkan judul, penulis, atau topik, serta filter kategori.
- **Detail Buku**: informasi buku (tahun terbit, jumlah halaman, genre, deskripsi) dari Open Library.
- **Pembelian**: pilihan E-Book atau Buku Fisik, data pembeli, metode pembayaran, konfirmasi, dan invoice.
- **Rental**: durasi 7, 14, atau 30 hari, tanggal mulai, metode pembayaran, konfirmasi, dan invoice.
- **Koleksi**: Buku Dimiliki, Rental Aktif, dan rental yang akan dimulai.
- **Riwayat Transaksi**: riwayat pembelian dan rental beserta invoice masing-masing.

## Penyimpanan Data dan API

- **SharedPreferences** (`shared_preferences`): data akun, foto profil, dan seluruh transaksi (key `riwayat_transaksi`).
- **Open Library API** (`http`): pencarian buku, data detail, dan deskripsi buku. Jika koneksi gagal, aplikasi menampilkan koleksi bawaan Libra.
- **SQLite** (`sqflite`): penyimpanan koleksi buku untuk Android (fitur ini tidak didukung di web).

## Teknologi

- Flutter dan Dart
- shared_preferences
- http
- sqflite dan path
- image_picker

## Menjalankan Aplikasi

```bash
flutter pub get
flutter run
```

Untuk menjalankan melalui Chrome:

```bash
flutter run -d chrome --web-port=5000
```

## Pengujian

```bash
flutter analyze
flutter test
```

## Repository

https://github.com/Vieratha/project_uas_MobileProgramming
