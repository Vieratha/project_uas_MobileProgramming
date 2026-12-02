import 'package:flutter/material.dart';
import '../../services/transaksi_service.dart';
import '../exploration/cari_buku_online_page.dart';
import 'invoiceRentalPage.dart';
import 'riwayatPembelianPage.dart';

class RiwayatRentalPage extends StatefulWidget {
  const RiwayatRentalPage({super.key});

  @override
  State<RiwayatRentalPage> createState() => _RiwayatRentalPageState();
}

class _RiwayatRentalPageState extends State<RiwayatRentalPage> {
  late final Future<List<Map<String, String>>> riwayatRental = ambilRiwayat();

  // Hanya transaksi rental, diurutkan dari tanggal transaksi terbaru
  Future<List<Map<String, String>>> ambilRiwayat() async {
    final List<Map<String, String>> semua = await TransaksiService().getSemua();
    final List<Map<String, String>> rental =
        semua.where((transaksi) => transaksi['jenis'] == 'rental').toList();
    // Tanggal berformat ISO, jadi bisa dibandingkan sebagai teks
    rental.sort((a, b) => (b['tanggal'] ?? '').compareTo(a['tanggal'] ?? ''));
    return rental;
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
        title: const Text(
          'Riwayat Transaksi',
          style: TextStyle(
            color: Colors.black,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      //Ini bagian Isi Halaman
      body: Column(
        children: [
          const SizedBox(height: 10),

          //Ini bagian Tab Riwayat Transaksi
          Row(
            children: [
              //Ini bagian Tab Pembelian
              Expanded(
                child: InkWell(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                        const RiwayatPembelianPage(),
                      ),
                    );
                  },
                  child: const Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: Text(
                      'Pembelian',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),

              //Ini bagian Tab Rental
              Expanded(
                child: Container(
                  padding: const EdgeInsets.only(bottom: 10),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: Color(0xff3164ff),
                        width: 2,
                      ),
                    ),
                  ),
                  child: const Text(
                    'Rental',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xff3164ff),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),

          //Ini bagian Daftar Riwayat Rental
          Expanded(
            child: FutureBuilder<List<Map<String, String>>>(
              future: riwayatRental,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final List<Map<String, String>> daftar = snapshot.data ?? [];
                if (daftar.isEmpty) {
                  return const Center(
                    child: Text(
                      'Belum ada riwayat rental.',
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: daftar.length,
                  itemBuilder: (context, index) {
                    return _RentalTransactionCard(transaksi: daftar[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

//Ini bagian Kartu Riwayat Rental
class _RentalTransactionCard extends StatelessWidget {
  final Map<String, String> transaksi;

  const _RentalTransactionCard({required this.transaksi});

  @override
  Widget build(BuildContext context) {
    final String harga = transaksi['harga'] ?? '';
    final String status = statusRental(transaksi, DateTime.now());
    // Warna label: hijau = Aktif, oranye = Akan Dimulai, abu-abu = Selesai
    final Color warnaStatus = status == 'Aktif'
        ? Colors.green
        : status == 'Akan Dimulai'
            ? Colors.orange
            : Colors.grey;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          //Ini bagian Gambar Buku
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: coverBuku(transaksi['gambar'] ?? '', 72, 105),
          ),

          const SizedBox(width: 10),

          //Ini bagian Informasi Buku
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                //Ini bagian Status Rental
                Align(
                  alignment: Alignment.topRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: warnaStatus.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        fontSize: 9,
                        color: warnaStatus,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                //Ini bagian Judul Buku
                Text(
                  transaksi['judul'] ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                //Ini bagian Nama Penulis
                Text(
                  transaksi['penulis'] ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 12),

                //Ini bagian Durasi Rental dan Harga
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xffe5d5ff),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Rental • ${transaksi['durasi']} Hari',
                        style: const TextStyle(
                          fontSize: 9,
                          color: Colors.deepPurple,
                        ),
                      ),
                    ),

                    const Spacer(),

                    Text(
                      harga.isEmpty
                          ? 'Harga tidak tercatat'
                          : formatRupiah(int.parse(harga)),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                //Ini bagian Tanggal dan Invoice
                Row(
                  children: [
                    Text(
                      '${formatTanggal(transaksi['tanggalMulai'] ?? '')} - '
                      '${formatTanggal(transaksi['tanggalBerakhir'] ?? '')}',
                      style: const TextStyle(
                        fontSize: 8,
                        color: Colors.grey,
                      ),
                    ),

                    const Spacer(),

                    //Ini bagian Tombol Lihat Invoice
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                InvoiceRentalPage(transaksi: transaksi),
                          ),
                        );
                      },
                      child: const Text(
                        'Lihat invoice ›',
                        style: TextStyle(
                          fontSize: 9,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}