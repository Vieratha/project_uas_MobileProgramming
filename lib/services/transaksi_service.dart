import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/book.dart';

// =====================================================================
// Harga simulasi aplikasi (bukan harga sungguhan)
// =====================================================================

// Harga beli dan harga rental (7, 14, 30 hari) untuk setiap kategori harga
const Map<String, int> daftarHargaBeli = {
  'Novel tipis / cerita anak': 45000,
  'Novel umum': 75000,
  'Novel tebal / fantasi': 110000,
  'Komik / manga': 40000,
  'Pengembangan diri': 85000,
  'Akademik / referensi': 125000,
};

const Map<String, List<int>> daftarHargaRental = {
  'Novel tipis / cerita anak': [5000, 8000, 12000],
  'Novel umum': [8000, 12000, 18000],
  'Novel tebal / fantasi': [12000, 18000, 25000],
  'Komik / manga': [5000, 8000, 12000],
  'Pengembangan diri': [9000, 14000, 20000],
  'Akademik / referensi': [12000, 18000, 28000],
};

// Pilihan durasi rental dalam hari (urutannya sama dengan daftarHargaRental)
const List<int> pilihanDurasiRental = [7, 14, 30];

// Menentukan kategori harga dari genre buku (contoh genre: 'Fiksi Anak, Fiksi, Fantasi').
// Dicek berurutan, jadi buku dengan genre Fantasi dihitung sebagai novel tebal / fantasi.
String kategoriHarga(String genre) {
  if (genre.contains('Komik')) {
    return 'Komik / manga';
  }
  if (genre.contains('Fantasi') || genre.contains('Fiksi Ilmiah')) {
    return 'Novel tebal / fantasi';
  }
  if (genre.contains('Fiksi Anak')) {
    return 'Novel tipis / cerita anak';
  }
  if (genre.contains('Pengembangan Diri') ||
      genre.contains('Keuangan') ||
      genre.contains('Bisnis') ||
      genre.contains('Psikologi') ||
      genre.contains('Spiritual')) {
    return 'Pengembangan diri';
  }
  if (genre.contains('Filsafat') || genre.contains('Nonfiksi')) {
    return 'Akademik / referensi';
  }
  // Genre lain atau genre tidak diketahui memakai harga novel umum
  return 'Novel umum';
}

// Harga beli = harga dasar kategori x persentase akses
// (E-Book 70%, Buku Fisik 100%), dibulatkan ke kelipatan Rp500 terdekat
int hargaBeli(String genre, String akses) {
  final int hargaDasar = daftarHargaBeli[kategoriHarga(genre)]!;
  final double persen = akses == 'E-Book' ? 0.7 : 1.0;
  return (hargaDasar * persen / 500).round() * 500;
}

int hargaRental(String genre, int durasiHari) {
  final int urutan = pilihanDurasiRental.indexOf(durasiHari);
  return daftarHargaRental[kategoriHarga(genre)]![urutan];
}

// Contoh: 75000 menjadi 'Rp75.000'
String formatRupiah(int harga) {
  final String angka = harga.toString();
  String hasil = '';
  for (int i = 0; i < angka.length; i++) {
    // Titik ditambahkan setiap 3 digit dari kanan
    if (i > 0 && (angka.length - i) % 3 == 0) {
      hasil += '.';
    }
    hasil += angka[i];
  }
  return 'Rp$hasil';
}

// Contoh: '2026-12-02T10:00:00' menjadi '2 Des 2026'. Data kosong menjadi ''
String formatTanggal(String tanggalIso) {
  if (tanggalIso.isEmpty) {
    return '';
  }
  const List<String> bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];
  final DateTime tanggal = DateTime.parse(tanggalIso);
  return '${tanggal.day} ${bulan[tanggal.month - 1]} ${tanggal.year}';
}

// =====================================================================
// Status rental
// =====================================================================

