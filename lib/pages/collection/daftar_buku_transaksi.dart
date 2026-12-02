import 'package:flutter/material.dart';
import '../../services/transaksi_service.dart';
import '../../utils/ukuran_buku.dart';
import '../detail/detail_buku_page.dart';
import '../exploration/cari_buku_online_page.dart';

// Menampilkan buku hasil simulasi Beli/Rental dalam baris 4 kolom,
// memakai ukuran cover yang sama dengan buku Koleksi lainnya.
class DaftarBukuTransaksi extends StatelessWidget {
  final Future<List<Map<String, String>>> daftar;
  final double jarak;
  final bool rental;
  // Jumlah maksimal buku yang ditampilkan (untuk ringkasan di halaman Koleksi)
  final int batas;
  // Pesan yang ditampilkan jika belum ada buku
  final String pesanKosong;

  const DaftarBukuTransaksi({
    super.key,
    required this.daftar,
    required this.jarak,
    required this.pesanKosong,
    this.rental = false,
    this.batas = 100,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, String>>>(
      future: daftar,
      builder: (context, snapshot) {
        // Selama data dibaca, belum ditampilkan apa-apa agar pesan kosong tidak berkedip
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(height: 60);
        }

        final List<Map<String, String>> buku =
            (snapshot.data ?? []).take(batas).toList();
        // Empty state: belum ada buku dari simulasi Beli/Rental
        if (buku.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    rental ? Icons.schedule : Icons.menu_book_outlined,
                    size: 36,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    pesanKosong,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Buka Detail Buku lalu tekan Beli atau Rental.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          children: [
            // Buku dibagi menjadi baris berisi 4 buku
            for (int awal = 0; awal < buku.length; awal += 4)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: BarisBuku(
                  jarak: jarak,
                  children: [
                    for (int i = awal; i < awal + 4; i++) ...[
                      if (i > awal) SizedBox(width: jarak),
                      Expanded(
                        // Slot kosong jika baris terakhir kurang dari 4 buku
                        child: i < buku.length
                            ? itemBuku(context, buku[i])
                            : const SizedBox(),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget itemBuku(BuildContext context, Map<String, String> buku) {
    return GestureDetector(
      onTap: () => bukaDetailBuku(context, buku),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: rasioCover,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: coverBuku(buku['gambar']!, double.infinity, double.infinity),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            buku['judul']!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
          Text(
            buku['penulis']!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 9, color: Colors.black54),
          ),
          if (rental)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                // Rental yang belum dimulai menampilkan tanggal mulainya
                statusRental(buku, DateTime.now()) == 'Akan Dimulai'
                    ? 'Mulai ${formatTanggal(buku['tanggalMulai']!)}'
                    : '${sisaHariRental(buku, DateTime.now())} Hari Lagi',
                style: TextStyle(
                  fontSize: 9,
                  color: statusRental(buku, DateTime.now()) == 'Akan Dimulai'
                      ? Colors.orange
                      : const Color(0xff35ad78),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
