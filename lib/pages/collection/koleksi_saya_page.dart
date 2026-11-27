import 'package:flutter/material.dart';
import '../../models/book.dart';
import '../../services/database_service.dart';
import '../detail/detail_buku_page.dart';
import '../exploration/cari_buku_online_page.dart';

// Halaman daftar buku yang disimpan pengguna ke database SQLite.
class KoleksiSayaPage extends StatefulWidget {
  const KoleksiSayaPage({super.key});

  @override
  State<KoleksiSayaPage> createState() => _KoleksiSayaPageState();
}

class _KoleksiSayaPageState extends State<KoleksiSayaPage> {
  final DatabaseService databaseService = DatabaseService();
  late Future<List<Book>> daftarKoleksi;

  @override
  void initState() {
    super.initState();
    daftarKoleksi = databaseService.getKoleksi();
  }

  // Membaca ulang isi tabel setelah data berubah
  void muatUlang() {
    setState(() {
      daftarKoleksi = databaseService.getKoleksi();
    });
  }

  void konfirmasiHapus(Book buku) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus dari Koleksi'),
          content: Text('Hapus "${buku.judul}" dari koleksi?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                await databaseService.hapusKoleksi(buku.id);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Buku dihapus dari koleksi')),
                );
                muatUlang();
              },
              child: const Text(
                'Hapus',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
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
          'Koleksi Saya',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: FutureBuilder<List<Book>>(
        future: daftarKoleksi,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return pesan(
              Icons.error_outline,
              'Gagal memuat koleksi.\nKoleksi hanya tersedia di Android.',
            );
          }

          final List<Book> koleksi = snapshot.data ?? [];
          if (koleksi.isEmpty) {
            return pesan(
              Icons.bookmark_border,
              'Koleksi masih kosong.\nSimpan buku dari pencarian online.',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 5, 20, 20),
            itemCount: koleksi.length,
            itemBuilder: (context, index) {
              final Book buku = koleksi[index];
              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(8),
                  leading: coverBuku(buku.gambar, 45, 65),
                  title: Text(
                    buku.judul,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    buku.penulis,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: IconButton(
                    onPressed: () => konfirmasiHapus(buku),
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailBukuPage(buku: buku),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget pesan(IconData icon, String teks) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 50, color: Colors.grey),
          const SizedBox(height: 12),
          Text(
            teks,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