// Tanggal tanpa jam, agar perhitungan hari tidak terpengaruh jam transaksi
DateTime tanggalSaja(DateTime waktu) {
  return DateTime(waktu.year, waktu.month, waktu.day);
}

// 'Akan Dimulai' jika tanggal mulai belum tiba, 'Aktif' selama masa rental,
// dan 'Selesai' mulai dari tanggal berakhir
String statusRental(Map<String, String> transaksi, DateTime sekarang) {
  final DateTime hariIni = tanggalSaja(sekarang);
  final DateTime mulai = DateTime.parse(transaksi['tanggalMulai']!);
  final DateTime berakhir = DateTime.parse(transaksi['tanggalBerakhir']!);

  if (hariIni.isBefore(mulai)) {
    return 'Akan Dimulai';
  }
  if (hariIni.isBefore(berakhir)) {
    return 'Aktif';
  }
  return 'Selesai';
}

// Sisa hari rental. Rental yang belum dimulai dihitung sisa penuh (sama dengan durasi)
int sisaHariRental(Map<String, String> transaksi, DateTime sekarang) {
  final DateTime hariIni = tanggalSaja(sekarang);
  final DateTime mulai = DateTime.parse(transaksi['tanggalMulai']!);
  final DateTime berakhir = DateTime.parse(transaksi['tanggalBerakhir']!);

  final DateTime dihitungDari = hariIni.isBefore(mulai) ? mulai : hariIni;
  final int sisa = berakhir.difference(dihitungDari).inDays;
  return sisa < 0 ? 0 : sisa;
}

// =====================================================================
// Migrasi data lama (buku_dimiliki dan buku_rental) ke riwayat_transaksi
// =====================================================================

// Masa rental pada sistem lama selalu 7 hari (konstanta lamaRental di kode lama)
const int durasiRentalLama = 7;

// Menggabungkan data lama ke riwayat tanpa menggandakan data.
// ID data impor selalu sama untuk buku yang sama, sehingga data yang sudah ada dilewati.
// Harga, metode, dan data pembeli tidak tersedia di data lama, jadi dibiarkan kosong.
List<Map<String, String>> gabungkanDataLama(
  List<Map<String, String>> riwayat,
  List<Map<String, String>> lamaDimiliki,
  List<Map<String, String>> lamaRental,
) {
  final List<Map<String, String>> hasil = List.of(riwayat);
  final List<String> idTersimpan =
      hasil.map((transaksi) => transaksi['idTransaksi'] ?? '').toList();

  for (Map<String, String> buku in lamaDimiliki) {
    final String id = 'IMPOR-BELI-${buku['id']}';
    if (idTersimpan.contains(id)) continue;

    hasil.add({
      ...buku,
      'idTransaksi': id,
      'jenis': 'beli',
      'sumber': 'impor',
      'status': 'Berhasil',
      'tanggal': '',
      'harga': '',
      'metode': '',
    });
    idTersimpan.add(id);
  }

  for (Map<String, String> buku in lamaRental) {
    final String tanggalRental = buku['tanggal_rental'] ?? '';
    final String id = 'IMPOR-RENTAL-${buku['id']}-$tanggalRental';
    if (tanggalRental.isEmpty || idTersimpan.contains(id)) continue;

    final DateTime mulai = tanggalSaja(DateTime.parse(tanggalRental));
    final Map<String, String> data = Map.of(buku)..remove('tanggal_rental');
    hasil.add({
      ...data,
      'idTransaksi': id,
      'jenis': 'rental',
      'sumber': 'impor',
      'status': 'Berhasil',
      'tanggal': tanggalRental,
      'harga': '',
      'metode': '',
      'durasi': '$durasiRentalLama',
      'tanggalMulai': mulai.toIso8601String(),
      'tanggalBerakhir':
          mulai.add(const Duration(days: durasiRentalLama)).toIso8601String(),
    });
    idTersimpan.add(id);
  }

  return hasil;
}

