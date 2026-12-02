import 'package:flutter/material.dart';
import '../../services/transaksi_service.dart';
import 'invoice_tampilan.dart';
import 'riwayatPembelianPage.dart';

// Invoice dibuat dari satu data transaksi di riwayat_transaksi (data yang sama dengan Riwayat)
class InvoicePembelianPage extends StatelessWidget {
  final Map<String, String> transaksi;
  // true jika invoice dibuka langsung setelah pembayaran (bukan dari Riwayat)
  final bool dariPembayaran;

  const InvoicePembelianPage({
    super.key,
    required this.transaksi,
    this.dariPembayaran = false,
  });

  @override
  Widget build(BuildContext context) {
    // Transaksi lama (dari versi aplikasi sebelumnya) tidak punya nomor, tanggal, harga, dan metode
    final bool tanpaNomor = transaksi['sumber'] == 'impor';
    final String harga = transaksi['harga'] ?? '';
    final String tanggal = formatTanggal(transaksi['tanggal'] ?? '');
    final String alamat = transaksi['alamat'] ?? '';

    return halamanInvoice(
      context: context,
      judul: 'Invoice Pembelian',
      isi: [
        kepalaInvoice(
          nomor: tanpaNomor
              ? 'Tidak tercatat'
              : '#${transaksi['idTransaksi']}',
          tanggal: tanggal.isEmpty ? 'Tanggal tidak tercatat' : tanggal,
          status: nilaiAtauTidakTercatat(transaksi['status']),
        ),

        kartuBukuInvoice(transaksi),

        kartuInvoice(
          judul: 'Informasi Pembeli',
          ikon: Icons.person_outline,
          isi: [
            barisInvoice('Nama', nilaiAtauTidakTercatat(transaksi['nama'])),
            barisInvoice('Email', nilaiAtauTidakTercatat(transaksi['email'])),
            barisInvoice('Nomor Telepon', nilaiAtauTidakTercatat(transaksi['telepon'])),
            // Alamat hanya ada untuk pembelian Buku Fisik
            if (alamat.isNotEmpty) barisInvoice('Alamat Pengiriman', alamat),
          ],
        ),

        kartuInvoice(
          judul: 'Rincian Pembelian',
          ikon: Icons.receipt_long_outlined,
          isi: [
            barisInvoice('Jenis Akses', nilaiAtauTidakTercatat(transaksi['akses'])),
            barisInvoice(
              'Tanggal Transaksi',
              tanggal.isEmpty ? 'Tidak tercatat' : tanggal,
            ),
            barisInvoice('Metode Pembayaran', nilaiAtauTidakTercatat(transaksi['metode'])),
            barisInvoice(
              'Status Pembayaran',
              '',
              nilaiKhusus: labelStatus(
                nilaiAtauTidakTercatat(transaksi['status']),
                Colors.green,
              ),
            ),
          ],
        ),

        // Harga transaksi lama tidak diketahui, jadi tidak dikarang
        kotakTotal(
          harga.isEmpty ? 'Tidak tercatat' : formatRupiah(int.parse(harga)),
        ),

        catatanInvoice(
          Icons.menu_book_outlined,
          'Terima kasih! Buku dapat diakses di menu Koleksi > Buku Dimiliki.',
        ),

        if (dariPembayaran)
          tombolRiwayat(
            context,
            'Lihat Riwayat Pembelian',
            const RiwayatPembelianPage(),
          ),
      ],
    );
  }
}
