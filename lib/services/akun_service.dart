import 'package:shared_preferences/shared_preferences.dart';

// Menyimpan data akun di perangkat menggunakan SharedPreferences.
// Sumber pola: PPT Pertemuan 10 - Data Persistence (slide 11, SharedPreferencesAsync).
class AkunService {
  final SharedPreferencesAsync prefs = SharedPreferencesAsync();

  Future<void> simpanAkun(String nama, String email, String password) async {
    await prefs.setString('nama', nama);
    await prefs.setString('email', email);
    await prefs.setString('password', password);
    // Akun baru dimulai tanpa nomor HP dari akun sebelumnya
    await prefs.setString('nomor_handphone', '');
  }

  // Nilai bisa null jika belum pernah disimpan, jadi diberi default ''
  Future<String> getNama() async => await prefs.getString('nama') ?? '';
  Future<String> getEmail() async => await prefs.getString('email') ?? '';
  Future<String> getPassword() async => await prefs.getString('password') ?? '';
  Future<String> getNomorHandphone() async =>
      await prefs.getString('nomor_handphone') ?? '';

  Future<void> simpanProfil(
      String nama, String email, String nomorHandphone) async {
    await prefs.setString('nama', nama);
    await prefs.setString('email', email);
    await prefs.setString('nomor_handphone', nomorHandphone);
  }

  Future<void> simpanPassword(String password) async {
    await prefs.setString('password', password);
  }
}