// =====================================================================
// Service transaksi
// =====================================================================

// Semua transaksi (beli dan rental) disimpan di satu key 'riwayat_transaksi'
// berupa List<String> berisi JSON. Buku Dimiliki, Rental Aktif, Riwayat, dan
// Invoice semuanya membaca dari data yang sama.
// Sumber pola: PPT Pertemuan 10 - Data Persistence (slide 10-11, SharedPreferencesAsync, List<String>).
class TransaksiService {
  final SharedPreferencesAsync prefs = SharedPreferencesAsync();

  // Migrasi cukup dijalankan sekali selama aplikasi terbuka
  static Future<void>? prosesMigrasi;

  Future<List<Map<String, String>>> ambilDaftar(String key) async {
    final List<String> daftar = await prefs.getStringList(key) ?? [];
    return daftar
        .map((teks) => Map<String, String>.from(jsonDecode(teks)))
        .toList();
  }

  Future<void> simpanDaftar(String key, List<Map<String, String>> daftar) async {
    await prefs.setStringList(
      key,
      daftar.map((data) => jsonEncode(data)).toList(),
    );
  }

  Future<void> migrasiDataLama() {
    prosesMigrasi ??= jalankanMigrasi();
    return prosesMigrasi!;
  }

  Future<void> jalankanMigrasi() async {
    if (await prefs.getBool('migrasi_transaksi_selesai') == true) {
      return;
    }

    final List<Map<String, String>> riwayat =
        await ambilDaftar('riwayat_transaksi');
    final List<Map<String, String>> lamaDimiliki =
        await ambilDaftar('buku_dimiliki');
    final List<Map<String, String>> lamaRental = await ambilDaftar('buku_rental');

    await simpanDaftar(
      'riwayat_transaksi',
      gabungkanDataLama(riwayat, lamaDimiliki, lamaRental),
    );
    await prefs.setBool('migrasi_transaksi_selesai', true);

    // Data lama baru dihapus setelah riwayat dan penanda migrasi berhasil disimpan
    await prefs.remove('buku_dimiliki');
    await prefs.remove('buku_rental');
  }

  // Semua transaksi, terbaru di urutan pertama
  Future<List<Map<String, String>>> getSemua() async {
    await migrasiDataLama();
    return ambilDaftar('riwayat_transaksi');
  }

  // Riwayat satu jenis transaksi ('beli' atau 'rental'), terbaru di atas.
  // Tanggal berformat ISO sehingga bisa diurutkan sebagai teks;
  // data impor pembelian tanpa tanggal otomatis berada di bawah.
  Future<List<Map<String, String>>> getRiwayat(String jenis) async {
    final List<Map<String, String>> hasil =
        (await getSemua()).where((transaksi) => transaksi['jenis'] == jenis).toList();
    hasil.sort((a, b) => (b['tanggal'] ?? '').compareTo(a['tanggal'] ?? ''));
    return hasil;
  }

  Future<void> simpanTransaksi(Map<String, String> transaksi) async {
    final List<Map<String, String>> semua = await getSemua();
    semua.insert(0, transaksi);
    await simpanDaftar('riwayat_transaksi', semua);
  }

  // Buku Dimiliki = transaksi beli yang berhasil (satu buku hanya muncul sekali)
  Future<List<Map<String, String>>> getDimiliki() async {
    final List<Map<String, String>> hasil = [];
    for (Map<String, String> transaksi in await getSemua()) {
      final bool beli =
          transaksi['jenis'] == 'beli' && transaksi['status'] == 'Berhasil';
      final bool sudahAda = hasil.any((buku) => buku['id'] == transaksi['id']);
      if (beli && !sudahAda) {
        hasil.add(transaksi);
      }
    }
    return hasil;
  }

