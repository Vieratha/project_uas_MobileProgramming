// Tes logika data detail buku dan sisa hari rental.
import 'package:flutter_test/flutter_test.dart';

import 'package:project_uas/models/book.dart';
import 'package:project_uas/services/transaksi_service.dart';

void main() {
  test('Sisa hari rental berkurang sesuai hari yang sudah lewat', () {
    final DateTime mulai = DateTime(2026, 12, 1, 10);
    final String tanggal = mulai.toIso8601String();

    expect(sisaHariRental(tanggal, mulai), lamaRental);
    expect(sisaHariRental(tanggal, mulai.add(const Duration(days: 3))), 4);
    // Hari ke-7 berarti rental sudah habis
    expect(sisaHariRental(tanggal, mulai.add(const Duration(days: 7))), 0);
  });

  test('Book.fromJson membaca detail dan memilih genre dari subject', () {
    final Book buku = Book.fromJson({
      'key': '/works/OL1W',
      'title': 'Contoh',
      'author_name': ['Penulis A'],
      'first_publish_year': 2015,
      'number_of_pages_median': 320,
      'subject': ['nyt:fiction=2015', 'Fiction', 'Romance'],
    });

    expect(buku.tahun, '2015');
    expect(buku.halaman, '320');
    expect(buku.subjek, 'Fiksi, Romansa');
    expect(buku.gambar, '');
  });

  test('Subject yang bukan genre tidak ditampilkan sebagai genre', () {
    // Contoh subject asli dari Open Library: tempat, tokoh, dan topik umum
    expect(ambilGenre(['Restaurants', 'Kidnapping', 'New York Times bestseller']), '');
    expect(ambilGenre(['Batman (Fictitious character)', 'Fiction']), 'Fiksi');
    // Ejaan berbeda tetap dikenali, dan genre yang sama tidak diulang
    expect(ambilGenre(['Finance, Personal.', 'Personal Finance']), 'Keuangan');
    // Maksimal 3 genre
    expect(ambilGenre(['Fiction', 'Fantasy', 'Romance', 'Horror']), 'Fiksi, Fantasi, Romansa');
  });

  test('Data yang tidak ada di API dibiarkan kosong, bukan dikarang', () {
    final Book buku = Book.fromJson({'key': '/works/OL2W'});
    expect(buku.tahun, '');
    expect(buku.halaman, '');
    expect(buku.subjek, '');
    expect(buku.deskripsi, '');
  });

  test('Book.fromMap memakai kategori buku lokal sebagai subjek', () {
    final Book buku = Book.fromMap({
      'id': 'bumi',
      'judul': 'Bumi',
      'penulis': 'Tere Liye',
      'kategori': 'Fiksi',
      'gambar': 'images/assets/Bumi.jpg',
    });
    expect(buku.subjek, 'Fiksi');
    // keMap lalu fromMap menghasilkan data yang sama
    expect(Book.fromMap(buku.keMap()).keMap(), buku.keMap());
  });
}
