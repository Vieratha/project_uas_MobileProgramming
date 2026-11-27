import 'package:flutter/material.dart';
import '../../services/akun_service.dart';

class Keamanan2Page extends StatefulWidget {
  const Keamanan2Page({super.key});

  @override
  State<Keamanan2Page> createState() => _Keamanan2PageState();
}

class _Keamanan2PageState extends State<Keamanan2Page> {
  bool passwordVisible = false;
  final TextEditingController passwordBaruController = TextEditingController();

  Future<void> simpanPasswordBaru() async {
    if (passwordBaruController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password baru harus diisi')),
      );
      return;
    }

    await AkunService().simpanPassword(passwordBaruController.text);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Password berhasil diubah')),
    );

    // Kembali ke halaman Profil (melewati halaman password lama)
    Navigator.pop(context);
    Navigator.pop(context);
  }

  @override
  void dispose() {
    passwordBaruController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      //Ini bagian AppBar
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
      ),

      //Ini bagian Isi Halaman
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 15),

            //Ini bagian Judul Halaman
            const Text(
              'Masukkan password baru',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: Color(0xff17005c),
              ),
            ),

            const SizedBox(height: 45),

            //Ini bagian Input Password Baru
            TextField(
              controller: passwordBaruController,
              obscureText: !passwordVisible,
              decoration: InputDecoration(
                hintText: 'Password Baru',

                //Ini bagian Tombol Lihat Password
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      passwordVisible = !passwordVisible;
                    });
                  },
                  icon: Icon(
                    passwordVisible
                        ? Icons.visibility
                        : Icons.visibility_off,
                    color: Colors.grey,
                  ),
                ),

                //Ini bagian Garis Input Password
                enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: Colors.grey,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 90),

            //Ini bagian Tombol Selesai
            SizedBox(
              width: double.infinity,
              height: 42,
              child: ElevatedButton(
                onPressed: simpanPasswordBaru,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff3164ff),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Selesai',
                  style: TextStyle(
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}