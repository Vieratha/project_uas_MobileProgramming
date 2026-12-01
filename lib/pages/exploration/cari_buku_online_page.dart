import 'package:flutter/material.dart';
import '../../models/book.dart';
import '../../services/book_service.dart';
import '../detail/detail_buku_page.dart';

// Halaman pencarian buku online menggunakan Open Library API.
class CariBukuOnlinePage extends StatefulWidget {
  final String keywordAwal;

  const CariBukuOnlinePage({super.key, this.keywordAwal = ''});

  @override
  State<CariBukuOnlinePage> createState() => _CariBukuOnlinePageState();
}

class _CariBukuOnlinePageState extends State<CariBukuOnlinePage> {
  final TextEditingController searchController = TextEditingController();
  final BookService bookService = BookService();

  // Future disimpan di state agar request tidak diulang setiap build (PPT 11 slide 17)
  Future<List<Book>>? hasilCari;

  @override
  void initState() {
    super.initState();
    searchController.text = widget.keywordAwal;
    if (widget.keywordAwal.isNotEmpty) {
      cari();
    }
  }

  void cari() {
    final String keyword = searchController.text.trim();
    if (keyword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan kata kunci terlebih dahulu')),
      );
      return;
    }

    setState(() {
      hasilCari = bookService.cariBuku(keyword);
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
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
          'Cari Buku Online',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 5, 20, 10),
            child: TextField(
              controller: searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (value) => cari(),
              decoration: InputDecoration(
                hintText: 'Judul, penulis, atau topik...',
                filled: true,
                fillColor: const Color(0xffF1F1F1),
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                suffixIcon: IconButton(
                  onPressed: cari,
                  icon: const Icon(
                    Icons.arrow_forward,
                    color: Color(0xff3164ff),
                  ),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          Expanded(child: tampilanHasil()),
        ],
      ),
    );
  }

  // Sumber pola: PPT Pertemuan 11 (slide 17-19, FutureBuilder dan tiga kondisi UI)
  Widget tampilanHasil() {
    if (hasilCari == null) {
      return pesan(
        Icons.travel_explore,
        'Cari buku dari Open Library',
      );
    }

    return FutureBuilder<List<Book>>(
      future: hasilCari,
      builder: (context, snapshot) {
        //Kondisi Loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        //Kondisi Error
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.wifi_off, size: 50, color: Colors.grey),
                  const SizedBox(height: 12),
                  const Text(
                    'Gagal memuat data. Periksa koneksi internet.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: cari,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        //Kondisi Data Kosong
        final List<Book> daftarBuku = snapshot.data ?? [];
        if (daftarBuku.isEmpty) {
          return pesan(Icons.search_off, 'Buku tidak ditemukan');
        }

        //Kondisi Berhasil
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          itemCount: daftarBuku.length,
          itemBuilder: (context, index) {
            final Book buku = daftarBuku[index];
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
                trailing: const Icon(Icons.chevron_right),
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
    );
  }

  Widget pesan(IconData icon, String teks) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 50, color: Colors.grey),
          const SizedBox(height: 12),
          Text(teks, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}

// Cover buku dari internet atau assets, memakai ikon buku jika cover tidak ada atau gagal dimuat
Widget coverBuku(String url, double lebar, double tinggi) {
  final Widget gambarKosong = Container(
    width: lebar,
    height: tinggi,
    color: const Color(0xffE8EEFF),
    child: const Icon(Icons.menu_book, color: Color(0xff3164ff)),
  );

  if (url.isEmpty) {
    return gambarKosong;
  }

  // Buku lokal memakai gambar dari folder assets
  if (url.startsWith('images/')) {
    return Image.asset(url, width: lebar, height: tinggi, fit: BoxFit.cover);
  }

  return Image.network(
    url,
    width: lebar,
    height: tinggi,
    fit: BoxFit.cover,
    errorBuilder: (context, error, stackTrace) => gambarKosong,
  );
}
