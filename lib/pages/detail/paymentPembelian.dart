import 'package:flutter/material.dart';
import '../../models/book.dart';
import '../../services/akun_service.dart';
import '../../services/transaksi_service.dart';
import '../exploration/cari_buku_online_page.dart';
import '../profile/invoicePembelianPage.dart';

// Halaman pembayaran dari UTS, sekarang dipakai untuk semua buku.
// Data buku dan harga diambil dari buku yang dipilih di Detail Buku.
class PembayaranPembelianPage extends StatefulWidget {
  final Book buku;

  const PembayaranPembelianPage({super.key, required this.buku});

  @override
  State<PembayaranPembelianPage> createState() =>
      _PembayaranPembelianPageState();
}

class _PembayaranPembelianPageState
    extends State<PembayaranPembelianPage> {

  String aksesBuku = 'online';

  String? metodePembayaran;

  // Controller agar isi form bisa dibaca saat pembayaran
  final TextEditingController namaController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController teleponController = TextEditingController();
  final TextEditingController alamatController = TextEditingController();

  bool sedangMenyimpan = false;

  // 'online' = E-Book, 'offline' = Buku Fisik (nilai radio dari UTS)
  String get namaAkses => aksesBuku == 'online' ? 'E-Book' : 'Buku Fisik';

  // Harga berubah sesuai akses yang dipilih, lalu disimpan apa adanya di transaksi
  int get harga => hargaBeli(widget.buku.subjek, namaAkses);

  @override
  void initState() {
    super.initState();
    isiDataAkun();
  }

  // Form diisi otomatis dari data akun, pengguna tetap bisa mengubahnya
  Future<void> isiDataAkun() async {
    final AkunService akun = AkunService();
    final String nama = await akun.getNama();
    final String email = await akun.getEmail();
    final String telepon = await akun.getNomorHandphone();
    if (!mounted) return;
    setState(() {
      namaController.text = nama;
      emailController.text = email;
      teleponController.text = telepon;
    });
  }

  @override
  void dispose() {
    namaController.dispose();
    emailController.dispose();
    teleponController.dispose();
    alamatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    //Ini bagian untuk menentukan ukuran layar
    final double screenWidth =
        MediaQuery.of(context).size.width;

    final bool isMobile = screenWidth < 600;

    //Ini bagian untuk menentukan lebar halaman
    final double contentWidth =
    screenWidth > 950
        ? 950
        : screenWidth - 40;

    return Scaffold(
      backgroundColor: Colors.white,

      //Ini bagian AppBar
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,

        //Ini bagian Tombol Back
        leading: InkWell(
          onTap: () {
            Navigator.pop(context);
          },
          borderRadius: BorderRadius.circular(20),
          child: const Icon(
            Icons.arrow_back,
            color: Colors.black,
          ),
        ),

        //Ini bagian Judul AppBar
        title: const Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            Text(
              'Pembayaran Pembelian',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            Text(
              'Lengkapi data untuk melanjutkan',
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),

      //Ini bagian Isi Halaman
      body: SingleChildScrollView(
        child: Center(
          child: SizedBox(
            width: contentWidth,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                isMobile ? 20 : 30,
                10,
                isMobile ? 20 : 30,
                30,
              ),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [

                  //Ini bagian Informasi Buku
                  Row(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [

                      //Ini bagian Cover Buku
                      SizedBox(
                        width: isMobile ? 70 : 85,
                        height: isMobile ? 95 : 115,
                        child: ClipRRect(
                          borderRadius:
                          BorderRadius.circular(8),
                          child: coverBuku(
                            widget.buku.gambar,
                            double.infinity,
                            double.infinity,
                          ),
                        ),
                      ),

                      SizedBox(
                        width: isMobile ? 15 : 20,
                      ),

                      //Ini bagian Detail Buku
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [

                            Text(
                              widget.buku.judul,
                              style: TextStyle(
                                fontSize:
                                isMobile ? 18 : 21,
                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 5),

                            Text(
                              widget.buku.penulis,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.grey,
                              ),
                            ),

                            const SizedBox(height: 5),

                            Text(
                              widget.buku.tahun.isEmpty
                                  ? 'Tahun terbit tidak tersedia'
                                  : 'Terbit ${widget.buku.tahun}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),

                            const SizedBox(height: 8),

                            //Ini bagian Harga Buku
                            Text(
                              formatRupiah(harga),
                              style: const TextStyle(
                                fontSize: 16,
                                color: Color(0xff3164ff),
                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),

                            const Text(
                              'Harga simulasi aplikasi',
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

                  const SizedBox(height: 15),

                  const Divider(),

                  //Ini bagian Informasi Anda
                  const Text(
                    'Informasi Anda',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  //Ini bagian Input Nama
                  const Text(
                    'Nama Lengkap',
                    style: TextStyle(fontSize: 11),
                  ),

                  const SizedBox(height: 5),

                  TextField(
                    controller: namaController,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),

                  const SizedBox(height: 8),

                  //Ini bagian Input Email
                  const Text(
                    'Email',
                    style: TextStyle(fontSize: 11),
                  ),

                  const SizedBox(height: 5),

                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),

                  const SizedBox(height: 8),

                  //Ini bagian Input Nomor Telepon
                  const Text(
                    'Nomor Telepon',
                    style: TextStyle(fontSize: 11),
                  ),

                  const SizedBox(height: 5),

                  TextField(
                    controller: teleponController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),

                  const SizedBox(height: 8),

                  //Ini bagian Input Alamat
                  const Text(
                    'Alamat',
                    style: TextStyle(fontSize: 11),
                  ),

                  const SizedBox(height: 5),

                  TextField(
                    controller: alamatController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      isDense: true,
                      hintText:
                      'Wajib diisi untuk Buku Fisik',
                    ),
                  ),

                  const SizedBox(height: 15),

                  const Divider(),

                  //Ini bagian Informasi Buku
                  const Text(
                    'Informasi Buku',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  //Ini bagian Judul Buku
                  pilihanBuku(
                    'Judul Buku',
                    widget.buku.judul,
                  ),

                  const SizedBox(height: 8),

                  //Ini bagian Nama Penulis
                  pilihanBuku(
                    'Nama Penulis',
                    widget.buku.penulis,
                  ),

                  const SizedBox(height: 8),

                  //Ini bagian Kategori Buku
                  pilihanBuku(
                    'Kategori Buku',
                    widget.buku.subjek.isEmpty
                        ? 'Genre tidak tersedia'
                        : widget.buku.subjek,
                  ),

                  const SizedBox(height: 8),

                  pilihanBuku(
                    'Kategori Harga',
                    kategoriHarga(widget.buku.subjek),
                  ),

                  const SizedBox(height: 15),

                  const Divider(),

                  //Ini bagian Akses Buku
                  const Text(
                    'Akses Buku',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  //Ini bagian Pilihan Akses Buku
                  Row(
                    children: [

                      Radio<String>(
                        value: 'online',
                        groupValue: aksesBuku,
                        onChanged: (value) {
                          setState(() {
                            aksesBuku = value!;
                          });
                        },
                      ),

                      Text(
                        'E-Book (${formatRupiah(hargaBeli(widget.buku.subjek, 'E-Book'))})',
                        style: const TextStyle(
                          fontSize: 13,
                        ),
                      ),

                      const SizedBox(width: 12),

                      Radio<String>(
                        value: 'offline',
                        groupValue: aksesBuku,
                        onChanged: (value) {
                          setState(() {
                            aksesBuku = value!;
                          });
                        },
                      ),

                      // Flexible agar teks tidak overflow di layar kecil
                      Flexible(
                        child: Text(
                          'Buku Fisik (${formatRupiah(hargaBeli(widget.buku.subjek, 'Buku Fisik'))})',
                          style: const TextStyle(
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  const Divider(),

                  //Ini bagian Metode Pembayaran
                  const Text(
                    'Metode Pembayaran',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  //Ini bagian Pilihan QRIS
                  metodePembayaranItem(
                    'QRIS',
                    'Bayar menggunakan QRIS',
                  ),

                  const SizedBox(height: 8),

                  //Ini bagian Pilihan GoPay
                  metodePembayaranItem(
                    'GoPay',
                    'Bayar menggunakan GoPay',
                  ),

                  const SizedBox(height: 8),

                  //Ini bagian Pilihan Transfer Bank
                  metodePembayaranItem(
                    'Transfer Bank',
                    'BCA Virtual Account',
                  ),

                  const SizedBox(height: 8),

                  //Ini bagian Pilihan DANA
                  metodePembayaranItem(
                    'DANA',
                    'Bayar menggunakan DANA',
                  ),

                  const SizedBox(height: 15),

                  const Divider(),

                  //Ini bagian Ringkasan Pembayaran
                  Container(
                    padding:
                    const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color:
                        Colors.grey.shade300,
                      ),
                      borderRadius:
                      BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [

                        //Ini bagian Judul Ringkasan
                        const Text(
                          'Ringkasan Pembayaran',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 12),

                        //Ini bagian Harga Buku
                        Row(
                          mainAxisAlignment:
                          MainAxisAlignment
                              .spaceBetween,
                          children: [
                            Text(
                              'Harga Buku ($namaAkses)',
                              style: const TextStyle(
                                fontSize: 12,
                                color:
                                Colors.grey,
                              ),
                            ),
                            Text(
                              formatRupiah(harga),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        const Divider(),

                        const SizedBox(height: 4),

                        //Ini bagian Total Pembayaran
                        Row(
                          mainAxisAlignment:
                          MainAxisAlignment
                              .spaceBetween,
                          children: [
                            const Text(
                              'Total Pembayaran',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),
                            Text(
                              formatRupiah(harga),
                              style: const TextStyle(
                                fontSize: 17,
                                color:
                                Color(0xff3164ff),
                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 4),

                        const Text(
                          'Harga simulasi aplikasi, bukan pembayaran sungguhan.',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey,
                          ),
                        ),

                        const SizedBox(height: 14),

                        //Ini bagian Tombol Lanjut
                        SizedBox(
                          width: double.infinity,
                          height: 42,
                          child: InkWell(
                            // Dinonaktifkan selama menyimpan agar transaksi tidak tersimpan dua kali
                            onTap: sedangMenyimpan
                                ? null
                                : prosesPembayaran,
                            borderRadius:
                            BorderRadius.circular(7),
                            child: Container(
                              decoration:
                              BoxDecoration(
                                color:
                                const Color(
                                  0xff3164ff,
                                ),
                                borderRadius:
                                BorderRadius
                                    .circular(7),
                              ),
                              child: const Center(
                                child: Text(
                                  'Lanjut',
                                  style: TextStyle(
                                    color:
                                    Colors.white,
                                    fontWeight:
                                    FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Mengecek isi form, mengembalikan pesan kesalahan atau null jika sudah benar
  String? cekForm() {
    if (namaController.text.trim().isEmpty) {
      return 'Nama lengkap wajib diisi.';
    }
    final String email = emailController.text.trim();
    if (!email.contains('@') || !email.contains('.')) {
      return 'Masukkan email yang valid.';
    }
    if (teleponController.text.trim().isEmpty) {
      return 'Nomor telepon wajib diisi.';
    }
    // Alamat hanya dibutuhkan untuk pengiriman buku fisik
    if (aksesBuku == 'offline' && alamatController.text.trim().isEmpty) {
      return 'Alamat pengiriman wajib diisi untuk Buku Fisik.';
    }
    if (metodePembayaran == null) {
      return 'Silakan pilih metode pembayaran terlebih dahulu.';
    }
    return null;
  }

  // Dialog konfirmasi sebelum transaksi disimpan, true jika pengguna menekan Bayar
  Future<bool> konfirmasiPembayaran() async {
    final bool? setuju = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Konfirmasi Pembayaran'),
          content: Text(
            'Beli "${widget.buku.judul}" ($namaAkses).\n'
            'Total ${formatRupiah(harga)} dengan $metodePembayaran.\n\n'
            'Ini pembayaran simulasi.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Bayar'),
            ),
          ],
        );
      },
    );
    return setuju == true;
  }

  //Ini bagian Proses Pembayaran
  Future<void> prosesPembayaran() async {
    // Mencegah proses berjalan dua kali jika tombol ditekan berulang
    if (sedangMenyimpan) return;

    //Ini bagian Mengecek Form dan Metode Pembayaran
    final String? pesanSalah = cekForm();
    if (pesanSalah != null) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text(
              'Data Belum Lengkap',
            ),
            content: Text(
              pesanSalah,
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text(
                  'OK',
                ),
              ),
            ],
          );
        },
      );

      return;
    }

    // Tombol Lanjut dikunci selama dialog terbuka, dibuka lagi jika Batal
    setState(() {
      sedangMenyimpan = true;
    });
    if (!await konfirmasiPembayaran()) {
      setState(() {
        sedangMenyimpan = false;
      });
      return;
    }

    //Ini bagian Menyimpan Transaksi ke riwayat_transaksi
    final Map<String, String> transaksi = await TransaksiService().beli(
      buku: widget.buku,
      metode: metodePembayaran!,
      akses: namaAkses,
      nama: namaController.text.trim(),
      email: emailController.text.trim(),
      telepon: teleponController.text.trim(),
      alamat: aksesBuku == 'offline' ? alamatController.text.trim() : '',
    );
    if (!mounted) return;

    //Ini bagian Pop Up Pembayaran Berhasil
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              //Ini bagian Icon Berhasil
              Container(
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  color: const Color(0xffe7f8ed),
                  borderRadius:
                  BorderRadius.circular(50),
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 38,
                ),
              ),

              const SizedBox(height: 15),

              //Ini bagian Judul Berhasil
              const Text(
                'Pembayaran Berhasil',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 7),

              //Ini bagian Keterangan Berhasil
              Text(
                'Pembayaran ${widget.buku.judul} berhasil dilakukan menggunakan $metodePembayaran.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                  height: 1.4,
                ),
              ),
            ],
          ),
        );
      },
    );

    //Ini bagian Memindahkan ke Invoice Pembelian
    Future.delayed(
      const Duration(seconds: 2),
          () {
        if (!mounted) {
          return;
        }

        Navigator.pop(context);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                InvoicePembelianPage(
                  transaksi: transaksi,
                  dariPembayaran: true,
                ),
          ),
        );
      },
    );
  }

  //Ini bagian Pilihan Informasi Buku
  Widget pilihanBuku(
      String label,
      String isi,
      ) {
    return Row(
      children: [

        SizedBox(
          width: 100,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 11,
            ),
          ),
        ),

        Expanded(
          child: Container(
            height: 38,
            padding:
            const EdgeInsets.symmetric(
              horizontal: 10,
            ),
            decoration: BoxDecoration(
              border: Border.all(
                color: Colors.grey.shade300,
              ),
              borderRadius:
              BorderRadius.circular(6),
            ),
            child: Row(
              children: [

                Expanded(
                  child: Text(
                    isi,
                    style: const TextStyle(
                      fontSize: 11,
                    ),
                    overflow:
                    TextOverflow.ellipsis,
                  ),
                ),

                const Icon(
                  Icons.keyboard_arrow_down,
                  size: 18,
                  color: Colors.grey,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  //Ini bagian Item Metode Pembayaran
  Widget metodePembayaranItem(
      String nama,
      String keterangan,
      ) {
    final bool dipilih =
        metodePembayaran == nama;

    return InkWell(
      onTap: () {
        setState(() {
          metodePembayaran = nama;
        });
      },
      borderRadius:
      BorderRadius.circular(8),
      child: Container(
        width: double.infinity,
        padding:
        const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: dipilih
              ? const Color(0xfff1f5ff)
              : Colors.white,
          border: Border.all(
            color: dipilih
                ? const Color(0xff3164ff)
                : Colors.grey.shade300,
            width: dipilih ? 1.5 : 1,
          ),
          borderRadius:
          BorderRadius.circular(8),
        ),
        child: Row(
          children: [

            //Ini bagian Icon Pembayaran
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: dipilih
                    ? const Color(0xff3164ff)
                    : Colors.grey.shade100,
                borderRadius:
                BorderRadius.circular(7),
              ),
              child: Icon(
                Icons.account_balance_wallet,
                size: 19,
                color: dipilih
                    ? Colors.white
                    : Colors.grey,
              ),
            ),

            const SizedBox(width: 10),

            //Ini bagian Nama Metode
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [

                  Text(
                    nama,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 2),

                  Text(
                    keterangan,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

            //Ini bagian Tanda Pilihan
            Icon(
              dipilih
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              size: 20,
              color: dipilih
                  ? const Color(0xff3164ff)
                  : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}