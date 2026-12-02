
import 'package:flutter/material.dart';
import '../../services/transaksi_service.dart';
import '../exploration/cari_buku_online_page.dart';
import 'riwayatRentalPage.dart';

// Invoice dibuat dari satu data transaksi rental di riwayat_transaksi
class InvoiceRentalPage extends StatelessWidget {
  final Map<String, String> transaksi;
  // true jika invoice dibuka langsung setelah pembayaran (bukan dari Riwayat)
  final bool dariPembayaran;

  const InvoiceRentalPage({
    super.key,
    required this.transaksi,
    this.dariPembayaran = false,
  });

  // Data yang tidak tercatat (misalnya data lama hasil impor) ditampilkan '-'
  String isi(String key) {
    final String nilai = transaksi[key] ?? '';
    return nilai.isEmpty ? '-' : nilai;
  }

  @override
  Widget build(BuildContext context) {
    final bool dataImpor = transaksi['sumber'] == 'impor';
    final String harga = transaksi['harga'] ?? '';
    // Status dihitung ulang dari tanggal yang tersimpan setiap kali invoice dibuka
    final String status = statusRental(transaksi, DateTime.now());
    final int sisa = sisaHariRental(transaksi, DateTime.now());
    return Scaffold(
      backgroundColor: Colors.white,

      //Ini bagian AppBar
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        centerTitle: true,
        title: const Text(
          'Invoice Rental',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),

      //Ini bagian Isi Invoice
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            border: Border.all(
              color: Colors.black12,
            ),
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 3,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //Ini bagian Header Invoice
              Row(
                children: [
                  Image.asset(
                    'images/assets/logo.png',
                    width: 48,
                    height: 48,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.menu_book,
                        size: 48,
                        color: Colors.blue,
                      );
                    },
                  ),

                  const SizedBox(width: 6),

                  const Text(
                    'Libra',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xff17005c),
                    ),
                  ),

                  const Spacer(),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'INVOICE',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xff3164ff),
                        ),
                      ),
                      // ID data impor bisa panjang, jadi lebarnya dibatasi agar turun ke baris baru
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 150),
                        child: Text(
                          '#${transaksi['idTransaksi']}',
                          textAlign: TextAlign.end,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        formatTanggal(transaksi['tanggal'] ?? ''),
                        style: const TextStyle(
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const Divider(),

              //Ini bagian Informasi Buku
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: coverBuku(transaksi['gambar'] ?? '', 72, 105),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          transaksi['judul'] ?? '',
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 3),

                        Text(
                          transaksi['penulis'] ?? '',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          (transaksi['subjek'] ?? '').isEmpty
                              ? 'Genre tidak tersedia'
                              : transaksi['subjek']!,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              //Ini bagian Informasi Penyewa
              const Text(
                'Informasi Penyewa',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff3164ff),
                ),
              ),

              const SizedBox(height: 8),

              _RentalRow(
                title: 'Nama Lengkap',
                value: isi('nama'),
              ),

              _RentalRow(
                title: 'Email',
                value: isi('email'),
                underline: true,
              ),

              _RentalRow(
                title: 'Nomor Telepon',
                value: isi('telepon'),
              ),

              _RentalRow(
                title: 'Akses Buku',
                value: isi('akses'),
              ),

              const Divider(),

              //Ini bagian Detail Rental
              const Text(
                'Detail Rental',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff3164ff),
                ),
              ),

              const SizedBox(height: 8),

              _RentalRow(
                title: 'Durasi Rental',
                value: '${transaksi['durasi']} Hari',
                boldValue: true,
              ),

              _RentalRow(
                title: 'Tanggal Mulai',
                value: formatTanggal(transaksi['tanggalMulai'] ?? ''),
                boldValue: true,
              ),

              _RentalRow(
                title: 'Tanggal Berakhir',
                value: formatTanggal(transaksi['tanggalBerakhir'] ?? ''),
                boldValue: true,
              ),

              _RentalRow(
                title: 'Status Rental',
                value: status == 'Selesai' ? status : '$status ($sisa hari lagi)',
                boldValue: true,
              ),

              const Divider(),

              //Ini bagian Total Pembayaran
              Row(
                children: [
                  const Text(
                    'Total Pembayaran',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const Spacer(),

                  Text(
                    // Harga data lama tidak diketahui, jadi tidak dikarang
                    harga.isEmpty ? 'Tidak tercatat' : formatRupiah(int.parse(harga)),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xff3164ff),
                    ),
                  ),
                ],
              ),

              if (harga.isNotEmpty)
                Text(
                  'Harga simulasi aplikasi (${isi('kategoriHarga')})',
                  style: const TextStyle(
                    fontSize: 9,
                    color: Colors.grey,
                  ),
                ),

              const SizedBox(height: 10),

              _RentalRow(
                title: 'Metode Pembayaran',
                value: isi('metode'),
              ),

              _RentalRow(
                title: 'Status Pembayaran',
                value: isi('status'),
                status: true,
              ),

              const SizedBox(height: 10),

              //Ini bagian Pesan Berhasil
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xffe7efff),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xff3164ff),
                      ),
                      child: const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),

                    const SizedBox(width: 8),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Terima Kasih!',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            'Rental buku telah berhasil.',
                            style: TextStyle(
                              fontSize: 10,
                            ),
                          ),
                          const Text(
                            'Selama masa rental, buku ada di menu Koleksi > Rental Aktif.',
                            style: TextStyle(
                              fontSize: 10,
                            ),
                          ),
                          if (dataImpor)
                            const Text(
                              'Data lama (impor): harga, metode, dan data penyewa tidak tercatat.',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Setelah pembayaran, pengguna bisa lanjut ke Riwayat.
              // Jika dibuka dari Riwayat, cukup tombol back.
              if (dariPembayaran) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RiwayatRentalPage(),
                        ),
                      );
                    },
                    child: const Text('Lihat Riwayat Rental'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

//Ini bagian Baris Informasi Rental
class _RentalRow extends StatelessWidget {
  final String title;
  final String value;
  final bool underline;
  final bool status;
  final bool boldValue;

  const _RentalRow({
    required this.title,
    required this.value,
    this.underline = false,
    this.status = false,
    this.boldValue = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 10,
            ),
          ),

          const SizedBox(width: 16),

          if (status) ...[
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 3,
              ),
              decoration: BoxDecoration(
                color: const Color(0xffc8ffbf),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 9,
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ] else
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: boldValue
                      ? FontWeight.bold
                      : FontWeight.normal,
                  decoration: underline
                      ? TextDecoration.underline
                      : TextDecoration.none,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
