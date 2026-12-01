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

class ExplorationPage extends StatefulWidget {
  const ExplorationPage({super.key});

  @override
  State<ExplorationPage> createState() => _ExplorationPageState();
}

class _ExplorationPageState extends State<ExplorationPage> {
  //Untuk mengetik pada search bar
  final TextEditingController searchController =
  TextEditingController();
  //Untuk mengetahui apakah search bar sedang aktif
  bool searchAktif = false;
  //Ini bagian daftar buku yang digunakan pada halaman eksplorasi
  //Data diambil dari sumber data lokal terpusat (lib/data/buku_lokal.dart)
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

  //Ini bagian untuk mengaktifkan search
  void mulaiSearch() {
    setState(() {
      searchAktif = true;
    });
  }

  //Ini bagian untuk menutup search
  void tutupSearch() {
    jedaKetik?.cancel();
    setState(() {
      searchAktif = false;
      searchController.clear();
    });
  }

  //Kategori yang sedang dipilih pada halaman eksplorasi
  String kategoriAktif = 'Semua';

  //Daftar pilihan kategori, hanya kategori yang benar-benar ada di daftarBuku
  final List<String> daftarKategori = [
    'Semua',
    'Fiksi',
    'Komik',
    'Pengembangan Diri',
    'Keuangan',
  ];

  final BookService bookService = BookService();

  //Query Open Library (Search API) untuk setiap kategori
  final Map<String, String> queryKategori = {
    'Semua': 'subject:bestsellers',
    'Fiksi': 'subject:"literary fiction"',
    'Komik': 'subject:comics',
    'Pengembangan Diri': 'subject:"self-help"',
    'Keuangan': 'subject:"personal finance"',
  };

  //Future disimpan di state agar request tidak diulang setiap build (PPT 11 slide 17)
  late Future<List<Book>> bukuApi;
  Future<List<Book>>? hasilCariApi;

  //Timer untuk menunggu pengguna selesai mengetik sebelum mengirim request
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

  //Buku API diubah ke bentuk Map agar bisa memakai card yang sudah ada
  Map<String, String> bukuKeMap(Book buku) {
    return {
      'judul': buku.judul,
      'penulis': buku.penulis,
      'kategori': 'Open Library',
      'gambar': buku.gambar,
    };
  }

  //Data lokal di bawah ini hanya dipakai sebagai cadangan saat API gagal
  //Ini bagian untuk mengambil buku sesuai kategori yang dipilih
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
            //Ini bagian Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(
                20,
                20,
                20,
                10,
              ),
              child: Row(
                children: [
                  //Ini bagian tombol Back
                  InkWell(
                    onTap: () {
                      if (searchAktif) {
                        tutupSearch();
                      } else {
                        Navigator.pop(context);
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
                  //Ini bagian Search Field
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
                                //Request dikirim 0,6 detik setelah pengguna berhenti mengetik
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

                          //Ini bagian tombol untuk menghapus pencarian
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

            //Ini bagian isi halaman
            Expanded(
              child: searchAktif
                  ? tampilanSearch()
                  : tampilanEksplorasi(),
            ),
          ],
        ),
      ),
      //Ini bagian Navbar bawah
      bottomNavigationBar:
      _buildBottomNavigation(isMobile),
    );
  }

  //Ini bagian tampilan utama Eksplorasi
  //Sumber pola: PPT Pertemuan 11 (slide 17-19, FutureBuilder dengan kondisi loading, error, data)
  Widget tampilanEksplorasi() {
    return FutureBuilder<List<Book>>(
      future: bukuApi,
      builder: (context, snapshot) {
        final bool memuat =
            snapshot.connectionState == ConnectionState.waiting;
        //FutureBuilder masih menyimpan error lama saat memuat ulang, jadi dicek juga !memuat
        final bool gagal = snapshot.hasError && !memuat;

        //Mungkin Anda Suka dan Buku Pilihan memakai daftar yang sama agar konsisten dengan kategori
        //Jika API gagal, dipakai data lokal sebagai cadangan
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
          //Ini bagian Mungkin Anda Suka
          const Text(
            'Mungkin Anda Suka',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),
          //Ini bagian daftar buku rekomendasi
          //Tinggi daftar = tinggi cover + ruang untuk judul, penulis, dan kategori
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
          //Ini bagian Kategori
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
          //Ini bagian Buku Pilihan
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

  //Ini bagian tampilan saat Search aktif
  Widget tampilanSearch() {
    String keyword = searchController.text;
    //Ini bagian Pencarian Populer saat belum mengetik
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
            //Ini bagian Mungkin Anda Suka saat Search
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

          //Ini bagian tombol mencari keyword yang sama di Open Library
          //Disembunyikan sementara, ubah visible menjadi true untuk menampilkan lagi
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
          //Ini bagian hasil pencarian dari Open Library
          FutureBuilder<List<Book>>(
            future: hasilCariApi,
            builder: (context, snapshot) {
              //Loading: request berjalan atau masih menunggu pengguna selesai mengetik
              if (hasilCariApi == null ||
                  snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.only(top: 50),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              //Error: tampilkan hasil dari data lokal sebagai cadangan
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
              'Gagal memuat dari Open Library. Menampilkan data lokal.',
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

  //Cover buku: buku API memakai link internet (dengan ikon jika kosong/gagal), buku lokal memakai assets
  Widget gambarBuku(String gambar, double lebar, double tinggi) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: gambar.startsWith('images/')
          ? Image.asset(
              gambar,
              width: lebar,
              height: tinggi,
              fit: BoxFit.cover,
            )
          : coverBuku(gambar, lebar, tinggi),
    );
  }

  //Lebar kartu Mungkin Anda Suka: sekitar 3 kartu terlihat di layar, dibatasi di layar lebar
  double lebarKartu() {
    final double screenWidth = MediaQuery.of(context).size.width;
    return min((screenWidth - 70) / 3, lebarMaksCover);
  }

  //Ini bagian kartu buku pada Mungkin Anda Suka
  Widget kartuBuku(
      Map<String, String> buku) {
    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(context)
            .showSnackBar(
          SnackBar(
            content: Text(
              '${buku['judul']} dipilih',
            ),
          ),
        );
      },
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
            //Ini bagian cover buku
            gambarBuku(
              buku['gambar']!,
              lebarKartu(),
              lebarKartu() / rasioCover,
            ),

            const SizedBox(height: 10),
            //Ini bagian judul buku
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
            //Ini bagian penulis buku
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
            //Ini bagian kategori buku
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
      onTap: () {
        ScaffoldMessenger.of(context)
            .showSnackBar(
          SnackBar(
            content: Text(
              '${buku['judul']} dipilih',
            ),
          ),
        );
      },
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
            //Ini bagian cover buku
            gambarBuku(
              buku['gambar']!,
              72,
              72 / rasioCover,
            ),

            const SizedBox(width: 15),
            //Ini bagian informasi buku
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
      //Memilih kategori lalu memuat buku kategori tersebut dari API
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
        //Kategori yang aktif diberi warna biru agar terlihat jelas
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

  //Ini bagian Navbar bawah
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
            //Ini bagian Beranda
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

            //Ini bagian Eksplorasi
            _BottomMenu(
              icon:
              'images/assets/search_btn_blue.png',
              label: 'Eksplorasi',
              selected: true,
              onTap: () {},
            ),

            //Ini bagian Koleksi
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

            //Ini bagian Profil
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


//Ini bagian item Navbar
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