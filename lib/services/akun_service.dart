import 'package:shared_preferences/shared_preferences.dart';

// Ini utnuk menyimpan data akun di perangkat dengan SharedPreferences
class AkunService {
  final SharedPreferencesAsync prefs = SharedPreferencesAsync();

  Future<void> simpanAkun(String nama, String email, String password) async {
    await prefs.setString('nama', nama);
    await prefs.setString('email', email);
    await prefs.setString('password', password);
    await prefs.setString('nomor_handphone', '');
    await prefs.remove('foto_profil');
  }

  // Foto profil disimpan dalam bentuk teks
  Future<String> getFoto() async => await prefs.getString('foto_profil') ?? '';

  Future<void> simpanFoto(String fotoBase64) async {
    await prefs.setString('foto_profil', fotoBase64);
  }

  // Jika belum pernah disimpan, hasilnya diganti teks kosong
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