  // Rental Aktif = transaksi rental yang sedang berjalan (bukan Akan Dimulai / Selesai)
  Future<List<Map<String, String>>> getRentalAktif() async {
    final List<Map<String, String>> semua = await getSemua();
    return semua.where((transaksi) {
      return transaksi['jenis'] == 'rental' &&
          statusRental(transaksi, DateTime.now()) == 'Aktif';
    }).toList();
  }

  // Rental yang sudah dibayar tetapi tanggal mulainya belum tiba.
  // Ditampilkan terpisah dari Rental Aktif agar tidak dianggap hilang.
  Future<List<Map<String, String>>> getRentalTerjadwal() async {
    final List<Map<String, String>> semua = await getSemua();
    return semua.where((transaksi) {
      return transaksi['jenis'] == 'rental' &&
          statusRental(transaksi, DateTime.now()) == 'Akan Dimulai';
    }).toList();
  }

  Future<bool> sudahDimiliki(String idBuku) async {
    final List<Map<String, String>> daftar = await getDimiliki();
    return daftar.any((buku) => buku['id'] == idBuku);
  }

  // Rental yang masih berjalan atau akan dimulai dianggap belum selesai
  Future<bool> sedangDirental(String idBuku) async {
    final List<Map<String, String>> semua = await getSemua();
    return semua.any((transaksi) {
      return transaksi['jenis'] == 'rental' &&
          transaksi['id'] == idBuku &&
          statusRental(transaksi, DateTime.now()) != 'Selesai';
    });
  }

  // ID unik dari waktu sekarang dalam milidetik, juga dipakai sebagai nomor invoice
  String buatIdTransaksi() {
    return 'TRX${DateTime.now().millisecondsSinceEpoch}';
  }

  // Menyimpan transaksi pembelian. Harga final ikut disimpan,
  // jadi transaksi lama tidak berubah jika tabel harga diubah.
  Future<Map<String, String>> beli({
    required Book buku,
    required String metode,
    required String akses,
    required String nama,
    required String email,
    required String telepon,
    required String alamat,
  }) async {
    final Map<String, String> transaksi = {
      ...buku.keMap(),
      'idTransaksi': buatIdTransaksi(),
      'jenis': 'beli',
      'sumber': 'aplikasi',
      'status': 'Berhasil',
      'tanggal': DateTime.now().toIso8601String(),
      'harga': '${hargaBeli(buku.subjek, akses)}',
      'kategoriHarga': kategoriHarga(buku.subjek),
      'metode': metode,
      'akses': akses,
      'nama': nama,
      'email': email,
      'telepon': telepon,
      'alamat': alamat,
    };
    await simpanTransaksi(transaksi);
    return transaksi;
  }

  // Menyimpan transaksi rental dari halaman Pembayaran Rental.
  // Tanggal berakhir = tanggal mulai + durasi, harga final ikut disimpan.
  Future<Map<String, String>> rental({
    required Book buku,
    required int durasi,
    required DateTime tanggalMulai,
    required String metode,
    required String akses,
    required String nama,
    required String email,
    required String telepon,
    required String alamat,
  }) async {
    final DateTime mulai = tanggalSaja(tanggalMulai);
    final Map<String, String> transaksi = {
      ...buku.keMap(),
      'idTransaksi': buatIdTransaksi(),
      'jenis': 'rental',
      'sumber': 'aplikasi',
      'status': 'Berhasil',
      'tanggal': DateTime.now().toIso8601String(),
      'harga': '${hargaRental(buku.subjek, durasi)}',
      'kategoriHarga': kategoriHarga(buku.subjek),
      'metode': metode,
      'akses': akses,
      'nama': nama,
      'email': email,
      'telepon': telepon,
      'alamat': alamat,
      'durasi': '$durasi',
      'tanggalMulai': mulai.toIso8601String(),
      'tanggalBerakhir': mulai.add(Duration(days: durasi)).toIso8601String(),
    };
    await simpanTransaksi(transaksi);
    return transaksi;
  }
}
