import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../models/book.dart';
import '../../services/book_service.dart';
import '../../utils/ukuran_buku.dart';
import '../../data/buku_lokal.dart';
import '../home/homePage.dart';
import '../collection/collectionPage.dart';
import '../profile/profilePage.dart';
import 'cari_buku_online_page.dart';
import '../detail/detail_buku_page.dart';

class ExplorationPage extends StatefulWidget {
  const ExplorationPage({super.key});

  @override
  State<ExplorationPage> createState() => _ExplorationPageState();
}

class _ExplorationPageState extends State<ExplorationPage> {
  final TextEditingController searchController =
  TextEditingController();
  bool searchAktif = false;
  final List<Map<String, String>> daftarBuku = ambilBuku([
    'bumi',
    'laskar-pelangi',
    'negeri-5-menara',
    'atomic-habits',
    'psychology-of-money',
    'injustice-2',
  ]);

  @override
  void dispose() {
    jedaKetik?.cancel();
    searchController.dispose();
    super.dispose();
  }

  void mulaiSearch() {
    setState(() {
      searchAktif = true;
    });
  }

  void tutupSearch() {
    jedaKetik?.cancel();
    setState(() {
      searchAktif = false;
      searchController.clear();
    });
  }

  String kategoriAktif = 'Semua';

  final List<String> daftarKategori = [
    'Semua',
    'Fiksi',
    'Komik',
    'Pengembangan Diri',
    'Keuangan',
  ];

  final BookService bookService = BookService();

  final Map<String, String> queryKategori = {
    'Semua': 'subject:bestsellers',
    'Fiksi': 'subject:"literary fiction"',
    'Komik': 'subject:comics',
    'Pengembangan Diri': 'subject:"self-help"',
    'Keuangan': 'subject:"personal finance"',
  };

  late Future<List<Book>> bukuApi;
  Future<List<Book>>? hasilCariApi;

  Timer? jedaKetik;

  @override
  void initState() {
    super.initState();
    muatKategori();
  }

  void muatKategori() {
    bukuApi = bookService.cariBuku(queryKategori[kategoriAktif]!);
  }

  void cariOnline(String keyword) {
    if (!mounted) return;
    setState(() {
      hasilCariApi = keyword.trim().isEmpty
          ? null
          : bookService.cariBuku(keyword.trim());
    });
  }

  //Ini bagian mengubah buku dari API agar bentuknya sama dengan buku dari local
  Map<String, String> bukuKeMap(Book buku) {
    return {...buku.keMap(), 'kategori': 'Open Library'};
  }

  //Ini bagian untuk mengambil buku sesuai kategori
  List<Map<String, String>> bukuSesuaiKategori() {
    if (kategoriAktif == 'Semua') {
      return daftarBuku;
    }

    return daftarBuku.where((buku) {
      return buku['kategori'] == kategoriAktif;
    }).toList();
  }

  //Ini bagian untuk mencari buku berdasarkan judul, penulis, atau kategori
  List<Map<String, String>> hasilPencarian() {
    String keyword = searchController.text.toLowerCase();
    if (keyword.isEmpty) {
      return [];
    }

    return daftarBuku.where((buku) {
      String judul = buku['judul']!.toLowerCase();
      String penulis = buku['penulis']!.toLowerCase();
      String kategori = buku['kategori']!.toLowerCase();

      return judul.contains(keyword) ||
          penulis.contains(keyword) ||
          kategori.contains(keyword);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 600;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                20,
                20,
                20,
                10,
              ),
              child: Row(
                children: [
                  InkWell(
                    onTap: () {
                      if (searchAktif) {
                        tutupSearch();
                      } else {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const HomePage(),
                          ),
                        );
                      }
                    },
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                    hoverColor: Colors.transparent,
                    child: const Padding(
                      padding: EdgeInsets.all(3),
                      child: Icon(
                        Icons.arrow_back,
                        size: 25,
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xffF1F1F1),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.search,
                            color: Colors.grey,
                            size: 23,
                          ),

                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: searchController,
                              autofocus: searchAktif,
                              readOnly: !searchAktif,
                              mouseCursor:
                              SystemMouseCursors.text,
                              onTap: mulaiSearch,
                              onChanged: (value) {
                                setState(() {
                                  hasilCariApi = null;
                                });
                                jedaKetik?.cancel();
                                jedaKetik = Timer(
                                  const Duration(milliseconds: 600),
                                  () => cariOnline(value),
                                );
                              },
                              decoration: const InputDecoration(
                                hintText: 'Cari buku...',
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),

                          if (searchAktif &&
                              searchController.text.isNotEmpty)
                            InkWell(
                              onTap: () {
                                jedaKetik?.cancel();
                                searchController.clear();
                                setState(() {});
                              },
                              splashColor: Colors.transparent,
                              highlightColor:
                              Colors.transparent,
                              hoverColor:
                              Colors.transparent,
                              child: const Padding(
                                padding: EdgeInsets.all(3),
                                child: Icon(
                                  Icons.close,
                                  color: Colors.grey,
                                  size: 20,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: searchAktif
                  ? tampilanSearch()
                  : tampilanEksplorasi(),
            ),
          ],
        ),
      ),
      bottomNavigationBar:
      _buildBottomNavigation(isMobile),
    );
  }

