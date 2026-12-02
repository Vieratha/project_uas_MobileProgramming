import 'package:flutter/material.dart';
import '../exploration/cari_buku_online_page.dart';

// Bagian-bagian tampilan yang dipakai bersama oleh Invoice Pembelian dan Invoice Rental,
// supaya kedua invoice memiliki desain yang sama.

const Color biruLibra = Color(0xff3164ff);
const Color unguLibra = Color(0xff6a4cff);

// Data yang tidak ada di transaksi (misalnya transaksi lama) ditampilkan netral
String nilaiAtauTidakTercatat(String? nilai) {
  return (nilai ?? '').isEmpty ? 'Tidak tercatat' : nilai!;
}

// Kerangka halaman invoice: latar abu-abu muda dan lebar isi dibatasi agar rapi di desktop
Widget halamanInvoice({
  required BuildContext context,
  required String judul,
  required List<Widget> isi,
}) {
  return Scaffold(
    backgroundColor: const Color(0xfff4f6fb),
    appBar: AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      foregroundColor: Colors.black,
      centerTitle: true,
      title: Text(
        judul,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
      ),
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 30),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: isi,
          ),
        ),
      ),
    ),
  );
}

// Kepala invoice berwarna biru-ungu: logo Libra, status, nomor, dan tanggal invoice
Widget kepalaInvoice({
  required String nomor,
  required String tanggal,
  required String status,
}) {
  return Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      gradient: const LinearGradient(
        colors: [biruLibra, unguLibra],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Image.asset(
                'images/assets/logo.png',
                width: 28,
                height: 28,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.menu_book, size: 28, color: biruLibra),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Libra',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle, size: 14, color: Colors.green),
                  const SizedBox(width: 4),
                  Text(
                    status,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const Text(
          'NOMOR INVOICE',
          style: TextStyle(
            fontSize: 11,
            letterSpacing: 1,
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          nomor,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          tanggal,
          style: const TextStyle(fontSize: 13, color: Colors.white),
        ),
      ],
    ),
  );
}

// Kartu putih dengan judul bagian, dipakai untuk setiap kelompok informasi
Widget kartuInvoice({
  required String judul,
  required IconData ikon,
  required List<Widget> isi,
}) {
  return Container(
    margin: const EdgeInsets.only(top: 14),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      boxShadow: const [
        BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 2)),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(ikon, size: 18, color: biruLibra),
            const SizedBox(width: 8),
            Text(
              judul,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xff17005c),
              ),
            ),
          ],
        ),
        const Divider(height: 22),
        ...isi,
      ],
    ),
  );
}

// Kartu buku: cover, judul, penulis, dan genre
Widget kartuBukuInvoice(Map<String, String> transaksi) {
  final String genre = transaksi['subjek'] ?? '';
  return Container(
    margin: const EdgeInsets.only(top: 14),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      boxShadow: const [
        BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 2)),
      ],
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: coverBuku(transaksi['gambar'] ?? '', 76, 108),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                transaksi['judul'] ?? '',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                transaksi['penulis'] ?? '',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, color: Colors.black54),
              ),
              if (genre.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xffeef1ff),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    genre,
                    style: const TextStyle(fontSize: 11, color: biruLibra),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

// Satu baris informasi: label di kiri, nilai di kanan (nilai panjang turun ke baris baru)
Widget barisInvoice(String label, String nilai, {Widget? nilaiKhusus}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 130,
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, color: Colors.black54),
          ),
        ),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: nilaiKhusus ??
                Text(
                  nilai,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: nilai == 'Tidak tercatat' ? Colors.grey : Colors.black87,
                  ),
                ),
          ),
        ),
      ],
    ),
  );
}

// Label berwarna kecil, contoh: status rental Aktif / Akan Dimulai / Selesai
Widget labelStatus(String teks, Color warna) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: warna.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      teks,
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: warna),
    ),
  );
}

// Kotak total pembayaran yang menonjol di bagian bawah
Widget kotakTotal(String total) {
  final bool tidakTercatat = total == 'Tidak tercatat';
  return Container(
    margin: const EdgeInsets.only(top: 14),
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    decoration: BoxDecoration(
      color: const Color(0xffeef1ff),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xffd5dcff)),
    ),
    child: Row(
      children: [
        const Expanded(
          child: Text(
            'Total Pembayaran',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xff17005c),
            ),
          ),
        ),
        Text(
          total,
          style: TextStyle(
            fontSize: tidakTercatat ? 15 : 22,
            fontWeight: FontWeight.bold,
            color: tidakTercatat ? Colors.grey : biruLibra,
          ),
        ),
      ],
    ),
  );
}

// Kotak keterangan kecil di bawah invoice
Widget catatanInvoice(IconData ikon, String teks) {
  return Container(
    margin: const EdgeInsets.only(top: 14),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(ikon, size: 20, color: biruLibra),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            teks,
            style: const TextStyle(fontSize: 13, height: 1.4, color: Colors.black87),
          ),
        ),
      ],
    ),
  );
}

// Tombol ke halaman Riwayat, hanya dipakai jika invoice dibuka setelah pembayaran
Widget tombolRiwayat(BuildContext context, String label, Widget halamanRiwayat) {
  return Padding(
    padding: const EdgeInsets.only(top: 20),
    child: SizedBox(
      height: 48,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => halamanRiwayat),
          );
        },
        icon: const Icon(Icons.receipt_long, size: 20),
        label: Text(
          label,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: biruLibra,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    ),
  );
}
