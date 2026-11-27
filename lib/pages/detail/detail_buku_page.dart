import 'package:flutter/material.dart';
import '../../models/book.dart';
import '../../services/database_service.dart';
import '../exploration/cari_buku_online_page.dart';

// Halaman detail untuk buku hasil pencarian Open Library.
class DetailBukuPage extends StatelessWidget {
  final Book buku;

  const DetailBukuPage({super.key, required this.buku});

  Future<void> simpanKeKoleksi(BuildContext context) async {
    String pesan;
    try {
      final bool berhasil = await DatabaseService().tambahKoleksi(buku);
      pesan = berhasil
          ? 'Buku disimpan ke koleksi'
          : 'Buku sudah ada di koleksi';
    } catch (e) {
      // SQLite (sqflite) tidak didukung di web, jadi fitur ini hanya untuk Android
      pesan = 'Gagal menyimpan. Koleksi hanya tersedia di Android.';
    }

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
        title: const Text(
          'Detail Buku',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 10, 22, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: coverBuku(buku.gambar, 110, 160),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        buku.judul,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        buku.penulis,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Sumber: Open Library',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xff3164ff),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Tombol Simpan ke Koleksi disembunyikan sementara,
            // ubah visible menjadi true untuk menampilkan lagi
            Visibility(
              visible: false,
              child: Padding(
                padding: const EdgeInsets.only(top: 20),
                child: SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: () => simpanKeKoleksi(context),
                    icon: const Icon(Icons.bookmark_add_outlined),
                    label: const Text('Simpan ke Koleksi'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff3164ff),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Deskripsi',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              buku.deskripsi,
              style: const TextStyle(
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
