import 'package:flutter/material.dart';
import '../../models/book.dart';
import '../../utils/ukuran_buku.dart';
import '../detail/detail_buku_page.dart';
import '../exploration/cari_buku_online_page.dart';

// Halaman "Lihat Semua" untuk satu section buku di Home.
// Memakai Future yang sama dengan Home, jadi tidak mengirim request baru.
class LihatSemuaPage extends StatelessWidget {
  final String judul;
  final Future<List<Book>>? bukuApi;
  final List<Map<String, String>> bukuLokal;

  const LihatSemuaPage({
    super.key,
    required this.judul,
    required this.bukuApi,
    required this.bukuLokal,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
        title: Text(
          judul,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: bukuApi == null
          ? gridBuku(bukuLokal)
          : FutureBuilder<List<Book>>(
              future: bukuApi,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final List<Book> hasil = snapshot.data ?? [];
                //API gagal atau kosong: tampilkan data lokal dengan keterangan
                if (snapshot.hasError || hasil.isEmpty) {
                  return Column(
                    children: [
                      const Padding(
                        padding: EdgeInsets.fromLTRB(16, 4, 16, 0),
                        child: Text(
                          'Gagal memuat dari Open Library. Menampilkan data lokal.',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ),
                      Expanded(child: gridBuku(bukuLokal)),
                    ],
                  );
                }

                return gridBuku(hasil.map((buku) => buku.keMap()).toList());
              },
            ),
    );
  }

  Widget gridBuku(List<Map<String, String>> daftarBuku) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      //Lebar satu kolom maksimal sama dengan batas cover di halaman lain
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: lebarMaksCover,
        mainAxisSpacing: 16,
        crossAxisSpacing: 12,
        //Lebih tinggi dari rasio cover agar ada ruang untuk judul dan penulis
        childAspectRatio: 0.5,
      ),
      itemCount: daftarBuku.length,
      itemBuilder: (context, index) {
        final Map<String, String> buku = daftarBuku[index];
        return GestureDetector(
          onTap: () => bukaDetailBuku(context, buku),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: rasioCover,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: coverBuku(
                    buku['gambar']!,
                    double.infinity,
                    double.infinity,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                buku['judul']!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                buku['penulis']!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
