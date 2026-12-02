import 'dart:math';
import 'package:flutter/material.dart';
import '../../utils/ukuran_buku.dart';
import '../../data/buku_lokal.dart';
import '../profile/profilePage.dart';
import '../exploration/explorationPage.dart';
import '../collection/collectionPage.dart';
import '../collection/koleksiDimilikiPage.dart';
import '../collection/koleksiRentalPage.dart';
import '../detail/detail_buku_page.dart';
import '../exploration/cari_buku_online_page.dart';
import '../../models/book.dart';
import '../../services/book_service.dart';
import 'lihat_semua_page.dart';
import '../detail/bacaNovelPage.dart';
import '../../data/isi_bacaan.dart';
import '../../services/akun_service.dart';
import '../../services/transaksi_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedMenu = 0;
  String? selectedCategory;
  String? selectedCollection;

  final List<Map<String, String>> kategori = [
    {
      'nama': 'Fiksi',
      'gambar': 'images/assets/book_cat.png',
    },
    {
      'nama': 'Non-Fiksi',
      'gambar': 'images/assets/leather_cat.png',
    },
    {
      'nama': 'Bisnis',
      'gambar': 'images/assets/business_cat.png',
    },
    {
      'nama': 'Teknologi',
      'gambar': 'images/assets/tech_cat.png',
    },
    {
      'nama': 'Pendidikan',
      'gambar': 'images/assets/pendidikan_cat.png',
    },
  ];

  //Data buku diambil dari sumber data lokal terpusat (lib/data/buku_lokal.dart)
  final List<Map<String, String>> bukuPopuler = ambilBuku([
    'rumah-lebah',
    'atomic-habits',
    'connect-group',
    'whether-you-call-me-a-dragon',
  ]);

  final List<Map<String, String>> rekomendasi = ambilBuku([
    'forensic-psychology',
    'time-management',
    'kapan-jatuh-cinta',
    'kurir-jiwa',
  ]);

  final List<Map<String, String>> bisnis = ambilBuku([
    '108-tanya-jawab',
    'kebelet-kaya',
    'kapan-jatuh-cinta',
    'jangan-belanja',
  ]);

  final List<Map<String, String>> sastra = ambilBuku([
    'pulang',
    'negeri-para-bedebah',
    'it-takes-two',
    'twelve-months',
  ]);

  final List<Map<String, String>> sepertiInjustice = ambilBuku([
    'injustice-gods',
    'nightwing',
    'injustice-2',
    'guardians',
  ]);

  // Subject Open Library untuk setiap kategori Home.
  // Teknologi memakai 'computers' karena 'technology' banyak berisi novel.
  final Map<String, String> subjectKategori = {
    'Fiksi': 'subject:fiction',
    'Non-Fiksi': 'subject:nonfiction',
    'Bisnis': 'subject:business',
    'Teknologi': 'subject:computers',
    'Pendidikan': 'subject:education',
  };

  // Request kategori disimpan agar tidak memanggil API lagi saat kategori dipilih ulang
  final Map<String, Future<List<Book>>> bukuKategori = {};

  Future<List<Book>> ambilBukuKategori(String nama) {
    return bukuKategori.putIfAbsent(nama, () {
      final Future<List<Book>> permintaan =
          bookService.cariBuku(subjectKategori[nama]!);
      // Jika gagal, hapus dari simpanan agar dicoba lagi saat kategori dipilih ulang
      permintaan.catchError((e) {
        bukuKategori.remove(nama);
        return <Book>[];
      });
      return permintaan;
    });
  }

  // Cadangan jika API gagal: buku lokal yang genrenya cocok dengan kategori.
  // Teknologi dan Pendidikan tidak punya buku lokal, jadi hasilnya kosong (tidak dikarang).
  List<Map<String, String>> bukuLokalKategori(String nama) {
    return semuaBukuLokal.where((buku) {
      final String genre = buku['kategori'] ?? '';
      if (nama == 'Fiksi') return genre.contains('Fiksi');
      if (nama == 'Bisnis') {
        return genre.contains('Bisnis') || genre.contains('Keuangan');
      }
      if (nama == 'Non-Fiksi') {
        return genre.isNotEmpty && !genre.contains('Fiksi') && genre != 'Komik';
      }
      return false;
    }).toList();
  }

  String namaUser = '';

  // Buku terakhir yang dibaca (null jika belum pernah membaca)
  Map<String, String>? bukuTerakhir;

  @override
  void initState() {
    super.initState();
    muatNama();
    muatBukuApi();
    muatProgres();
    // Kartu Lanjutkan Membaca dimuat ulang setiap ada progres baru yang disimpan
    progresBerubah.addListener(muatProgres);
  }

  @override
  void dispose() {
    progresBerubah.removeListener(muatProgres);
    super.dispose();
  }

  Future<void> muatProgres() async {
    final Map<String, String>? data = await ambilProgresTerakhir();
    if (!mounted) return;
    setState(() {
      bukuTerakhir = data;
    });
  }

  void bukaBacaan(Map<String, String> data) {
    // Halaman baca sendiri yang membuka bab terakhir dari progres yang tersimpan
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BacaNovelPage(buku: Book.fromMap(data)),
      ),
    );
  }

  // Daftar semua buku yang pernah dibaca, terbaru di atas
  Future<void> lihatSemuaBacaan() async {
    final List<Map<String, String>> semua = await ambilSemuaProgres();
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        if (semua.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Text('Belum ada buku yang sedang dibaca.'),
          );
        }
        return ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                'Sedang Dibaca',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ),
            for (Map<String, String> data in semua)
              ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: coverBuku(data['gambar'] ?? '', 38, 54),
                ),
                title: Text(
                  data['judul'] ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  'Bab ${int.parse(data['bab']!) + 1} dari ${isiBacaan.length}',
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  bukaBacaan(data);
                },
              ),
          ],
        );
      },
    );
  }

  //Buku Populer memakai data lokal, section lain mengambil data dari Open Library.
  //Jika API gagal, data lokal di atas dipakai sebagai cadangan
  final BookService bookService = BookService();
  late Future<List<Book>> rekomendasiApi;
  late Future<List<Book>> bisnisApi;
  late Future<List<Book>> sastraApi;
  late Future<List<Book>> sepertiInjusticeApi;

  void muatBukuApi() {
    rekomendasiApi = bookService.cariBuku('subject:bestsellers');
    bisnisApi = bookService.cariBuku('subject:business');
    sastraApi = bookService.cariBuku('subject:"literary fiction"');
    sepertiInjusticeApi = bookService.cariBuku('subject:superheroes');
  }

  // Nama sapaan diambil dari akun yang tersimpan saat signup
  Future<void> muatNama() async {
    final String nama = await AkunService().getNama();
    if (!mounted) return;
    setState(() {
      namaUser = nama;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 600;
    final bool isTablet =
        screenWidth >= 600 && screenWidth < 1000;
    double contentWidth = screenWidth;

    if (screenWidth > 1100) {
      contentWidth = 1100;
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  bottom: isMobile ? 10 : 15,
                ),
                child: Center(
                  child: SizedBox(
                    width: contentWidth,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: isMobile ? 12 : 16,
                      ),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 15),
                          _buildHeader(isMobile),

                          const SizedBox(height: 20),
                          _buildGreeting(),

                          const SizedBox(height: 14),
                          _buildContinueCard(isMobile),

                          const SizedBox(height: 20),
                          _buildCategorySection(
                            isMobile,
                            isTablet,
                          ),

                          const SizedBox(height: 16),
                          _buildRentalAndCollection(
                            isMobile,
                          ),

                          // Jika kategori dipilih, hanya buku kategori itu yang ditampilkan
                          if (selectedCategory != null) ...[
                            const SizedBox(height: 25),
                            _BookSection(
                              // Key berbeda per kategori agar FutureBuilder memuat ulang
                              key: ValueKey(selectedCategory),
                              title: 'Kategori $selectedCategory',
                              books: bukuLokalKategori(selectedCategory!),
                              bukuApi: ambilBukuKategori(selectedCategory!),
                              showSeeAll: true,
                              isMobile: isMobile,
                              isTablet: isTablet,
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Ketuk kategori yang sama untuk kembali ke semua buku.',
                              style: TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                          ] else ...[
                          const SizedBox(height: 25),
                          _BookSection(
                            title: '🔥 Buku Populer',
                            books: bukuPopuler,
                            showSeeAll: true,
                            isMobile: isMobile,
                            isTablet: isTablet,
                          ),

                          const SizedBox(height: 25),
                          _BookSection(
                            title: 'Rekomendasi Untuk Kamu',
                            books: rekomendasi,
                            bukuApi: rekomendasiApi,
                            showSeeAll: true,
                            isMobile: isMobile,
                            isTablet: isTablet,
                          ),

                          const SizedBox(height: 25),
                          _BookSection(
                            title: 'Bisnis & Investasi',
                            books: bisnis,
                            bukuApi: bisnisApi,
                            showSeeAll: true,
                            isMobile: isMobile,
                            isTablet: isTablet,
                          ),

                          const SizedBox(height: 25),
                          _BookSection(
                            title: 'Sastra & Fiksi',
                            books: sastra,
                            bukuApi: sastraApi,
                            showSeeAll: true,
                            isMobile: isMobile,
                            isTablet: isTablet,
                          ),

                          const SizedBox(height: 25),
                          _BookSection(
                            title: 'Lainnya seperti Injustice 2',
                            books: sepertiInjustice,
                            bukuApi: sepertiInjusticeApi,
                            showSeeAll: true,
                            isMobile: isMobile,
                            isTablet: isTablet,
                          ),
                          ],

                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            _buildBottomNavigation(isMobile),
          ],
        ),
      ),
    );
  }

 //Ini bagian Header dari Libra Mobile
  Widget _buildHeader(bool isMobile) {
    return Row(
      children: [
        Image.asset(
          'images/assets/logo.png',
          width: isMobile ? 44 : 48,
          height: isMobile ? 44 : 48,
        ),

        const SizedBox(width: 10),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Libra',
              style: TextStyle(
                fontSize: 29,
                fontWeight: FontWeight.bold,
                color: Color(0xff0d004e),
                height: 0.9,
              ),
            ),
            Text(
              'mobile',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xff005eff),
                letterSpacing: 3,
              ),
            ),
          ],
        ),

        const Spacer(),
        GestureDetector(
          onTap: () {
            showDialog(
              context: context,
              builder: (context) {
                return AlertDialog(
                  title: const Text(
                    'Notifikasi',
                    textAlign: TextAlign.center,
                  ),
                  content: const Text(
                    'Belum ada notifikasi baru.',
                    textAlign: TextAlign.center,
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text(
                        'OK',
                        style: TextStyle(
                          color: Color(0xff005dff),
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
          child: Image.asset(
            'images/assets/Lonceng.png',
            width: isMobile ? 35 : 40,
            height: isMobile ? 35 : 40,
          ),
        ),
      ],
    );
  }

  //Ini bagian Greetings untuk user
  Widget _buildGreeting() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hi, $namaUser!',
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 3),
        const Text(
          'Temukan buku terbaik untukmu hari ini.',
          style: TextStyle(
            fontSize: 15,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  //Ini bagian "Continue Reading", dengan buku terakhir kali dibaca
  Widget _buildContinueCard(bool isMobile) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: const LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [
            Color(0xfff3f3f3),
            Color(0xff5191ff),
          ],
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 3,
          ),
        ],
      ),
      padding: EdgeInsets.all(
        isMobile ? 12 : 15,
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [

          //Ini bagian Judul Continue Reading
          Row(
            children: [
              const Icon(
                Icons.menu_book,
                color: Color(0xff2144a4),
                size: 21,
              ),

              const SizedBox(width: 7),

              const Expanded(
                child: Text(
                  'Lanjutkan Membaca',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xff2144a4),
                  ),
                ),
              ),

              //Ini bagian Tombol Lihat Semua
              InkWell(
                onTap: lihatSemuaBacaan,
                borderRadius:
                BorderRadius.circular(5),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Text(
                    'Lihat Semua →',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xff2144a4),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 9),

          //Ini bagian Buku yang Sedang Dibaca (dari progres yang tersimpan)
          if (bukuTerakhir == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  Icon(
                    Icons.auto_stories_outlined,
                    size: 40,
                    color: Color(0xff2144a4),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Belum ada buku yang sedang dibaca.\nBuka Detail Buku lalu tekan Baca untuk mulai membaca.',
                      style: TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ),
                ],
              ),
            )
          else
            isiKartuBaca(bukuTerakhir!, isMobile),
        ],
      ),
    );
  }

  // Isi kartu Lanjutkan Membaca: cover, judul, penulis, bab terakhir, dan tombol Lanjutkan
  Widget isiKartuBaca(Map<String, String> data, bool isMobile) {
    final int bab = int.parse(data['bab']!);
    // Progres sederhana: bab terakhir yang dibuka dibanding jumlah bab
    final double progres = (bab + 1) / isiBacaan.length;

    return Row(
      crossAxisAlignment:
      CrossAxisAlignment.center,
      children: [

        //Ini bagian Cover Buku
        ClipRRect(
          borderRadius:
          BorderRadius.circular(6),
          child: coverBuku(
            data['gambar'] ?? '',
            isMobile ? 76 : 90,
            isMobile ? 108 : 129,
          ),
        ),

        SizedBox(
          width: isMobile ? 12 : 15,
        ),

        //Ini bagian Informasi Buku
        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [

              Text(
                data['judul'] ?? '',
                maxLines: 1,
                overflow:
                TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight:
                  FontWeight.bold,
                ),
              ),

              Text(
                data['penulis'] ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 12),

              //Ini bagian Progress Membaca
              Text(
                'Bab ${bab + 1} dari ${isiBacaan.length}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight:
                  FontWeight.bold,
                  color: Color(0xff005dff),
                ),
              ),

              const SizedBox(height: 7),

              //Ini bagian Progress Bar
              Container(
                width: double.infinity,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius:
                  BorderRadius.circular(10),
                ),
                child:
                FractionallySizedBox(
                  alignment:
                  Alignment.centerLeft,
                  widthFactor: progres,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(
                        0xff005dff,
                      ),
                      borderRadius:
                      BorderRadius.circular(
                        10,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              //Ini bagian Tombol Lanjutkan
              SizedBox(
                width: isMobile ? 115 : 130,
                height: 32,
                child: ElevatedButton.icon(
                  onPressed: () => bukaBacaan(data),
                  icon: const Icon(
                    Icons.play_arrow,
                    size: 16,
                  ),
                  label: const Text(
                    'Lanjutkan',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),
                  style:
                  ElevatedButton.styleFrom(
                    backgroundColor:
                    const Color(
                      0xff005dff,
                    ),
                    foregroundColor:
                    Colors.white,
                    padding: EdgeInsets.zero,
                    shape:
                    RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(
                        7,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  //Ini bagian "Category" atau genre
  Widget _buildCategorySection(
      bool isMobile,
      bool isTablet,
      ) {
    final screenWidth =
        MediaQuery.of(context).size.width;
    double categoryWidth;

    if (isMobile) {
      categoryWidth =
          (screenWidth - 24 - 40) / 5;
      if (categoryWidth < 70) {
        categoryWidth = 70;
      }
      if (categoryWidth > 82) {
        categoryWidth = 82;
      }
    } else if (isTablet) {
      categoryWidth =
          (screenWidth - 32 - 40) / 5;
      if (categoryWidth < 90) {
        categoryWidth = 90;
      }
      if (categoryWidth > 110) {
        categoryWidth = 110;
      }
    } else {
      categoryWidth =
          (screenWidth - 32 - 40) / 5;
      if (categoryWidth < 110) {
        categoryWidth = 110;
      }
      if (categoryWidth > 150) {
        categoryWidth = 150;
      }
    }

    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        const Text(
          'Kategori',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 9),
        Row(
          children: [
            for (int i = 0;
            i < kategori.length;
            i++)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: i == kategori.length - 1
                        ? 0
                        : 10,
                  ),
                  child: _CategoryItem(
                    nama: kategori[i]['nama']!,
                    gambar:
                    kategori[i]['gambar']!,
                    width: categoryWidth,
                    selected:
                    selectedCategory ==
                        kategori[i]['nama'],
                    // Ketuk kategori aktif sekali lagi untuk kembali ke semua buku
                    onTap: () {
                      setState(() {
                        selectedCategory =
                        selectedCategory == kategori[i]['nama']
                            ? null
                            : kategori[i]['nama'];
                      });
                    },
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  //Ini bagian Rental dan Koleksi
  Widget _buildRentalAndCollection(
      bool isMobile,
      ) {
    if (isMobile) {
      return const Column(
        children: [
          _RentalCard(),
          SizedBox(height: 12),
          _CollectionCard(),
        ],
      );
    }

    return const Row(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _RentalCard(),
        ),

        SizedBox(width: 12),
        Expanded(
          child: _CollectionCard(),
        ),
      ],
    );
  }

  //Ini bagian navbar bawah
  Widget _buildBottomNavigation(
      bool isMobile,
      ) {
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
            //Ini Home
            _BottomMenu(
              icon: selectedMenu == 0
                  ? 'images/assets/home_btn_blue.png'
                  : 'images/assets/home_btn.png',
              label: 'Beranda',
              selected: selectedMenu == 0,
              onTap: () {
                setState(() {
                  selectedMenu = 0;
                });
              },
            ),
            //Ini Search/Exploration
            _BottomMenu(
              icon: selectedMenu == 1
                  ? 'images/assets/search_btn_blue.png'
                  : 'images/assets/search_btn.png',
              label: 'Eksplorasi',
              selected: selectedMenu == 1,
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ExplorationPage(),
                  ),
                );
              },
            ),
            //Ini Collection
            _BottomMenu(
              icon: selectedMenu == 2
                  ? 'images/assets/book_btn_blue.png'
                  : 'images/assets/book_btn.png',
              label: 'Koleksi',
              selected: selectedMenu == 2,
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const KoleksiPage(),
                  ),
                );
              },
            ),
            //Ini Profile
            _BottomMenu(
              icon: selectedMenu == 3
                  ? 'images/assets/profile_btn_blue.png'
                  : 'images/assets/profile_btn.png',
              label: 'Profil',
              selected: selectedMenu == 3,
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

//Ini bagian kategori item
class _CategoryItem extends StatelessWidget {
  final String nama;
  final String gambar;
  final double width;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryItem({
    required this.nama,
    required this.gambar,
    required this.width,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      //Ini bagian agar cursor berubah menjadi cursor klik
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
        width: width,
        height: 82,
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xffdceaff)
              : const Color(0xfff5f8ff),
          borderRadius:
          BorderRadius.circular(9),
          border: Border.all(
            color: selected
                ? const Color(0xff005dff)
                : Colors.transparent,
          ),
        ),
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [
            Image.asset(
              gambar,
              width: 38,
              height: 38,
              fit: BoxFit.contain,
            ),

            const SizedBox(height: 4),
            Text(
              nama,
              maxLines: 1,
              overflow:
              TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight:
                FontWeight.bold,
              ),
            ),
          ],
        ),
          ),
      ),
    );
  }
}

