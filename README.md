# Libra Mobile

Aplikasi perpustakaan buku digital berbasis Flutter. Project UAS Mobile Programming,
lanjutan dari project UTS.

## Fitur

**Dari UTS (UI dan navigasi)**
- Welcome, Sign Up, dan Login
- Beranda, Eksplorasi (pencarian buku lokal), Koleksi, dan Profil dengan navigasi bawah
- Detail buku Rumah Lebah, pembayaran pembelian/rental, riwayat transaksi, dan invoice
  (data masih statis)
- Baca novel, Pusat Bantuan, Informasi Akun, dan Keamanan

**Tambahan UAS**
- **Akun tersimpan di perangkat (SharedPreferences)**: data signup disimpan, login memakai
  data tersebut, logout tidak menghapus akun, profil menampilkan dan menyimpan perubahan data,
  ubah password memeriksa password lama. Data tetap ada setelah aplikasi ditutup
  (sudah diuji di Chrome, belum diuji di Android).
- **Cari buku online (Open Library API)**: dari Eksplorasi, ketik kata kunci lalu pilih
  "Cari ... di Open Library". Menampilkan kondisi loading, error (dengan tombol Coba Lagi),
  data kosong, dan daftar hasil. Hasil bisa dibuka ke halaman detail buku
  (sudah diuji di Chrome, belum diuji di Android).

**Sedang dikerjakan**
- Koleksi buku dengan SQLite (simpan, lihat, hapus). Tombol "Simpan ke Koleksi" di detail
  buku belum menyimpan data.

## Dependency

| Package | Kegunaan |
|---|---|
| `shared_preferences` | Menyimpan data akun di perangkat (PPT Pertemuan 10) |
| `http` | Request ke Open Library API (PPT Pertemuan 11) |

## Struktur Folder

```
lib/
├── main.dart
├── models/      # bentuk data (book.dart)
├── services/    # akses data: akun_service.dart, book_service.dart
└── pages/       # tampilan: auth, home, exploration, collection, detail, profile
```

Pola Model - Service - UI mengikuti PPT Pertemuan 11.

## Menjalankan

```
flutter pub get
flutter run
```

Untuk testing di Chrome, gunakan port tetap agar data SharedPreferences tidak hilang
setelah restart:

```
flutter run -d chrome --web-port=5000
```

Fitur SQLite nantinya hanya berjalan di Android (emulator atau HP), tidak di Chrome.

## Mengapa Open Library

Rencana awal memakai Google Books API. Saat pengujian, Google Books menolak request tanpa
API key dengan error `429 Quota exceeded` karena kuota gratis bersama sudah habis. Open Library
dipilih karena gratis, tidak memerlukan API key, dan menyediakan judul, penulis, serta cover.
Keterbatasannya: hasil pencarian Open Library tidak menyertakan deskripsi buku, sehingga
halaman detail menampilkan "Deskripsi tidak tersedia" untuk sebagian besar buku.
