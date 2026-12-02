import 'package:flutter/material.dart';
import '../../services/transaksi_service.dart';
import 'daftar_buku_transaksi.dart';
import 'collectionPage.dart';
import '../home/homePage.dart';
import '../exploration/explorationPage.dart';
import '../profile/profilePage.dart';

class KoleksiRentalPage extends StatelessWidget {
  const KoleksiRentalPage({super.key});

  @override
  Widget build(BuildContext context) {
    //Ini bagian untuk menentukan ukuran layar
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 600;

    //Ini bagian untuk menentukan padding halaman
    final double horizontalPadding = isMobile ? 10 : 24;

    //Ini bagian untuk menentukan lebar maksimum isi halaman
    final double contentWidth =
    screenWidth > 1100
        ? 1100
        : screenWidth - (horizontalPadding * 2);

    //Ini bagian untuk menentukan jarak antar buku
    final double bookSpacing = isMobile ? 7 : 14;

    return Scaffold(
      backgroundColor: Colors.white,

      //Ini bagian Isi Halaman
      body: SafeArea(
        child: Column(
          children: [
            //Ini bagian Isi Buku Rental
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    15,
                    horizontalPadding,
                    20,
                  ),
                  child: Center(
                    child: SizedBox(
                      width: contentWidth,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          //Ini bagian Tombol Kembali
                          MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: GestureDetector(
                              onTap: () {
                                Navigator.pop(context);
                              },
                              child: const Icon(
                                Icons.arrow_back,
                                size: 25,
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          //Ini bagian Judul Buku Rental
                          const Text(
                            'Buku Rental',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 14),

                          //Ini bagian Daftar Buku Rental yang sedang berjalan
                          DaftarBukuTransaksi(
                            daftar: TransaksiService().getRentalAktif(),
                            jarak: bookSpacing,
                            rental: true,
                            pesanKosong: 'Kamu belum memiliki rental aktif.',
                          ),

                          //Ini bagian Rental yang tanggal mulainya belum tiba (hanya tampil jika ada)
                          FutureBuilder<List<Map<String, String>>>(
                            future: TransaksiService().getRentalTerjadwal(),
                            builder: (context, snapshot) {
                              final List<Map<String, String>> terjadwal =
                                  snapshot.data ?? [];
                              if (terjadwal.isEmpty) {
                                return const SizedBox();
                              }
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 10),
                                  const Text(
                                    'Akan Dimulai',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Text(
                                    'Rental sudah dibayar dan akan aktif pada tanggal mulai.',
                                    style: TextStyle(fontSize: 12, color: Colors.grey),
                                  ),
                                  const SizedBox(height: 12),
                                  DaftarBukuTransaksi(
                                    daftar: Future.value(terjadwal),
                                    jarak: bookSpacing,
                                    rental: true,
                                    pesanKosong: '',
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            //Ini bagian Navbar bawah
            _buildBottomNavigation(isMobile),
          ],
        ),
      ),
    );
  }

  //Ini bagian Navbar bawah
  Widget _buildBottomNavigation(bool isMobile) {
    return Container(
      width: double.infinity,
      height: isMobile ? 68 : 76,
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 5,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            //Ini bagian Beranda
            _BottomMenu(
              icon: 'images/assets/home_btn.png',
              label: 'Beranda',
              halaman: const HomePage(),
              selected: false,
            ),

            //Ini bagian Eksplorasi
            _BottomMenu(
              icon: 'images/assets/search_btn.png',
              label: 'Eksplorasi',
              halaman: const ExplorationPage(),
              selected: false,
            ),

            //Ini bagian Koleksi
            _BottomMenu(
              icon: 'images/assets/book_btn_blue.png',
              label: 'Koleksi',
              halaman: const KoleksiPage(),
              selected: true,
            ),

            //Ini bagian Profil
            _BottomMenu(
              icon: 'images/assets/profile_btn.png',
              label: 'Profil',
              halaman: const ProfilePage(),
              selected: false,
            ),
          ],
        ),
      ),
    );
  }
}


//Ini bagian Item Navbar
class _BottomMenu extends StatelessWidget {
  final String icon;
  final String label;
  final bool selected;
  // Halaman utama yang dibuka saat menu ditekan
  final Widget halaman;

  const _BottomMenu({
    required this.icon,
    required this.label,
    required this.selected,
    required this.halaman,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      // Riwayat halaman dihapus agar tombol Back tidak kembali ke halaman lama
      onTap: () {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => halaman),
          (route) => false,
        );
      },
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      child: SizedBox(
        width: 85,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            //Ini bagian Icon Navbar
            Image.asset(
              icon,
              width: 27,
              height: 27,
            ),

            const SizedBox(height: 2),

            //Ini bagian Label Navbar
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected
                    ? FontWeight.bold
                    : FontWeight.normal,
                color: selected
                    ? const Color(0xff005dff)
                    : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}