//Ini bagian dari Rental Aktif, berisi rental yang sedang berjalan dari riwayat_transaksi
class _RentalCard extends StatefulWidget {
  const _RentalCard();

  @override
  State<_RentalCard> createState() => _RentalCardState();
}

class _RentalCardState extends State<_RentalCard> {
  // Dibaca sekali saat Home dibuka, agar tidak memuat ulang setiap kategori diganti
  final Future<List<Map<String, String>>> rentalAktif =
      TransaksiService().getRentalAktif();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 180,
      padding:
      const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color:
        const Color(0xffeffff6),
        borderRadius:
        BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Rental Aktif',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight:
                    FontWeight.bold,
                    color:
                    Color(0xff2c594b),
                  ),
                ),
              ),
              TextButton(
                //Membuka halaman daftar semua buku rental
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                      const KoleksiRentalPage(),
                    ),
                  );
                },
                child: const Text(
                  'Lihat Semua →',
                  style: TextStyle(
                    fontSize: 12,
                    color:
                    Color(0xff2c594b),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 1),
          Expanded(
            child: FutureBuilder<List<Map<String, String>>>(
              future: rentalAktif,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SizedBox();
                }

                final List<Map<String, String>> daftar = snapshot.data ?? [];
                if (daftar.isEmpty) {
                  return const Center(
                    child: Text(
                      'Belum ada rental aktif.',
                      style: TextStyle(fontSize: 13, color: Colors.black54),
                    ),
                  );
                }

                // Rental terbaru ditampilkan di kartu ini
                final Map<String, String> buku = daftar.first;
                return Row(
                  children: [
                    ClipRRect(
                      borderRadius:
                      BorderRadius.circular(6),
                      child: coverBuku(buku['gambar'] ?? '', 80, 115),
                    ),

                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        height: 115,
                        padding:
                        const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color:
                          const Color(0xfff5fef0),
                          borderRadius:
                          BorderRadius.circular(6),
                        ),
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              buku['judul'] ?? '',
                              maxLines: 1,
                              overflow:
                              TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),

                            Text(
                              buku['penulis'] ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color:
                                Colors.black54,
                              ),
                            ),

                            const SizedBox(height: 5),
                            Text(
                              '⏱  ${sisaHariRental(buku, DateTime.now())} Hari lagi',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),

                            const Spacer(),
                            SizedBox(
                              width:
                              double.infinity,
                              height: 29,
                              child:
                              ElevatedButton(
                                onPressed: () => bukaDetailBuku(context, buku),
                                style:
                                ElevatedButton
                                    .styleFrom(
                                  backgroundColor:
                                  const Color(
                                    0xff5e9d82,
                                  ),
                                  foregroundColor:
                                  Colors.white,
                                  padding:
                                  EdgeInsets.zero,
                                  shape:
                                  RoundedRectangleBorder(
                                    borderRadius:
                                    BorderRadius
                                        .circular(
                                      7,
                                    ),
                                  ),
                                ),
                                child: const Text(
                                  'Lihat Buku',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight:
                                    FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

//Ini bagian "Koleksi Saya" yang berisi bagian "Buku Dimiliki" dan "Rental Aktif"
class _CollectionCard
    extends StatelessWidget {
  const _CollectionCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 180,
      padding:
      const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color:
        const Color(0xfff1e4ff),
        borderRadius:
        BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          const Text(
            'Koleksi Saya',
            style: TextStyle(
              fontSize: 18,
              fontWeight:
              FontWeight.bold,
              color:
              Color(0xff4f3886),
            ),
          ),

          const SizedBox(height: 10),
          Expanded(
            child: Column(
              children: [
                _CollectionButton(
                  icon:
                  'images/assets/books_collection.png',
                  label: 'Buku Dimiliki',
                ),

                const SizedBox(height: 8),
                _CollectionButton(
                  icon:
                  'images/assets/callender_collection.png',
                  label: 'Rental Aktif',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

//Ini bagian button untuk koleksi ketika diinteraksi
class _CollectionButton extends StatelessWidget {
  final String icon;
  final String label;

  const _CollectionButton({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: () {
          if (label == 'Buku Dimiliki') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                const KoleksiDimilikiPage(),
              ),
            );
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                const KoleksiRentalPage(),
              ),
            );
          }
        },

        borderRadius: BorderRadius.circular(7),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(
              color: const Color(0xffdfd0f2),
            ),
          ),
          child: Row(
            children: [
              Image.asset(
                icon,
                width: 32,
                height: 32,
              ),

              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xff4f3886),
                  ),
                ),
              ),

              const Icon(
                Icons.chevron_right,
                color: Color(0xff4f3886),
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

//Ini bagian dari section-section buku
class _BookSection extends StatelessWidget {
  final String title;
  //books = data lokal, dipakai langsung atau sebagai cadangan jika API gagal
  final List<Map<String, String>> books;
  //bukuApi = request Open Library untuk section ini (null jika section memakai data lokal)
  final Future<List<Book>>? bukuApi;
  final bool showSeeAll;
  final bool isMobile;
  final bool isTablet;

  const _BookSection({
    super.key,
    required this.title,
    required this.books,
    this.bukuApi,
    required this.showSeeAll,
    required this.isMobile,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth =
        MediaQuery.of(context).size.width;
    final availableWidth =
    screenWidth > 1100
        ? 1100 - 32
        : screenWidth -
        (isMobile ? 24 : 32);

    double gap;
    if (isMobile) {
      gap = 8;
    } else if (isTablet) {
      gap = 12;
    } else {
      gap = 24;
    }

    //Lebar buku dibagi 4 kolom, tetapi dibatasi agar tidak terlalu besar di layar lebar
    final cardWidth = min(
      (availableWidth - (gap * 3)) / 4,
      lebarMaksCover,
    );

    if (bukuApi == null) {
      return isiSection(context, books, cardWidth, gap);
    }

    //Sumber pola: PPT Pertemuan 11 (slide 17-19, FutureBuilder: loading, error, data)
    return FutureBuilder<List<Book>>(
      future: bukuApi,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return isiSection(context, [], cardWidth, gap, memuat: true);
        }

        //API gagal atau kosong: pakai data lokal dan beri keterangan di judul
        final List<Book> hasil = snapshot.data ?? [];
        if (snapshot.hasError || hasil.isEmpty) {
          return isiSection(context, books, cardWidth, gap, lokal: true);
        }

        //Home hanya menampilkan 4 buku, sisanya ada di Lihat Semua
        return isiSection(
          context,
          hasil.take(4).map((buku) => buku.keMap()).toList(),
          cardWidth,
          gap,
        );
      },
    );
  }

  Widget isiSection(
      BuildContext context,
      List<Map<String, String>> daftarBuku,
      double cardWidth,
      double gap, {
      bool memuat = false,
      bool lokal = false,
      }) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow:
                TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight:
                  FontWeight.bold,
                ),
              ),
            ),

            if (showSeeAll)
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LihatSemuaPage(
                        judul: title,
                        bukuApi: bukuApi,
                        bukuLokal: books,
                      ),
                    ),
                  );
                },
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                ),
                child: const Text(
                  'Lihat Semua →',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight:
                    FontWeight.bold,
                    color:
                    Color(0xff68a0df),
                  ),
                ),
              ),
          ],
        ),

        //Keterangan agar pengguna tahu buku yang tampil bukan hasil API
        if (lokal)
          const Text(
            'Koneksi bermasalah. Menampilkan koleksi bawaan Libra.',
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),

        const SizedBox(height: 7),
        if (memuat)
          SizedBox(
            height: cardWidth / rasioCover + 30,
            child: const Center(child: CircularProgressIndicator()),
          )
        else if (daftarBuku.isEmpty)
          // Contoh: kategori Teknologi saat API gagal, tidak ada buku lokal yang cocok
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'Belum ada buku yang dapat ditampilkan.',
                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),
            ),
          )
        else
        Row(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            for (int i = 0;
            i < daftarBuku.length;
            i++)
              //Flexible agar lebar buku mengikuti cardWidth, tidak dipaksa memenuhi layar
              Flexible(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: i == 0
                        ? 0
                        : gap / 2,
                    right: i ==
                        daftarBuku.length - 1
                        ? 0
                        : gap / 2,
                  ),
                  child: _BookCard(
                    buku: daftarBuku[i],
                    width: cardWidth,
                    isMobile: isMobile,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

//Ini bagian book card yg membungkus buku
class _BookCard
    extends StatelessWidget {
  final Map<String, String> buku;
  final double width;
  final bool isMobile;

  const _BookCard({
    required this.buku,
    required this.width,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    final String judul = buku['judul']!;
    final String penulis = buku['penulis']!;
    final String gambar = buku['gambar']!;
    final double imageHeight =
        width / rasioCover;

    return MouseRegion(
      //Ini bagian agar cursor tetap normal
      cursor: SystemMouseCursors.click,

      child: GestureDetector(
        //Semua buku membuka halaman Detail Buku
        onTap: () => bukaDetailBuku(context, buku),

        child: SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              //Ini bagian Cover Buku
              Container(
                width: width,
                height: imageHeight,
                decoration: BoxDecoration(
                  borderRadius:
                  BorderRadius.circular(7),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius:
                  BorderRadius.circular(7),
                  //coverBuku menangani cover assets dan cover dari internet
                  child: coverBuku(gambar, width, imageHeight),
                ),
              ),

              const SizedBox(height: 5),

              //Ini bagian Judul Buku
              Text(
                judul,
                maxLines: 1,
                overflow:
                TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize:
                  isMobile ? 9 : 12,
                  fontWeight:
                  FontWeight.bold,
                ),
              ),

              const SizedBox(height: 1),

              //Ini bagian Nama Penulis
              Text(
                penulis,
                maxLines: 1,
                overflow:
                TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize:
                  isMobile ? 8 : 10,
                  color:
                  Colors.black54,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

//Ini bagian tombol menu
class _BottomMenu
    extends StatelessWidget {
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