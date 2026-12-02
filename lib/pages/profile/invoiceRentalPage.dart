import 'package:flutter/material.dart';
import '../../services/transaksi_service.dart';
import 'invoice_tampilan.dart';
import 'riwayatRentalPage.dart';

class InvoiceRentalPage extends StatelessWidget {
  final Map<String, String> transaksi;
  final bool dariPembayaran;

  const InvoiceRentalPage({
    super.key,
    required this.transaksi,
    this.dariPembayaran = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool tanpaNomor = transaksi['sumber'] == 'impor';
    final String harga = transaksi['harga'] ?? '';
    final String tanggal = formatTanggal(transaksi['tanggal'] ?? '');
    final String mulai = formatTanggal(transaksi['tanggalMulai'] ?? '');
    final String status = statusRental(transaksi, DateTime.now());
    final int sisa = sisaHariRental(transaksi, DateTime.now());
    final Color warnaStatus = status == 'Aktif'
        ? Colors.green
        : status == 'Akan Dimulai'
            ? Colors.orange
            : Colors.grey;

    // Keterangan sesuai status, agar rental yang belum dimulai tidak terlihat gagal
    String catatan;
    if (status == 'Akan Dimulai') {
      catatan = 'Rental akan dimulai pada $mulai. Buku akan muncul di '
          'Koleksi > Rental Aktif mulai tanggal tersebut.';
    } else if (status == 'Aktif') {
      catatan = 'Buku dapat dibaca melalui Koleksi > Rental Aktif '
          'selama $sisa hari lagi.';
    } else {
      catatan = 'Masa rental buku ini sudah berakhir.';
    }

    return halamanInvoice(
      context: context,
      judul: 'Invoice Rental',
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
          judul: 'Informasi Penyewa',
          ikon: Icons.person_outline,
          isi: [
            barisInvoice('Nama', nilaiAtauTidakTercatat(transaksi['nama'])),
            barisInvoice('Email', nilaiAtauTidakTercatat(transaksi['email'])),
            barisInvoice('Nomor Telepon', nilaiAtauTidakTercatat(transaksi['telepon'])),
          ],
        ),

        kartuInvoice(
          judul: 'Rincian Rental',
          ikon: Icons.event_note_outlined,
          isi: [
            barisInvoice(
              'Status Rental',
              '',
              nilaiKhusus: labelStatus(
                status == 'Aktif' ? 'Aktif · $sisa hari lagi' : status,
                warnaStatus,
              ),
            ),
            barisInvoice('Durasi', '${transaksi['durasi']} Hari'),
            barisInvoice('Tanggal Mulai', mulai),
            barisInvoice(
              'Tanggal Berakhir',
              formatTanggal(transaksi['tanggalBerakhir'] ?? ''),
            ),
            barisInvoice('Akses', nilaiAtauTidakTercatat(transaksi['akses'])),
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

        catatanInvoice(Icons.info_outline, catatan),

        if (dariPembayaran)
          tombolRiwayat(
            context,
            'Lihat Riwayat Rental',
            const RiwayatRentalPage(),
          ),
      ],
    );
  }
}
