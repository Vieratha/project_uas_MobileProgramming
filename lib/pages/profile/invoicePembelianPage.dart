import 'package:flutter/material.dart';
import '../../services/transaksi_service.dart';
import 'invoice_tampilan.dart';
import 'riwayatPembelianPage.dart';

class InvoicePembelianPage extends StatelessWidget {
  final Map<String, String> transaksi;
  final bool dariPembayaran;

  const InvoicePembelianPage({
    super.key,
    required this.transaksi,
    this.dariPembayaran = false,
  });

  @override
  Widget build(BuildContext context) {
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
