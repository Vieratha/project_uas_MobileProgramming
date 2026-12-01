import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/book.dart';

// Masa rental buku dalam hari
const int lamaRental = 7;

// Menghitung sisa hari rental dari tanggal mulai rental
int sisaHariRental(String tanggalRental, DateTime sekarang) {
  final DateTime mulai = DateTime.parse(tanggalRental);
  return lamaRental - sekarang.difference(mulai).inDays;
}

// Simulasi transaksi Beli dan Rental (bukan transaksi sungguhan).
// Daftar buku disimpan di SharedPreferences sebagai List<String> berisi JSON.
// Sumber pola: PPT Pertemuan 10 - Data Persistence (slide 10-11, SharedPreferencesAsync, List<String>).
class TransaksiService {
  final SharedPreferencesAsync prefs = SharedPreferencesAsync();

  Future<List<Map<String, String>>> ambilDaftar(String key) async {
    final List<String> daftar = await prefs.getStringList(key) ?? [];
    return daftar
        .map((teks) => Map<String, String>.from(jsonDecode(teks)))
        .toList();
  }

  Future<void> simpanDaftar(String key, List<Map<String, String>> daftar) async {
    await prefs.setStringList(
      key,
      daftar.map((buku) => jsonEncode(buku)).toList(),
    );
  }

  Future<List<Map<String, String>>> getDimiliki() async {
    return ambilDaftar('buku_dimiliki');
  }

  // Hanya rental yang masih berjalan yang ditampilkan di Rental Aktif
  Future<List<Map<String, String>>> getRentalAktif() async {
    final List<Map<String, String>> daftar = await ambilDaftar('buku_rental');
    return daftar.where((buku) {
      return sisaHariRental(buku['tanggal_rental']!, DateTime.now()) > 0;
    }).toList();
  }

  Future<bool> sudahDimiliki(String id) async {
    final List<Map<String, String>> daftar = await getDimiliki();
    return daftar.any((buku) => buku['id'] == id);
  }

  Future<bool> sedangDirental(String id) async {
    final List<Map<String, String>> daftar = await getRentalAktif();
    return daftar.any((buku) => buku['id'] == id);
  }

  // Buku terbaru disimpan di urutan pertama
  Future<void> beli(Book buku) async {
    final List<Map<String, String>> daftar = await getDimiliki();
    daftar.insert(0, buku.keMap());
    await simpanDaftar('buku_dimiliki', daftar);
  }

  Future<void> rental(Book buku) async {
    // Rental yang sudah habis ikut dibuang saat menyimpan
    final List<Map<String, String>> daftar = await getRentalAktif();
    final Map<String, String> data = buku.keMap();
    data['tanggal_rental'] = DateTime.now().toIso8601String();
    daftar.insert(0, data);
    await simpanDaftar('buku_rental', daftar);
  }
}