  //Ini bagian tampilan utama Eksplorasi
  Widget tampilanEksplorasi() {
    return FutureBuilder<List<Book>>(
      future: bukuApi,
      builder: (context, snapshot) {
        final bool memuat =
            snapshot.connectionState == ConnectionState.waiting;
        final bool gagal = snapshot.hasError && !memuat;

        final List<Map<String, String>> bukuKategori = gagal
            ? bukuSesuaiKategori()
            : (snapshot.data ?? []).map(bukuKeMap).toList();

        return isiEksplorasi(bukuKategori, memuat, gagal);
      },
    );
  }

  Widget isiEksplorasi(
      List<Map<String, String>> bukuKategori, bool memuat, bool gagal) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        20,
        10,
        20,
        20,
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          const Text(
            'Mungkin Anda Suka',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),
          if (gagal)
            pesanCadangan(() {
              setState(() {
                muatKategori();
              });
            }),
          if (memuat)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (bukuKategori.isEmpty)
            kategoriKosong()
          else
            SizedBox(
              height: lebarKartu() / rasioCover + 75,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: bukuKategori.length,
                itemBuilder: (context, index) {
                  return kartuBuku(
                    bukuKategori[index],
                  );
                },
              ),
            ),

          const SizedBox(height: 30),
          const Text(
            'Kategori',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (String kategori in daftarKategori)
                kategoriButton(kategori),
            ],
          ),

          const SizedBox(height: 30),
          const Text(
            'Buku Pilihan',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),
          //Buku Pilihan menampilkan maksimal 3 buku dari kategori yang dipilih
          if (memuat)
            const SizedBox()
          else if (bukuKategori.isEmpty)
            kategoriKosong()
          else
            for (Map<String, String> buku in bukuKategori.take(3))
              bukuListTile(buku),
        ],
      ),
    );
  }

  //Ini bagian tampilan saat pencarian aktif
  Widget tampilanSearch() {
    String keyword = searchController.text;
    if (keyword.isEmpty) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          20,
          20,
          20,
          20,
        ),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            const Text(
              'Pencarian Populer',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),
            pencarianPopuler('Tere Liye'),
            pencarianPopuler('Fiksi'),
            pencarianPopuler('Tom Taylor'),
            pencarianPopuler('Romansa'),

            const SizedBox(height: 30),
            const Text(
              'Mungkin Anda Suka',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),
            bukuListTile(daftarBuku[0]),
            bukuListTile(daftarBuku[1]),
            bukuListTile(daftarBuku[2]),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20,
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Text(
            'Hasil pencarian untuk "$keyword"',
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          //Tombol cari di Open Library disembunyikan, ubah visible menjadi true untuk menampilkan
          Visibility(
            visible: false,
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Card(
                color: const Color(0xffE8EEFF),
                elevation: 0,
                child: ListTile(
                  leading: const Icon(
                    Icons.travel_explore,
                    color: Color(0xff3164ff),
                  ),
                  title: Text('Cari "$keyword" di Open Library'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            CariBukuOnlinePage(keywordAwal: keyword),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),
          FutureBuilder<List<Book>>(
            future: hasilCariApi,
            builder: (context, snapshot) {
              if (hasilCariApi == null ||
                  snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.only(top: 50),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              List<Map<String, String>> hasil;
              if (snapshot.hasError) {
                hasil = hasilPencarian();
              } else {
                hasil = snapshot.data!.map(bukuKeMap).toList();
              }

              return Column(
                children: [
                  if (snapshot.hasError)
                    pesanCadangan(
                      () => cariOnline(searchController.text),
                    ),
                  if (hasil.isEmpty) bukuTidakDitemukan(),
                  for (Map<String, String> buku in hasil)
                    bukuListTile(buku),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  //Ini bagian saat buku tidak ditemukan
  Widget bukuTidakDitemukan() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.only(top: 50),
        child: Column(
          children: [
            Icon(
              Icons.search_off,
              size: 60,
              color: Colors.grey,
            ),

            SizedBox(height: 15),
            Text(
              'Buku tidak ditemukan',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  //Pesan saat Open Library gagal, agar pengguna tahu buku yang tampil adalah data lokal
  Widget pesanCadangan(VoidCallback cobaLagi) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xffFFF4E5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_off, color: Colors.orange),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Koneksi bermasalah. Menampilkan koleksi bawaan Libra.',
              style: TextStyle(fontSize: 13),
            ),
          ),
          TextButton(
            onPressed: cobaLagi,
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }

  Widget gambarBuku(String gambar, double lebar, double tinggi) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: coverBuku(gambar, lebar, tinggi),
    );
  }

  double lebarKartu() {
    final double screenWidth = MediaQuery.of(context).size.width;
    return min((screenWidth - 70) / 3, lebarMaksCover);
  }

  Widget kartuBuku(
      Map<String, String> buku) {
    return InkWell(
      onTap: () => bukaDetailBuku(context, buku),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: lebarKartu(),
        margin: const EdgeInsets.only(
          right: 15,
        ),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            gambarBuku(
              buku['gambar']!,
              lebarKartu(),
              lebarKartu() / rasioCover,
            ),

            const SizedBox(height: 10),
            Text(
              buku['judul']!,
              maxLines: 1,
              overflow:
              TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 4),
            Text(
              buku['penulis']!,
              maxLines: 1,
              overflow:
              TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 5),
            Text(
              buku['kategori']!,
              maxLines: 1,
              overflow:
              TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  //Ini bagian Pencarian Populer
  Widget pencarianPopuler(String teks) {
    return InkWell(
      onTap: () {
        jedaKetik?.cancel();
        searchController.text = teks;
        cariOnline(teks);
      },
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 15,
        ),
        child: Row(
          children: [
            const Icon(
              Icons.search,
              color: Colors.grey,
            ),

            const SizedBox(width: 15),
            Text(
              teks,
              style: const TextStyle(
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  //Ini bagian daftar Buku Pilihan
  Widget bukuListTile(
      Map<String, String> buku) {
    return InkWell(
      onTap: () => bukaDetailBuku(context, buku),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.only(
          bottom: 15,
        ),
        child: Row(
          children: [
            gambarBuku(
              buku['gambar']!,
              72,
              72 / rasioCover,
            ),

            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    buku['judul']!,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),
                  Text(
                    buku['penulis']!,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),

                  const SizedBox(height: 5),
                  Text(
                    buku['kategori']!,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  //Ini bagian tombol Kategori
  Widget kategoriButton(String nama) {
    final bool aktif = kategoriAktif == nama;

    return InkWell(
      onTap: () {
        if (kategoriAktif == nama) return;
        setState(() {
          kategoriAktif = nama;
          muatKategori();
        });
      },
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: aktif
              ? const Color(0xff3164ff)
              : const Color(0xffF1F1F1),
          borderRadius:
          BorderRadius.circular(20),
        ),
        child: Text(
          nama,
          style: TextStyle(
            fontSize: 14,
            color: aktif ? Colors.white : Colors.black,
            fontWeight: aktif ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  //Ini bagian pesan saat kategori belum memiliki buku
  Widget kategoriKosong() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 20),
      child: Row(
        children: [
          Icon(Icons.menu_book_outlined, color: Colors.grey),
          SizedBox(width: 10),
          Text(
            'Belum ada buku di kategori ini',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation(
      bool isMobile) {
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
          mainAxisAlignment:
          MainAxisAlignment.spaceAround,
          children: [
            _BottomMenu(
              icon:
              'images/assets/home_btn.png',
              label: 'Beranda',
              selected: false,
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                    const HomePage(),
                  ),
                );
              },
            ),

            _BottomMenu(
              icon:
              'images/assets/search_btn_blue.png',
              label: 'Eksplorasi',
              selected: true,
              onTap: () {},
            ),

            _BottomMenu(
              icon:
              'images/assets/book_btn.png',
              label: 'Koleksi',
              selected: false,
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const KoleksiPage(),
                  ),
                );
              },
            ),

            _BottomMenu(
              icon:
              'images/assets/profile_btn.png',
              label: 'Profil',
              selected: false,
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProfilePage(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomMenu extends StatelessWidget {
  final String icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _BottomMenu({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      child: SizedBox(
        width: 85,
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [
            Image.asset(
              icon,
              width: 27,
              height: 27,
            ),

            const SizedBox(height: 2),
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