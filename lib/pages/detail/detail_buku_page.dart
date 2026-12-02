import 'package:flutter/material.dart';
import '../../models/book.dart';
import '../../services/book_service.dart';
import '../../services/database_service.dart';
import '../../services/transaksi_service.dart';
import '../../utils/ukuran_buku.dart';
import '../exploration/cari_buku_online_page.dart';
import 'bacaNovelPage.dart';
import 'paymentPembelian.dart';
import 'paymentRental.dart';

// Membuka halaman detail dari card buku (data Map dari Home, Eksplorasi, atau Lihat Semua)
void bukaDetailBuku(BuildContext context, Map<String, String> buku) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => DetailBukuPage(buku: Book.fromMap(buku)),
    ),
  );
}

// Halaman detail untuk buku dari Open Library maupun buku lokal.
class DetailBukuPage extends StatefulWidget {
  final Book buku;

  const DetailBukuPage({super.key, required this.buku});

  @override
  State<DetailBukuPage> createState() => _DetailBukuPageState();
}

class _DetailBukuPageState extends State<DetailBukuPage> {
  final TransaksiService transaksiService = TransaksiService();
  late Future<String> deskripsi;
  // true jika buku sudah dibeli atau rental-nya sedang aktif (menentukan label tombol Baca)
  late Future<bool> aksesPenuh;

  @override
  void initState() {
    super.initState();
    deskripsi = ambilDeskripsi();
    aksesPenuh = cekAksesPenuh(widget.buku.id);
  }

  // Deskripsi lengkap tidak ikut di hasil pencarian, jadi diambil terpisah dari API.
  // Jika tidak ada, dipakai kalimat pertama buku (jika ada)
  Future<String> ambilDeskripsi() async {
    final String dariApi = await BookService().ambilDeskripsi(widget.buku.id);
    return dariApi.isNotEmpty ? dariApi : widget.buku.deskripsi;
  }

  void tampilkanPesan(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan)),
    );
  }

  // Setelah kembali (misalnya selesai membeli), hak akses baca dicek ulang
  Future<void> bukaHalaman(Widget halaman) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => halaman),
    );
    if (!mounted) return;
    setState(() {
      aksesPenuh = cekAksesPenuh(widget.buku.id);
    });
  }

  // Semua buku dibeli lewat halaman Pembayaran Pembelian (layout UTS)
  Future<void> beliBuku() async {
    if (await transaksiService.sudahDimiliki(widget.buku.id)) {
      tampilkanPesan('Buku ini sudah ada di Buku Dimiliki');
      return;
    }
    bukaHalaman(PembayaranPembelianPage(buku: widget.buku));
  }

  // Semua buku dirental lewat halaman Pembayaran Rental (layout UTS)
  Future<void> rentalBuku() async {
    if (await transaksiService.sudahDimiliki(widget.buku.id)) {
      tampilkanPesan('Buku ini sudah kamu miliki, tidak perlu dirental');
      return;
    }
    // Rental yang masih Akan Dimulai atau Aktif tidak boleh dibuat lagi
    if (await transaksiService.sedangDirental(widget.buku.id)) {
      tampilkanPesan('Buku ini masih punya rental yang aktif atau terjadwal');
      return;
    }
    bukaHalaman(PembayaranRentalPage(buku: widget.buku));
  }

  Future<void> simpanKeKoleksi(BuildContext context) async {
    String pesan;
    try {
      final bool berhasil = await DatabaseService().tambahKoleksi(widget.buku);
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

  // Kotak kecil berisi satu informasi buku, contoh: Tahun Terbit
  Widget infoBuku(String label, String isi, {String kosong = 'Tidak tersedia'}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xffF1F4FF),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            // Data yang tidak ada di API tidak dikarang
            isi.isEmpty ? kosong : isi,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: isi.isEmpty ? Colors.grey : Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget tombol(String teks, Color warna, VoidCallback aksi) {
    return Expanded(
      child: SizedBox(
        height: 42,
        child: ElevatedButton(
          onPressed: aksi,
          style: ElevatedButton.styleFrom(
            backgroundColor: warna,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          child: Text(
            teks,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Book buku = widget.buku;
    final bool dariApi = buku.id.startsWith('/works/');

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
        child: Center(
          //Lebar isi dibatasi agar tetap rapi di layar lebar
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: coverBuku(buku.gambar, 110, 110 / rasioCover),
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
                              color: Colors.black54,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            dariApi ? 'Sumber: Open Library' : 'Sumber: Koleksi Libra',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xff3164ff),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                //Tahun dan Halaman pendek, jadi bersebelahan dengan tinggi yang sama.
                //Genre bisa panjang, jadi diberi baris sendiri selebar layar
                Row(
                  children: [
                    Expanded(child: infoBuku('Tahun Terbit', buku.tahun)),
                    const SizedBox(width: 8),
                    Expanded(child: infoBuku('Halaman', buku.halaman)),
                  ],
                ),
                const SizedBox(height: 8),
                //Genre berasal dari subject Open Library atau kategori buku lokal
                infoBuku('Genre', buku.subjek, kosong: 'Genre tidak tersedia'),

                const SizedBox(height: 20),

                Row(
                  children: [
                    // Harga baru ditampilkan di halaman pembayaran (sesuai akses / durasi)
                    tombol('Beli', const Color(0xff3164ff), beliBuku),
                    const SizedBox(width: 12),
                    tombol('Rental', const Color(0xff35ad78), rentalBuku),
                  ],
                ),

                const SizedBox(height: 12),

                // Tombol Baca: semua bab jika punya akses, selain itu hanya cuplikan Bab 1
                FutureBuilder<bool>(
                  future: aksesPenuh,
                  builder: (context, snapshot) {
                    final bool penuh = snapshot.data ?? false;
                    return SizedBox(
                      width: double.infinity,
                      height: 42,
                      child: OutlinedButton.icon(
                        onPressed: () => bukaHalaman(
                          BacaNovelPage(buku: widget.buku, dariDetail: true),
                        ),
                        icon: Icon(penuh ? Icons.menu_book : Icons.chrome_reader_mode_outlined),
                        label: Text(
                          penuh ? 'Baca Buku' : 'Baca Cuplikan',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xff3164ff),
                          side: const BorderSide(color: Color(0xff3164ff)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    );
                  },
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
                  'Tentang Buku Ini',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                FutureBuilder<String>(
                  future: deskripsi,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.all(12),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    final String teks = snapshot.data ?? '';
                    return Text(
                      teks.isEmpty ? 'Informasi tidak tersedia.' : teks,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: teks.isEmpty ? Colors.grey : Colors.black87,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
