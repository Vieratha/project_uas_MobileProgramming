// Tes logika data detail buku dan sisa hari rental.
import 'package:flutter_test/flutter_test.dart';

import 'package:project_uas/models/book.dart';
import 'package:project_uas/services/transaksi_service.dart';

void main() {
  test('Status dan sisa hari rental dihitung dari tanggal mulai dan berakhir', () {
    final Map<String, String> rental = {
      'tanggalMulai': DateTime(2026, 12, 5).toIso8601String(),
      'tanggalBerakhir': DateTime(2026, 12, 12).toIso8601String(),
    };

    // Sebelum tanggal mulai: belum aktif, sisa hari penuh
    expect(statusRental(rental, DateTime(2026, 12, 2, 23)), 'Akan Dimulai');
    expect(sisaHariRental(rental, DateTime(2026, 12, 2)), 7);
    // Jam transaksi tidak memengaruhi hitungan hari
    expect(statusRental(rental, DateTime(2026, 12, 5, 8)), 'Aktif');
    expect(sisaHariRental(rental, DateTime(2026, 12, 8, 22)), 4);
    // Mulai tanggal berakhir, rental selesai dan sisa tidak negatif
    expect(statusRental(rental, DateTime(2026, 12, 12)), 'Selesai');
    expect(sisaHariRental(rental, DateTime(2026, 12, 20)), 0);
  });

  test('Harga simulasi mengikuti kategori dari genre buku', () {
    expect(kategoriHarga('Fiksi'), 'Novel umum');
    expect(kategoriHarga(''), 'Novel umum');
    expect(kategoriHarga('Fiksi Anak, Fantasi'), 'Novel tebal / fantasi');
    expect(kategoriHarga('Fiksi Anak'), 'Novel tipis / cerita anak');
    expect(kategoriHarga('Komik, Fantasi'), 'Komik / manga');
    expect(kategoriHarga('Spiritual'), 'Pengembangan diri');
    expect(kategoriHarga('Nonfiksi, Filsafat'), 'Akademik / referensi');

    // E-Book 70% dari harga dasar, Buku Fisik 100%
    expect(hargaBeli('Fiksi', 'E-Book'), 52500);
    expect(hargaBeli('Fiksi', 'Buku Fisik'), 75000);
    expect(hargaBeli('Fiksi Anak', 'E-Book'), 31500);
    expect(hargaBeli('Fantasi', 'E-Book'), 77000);
    expect(hargaBeli('Komik', 'E-Book'), 28000);
    expect(hargaBeli('Spiritual', 'E-Book'), 59500);
    expect(hargaBeli('Nonfiksi', 'E-Book'), 87500);
    expect(hargaBeli('Nonfiksi', 'Buku Fisik'), 125000);
    expect(hargaRental('Fiksi', 14), 12000);
    expect(hargaRental('Nonfiksi', 30), 28000);
    expect(formatRupiah(75000), 'Rp75.000');
    expect(formatRupiah(125000), 'Rp125.000');
    expect(formatRupiah(5000), 'Rp5.000');
  });

  test('Migrasi data lama tidak menggandakan data saat dijalankan ulang', () {
    final List<Map<String, String>> lamaDimiliki = [
      {'id': 'bumi', 'judul': 'Bumi', 'penulis': 'Tere Liye', 'gambar': ''},
    ];
    final List<Map<String, String>> lamaRental = [
      {
        'id': 'laut',
        'judul': 'Laut',
        'penulis': 'A',
        'gambar': '',
        'tanggal_rental': DateTime(2026, 12, 1, 10).toIso8601String(),
      },
    ];

    final hasil = gabungkanDataLama([], lamaDimiliki, lamaRental);
    expect(hasil.length, 2);
    expect(hasil[0]['sumber'], 'impor');
    // Harga dan metode tidak dikarang
    expect(hasil[0]['harga'], '');
    expect(hasil[0]['metode'], '');
    expect(hasil[1]['tanggalBerakhir'], DateTime(2026, 12, 8).toIso8601String());

    // Dijalankan lagi dengan data yang sama: jumlah tetap 2
    expect(gabungkanDataLama(hasil, lamaDimiliki, lamaRental).length, 2);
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
