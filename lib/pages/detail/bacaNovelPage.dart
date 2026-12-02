import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/isi_bacaan.dart';
import '../../models/book.dart';
import '../../services/transaksi_service.dart';
import '../exploration/cari_buku_online_page.dart';
import 'detail_buku_page.dart';

// ID khusus untuk progres baca. Buku Open Library diberi awalan 'api:' dan buku lokal 'local:'
// agar tidak tertukar walaupun judulnya sama. Contoh: 'api:/works/OL1W', 'local:rumah-lebah'
String idBaca(String idBuku) {
  return idBuku.startsWith('/works/') ? 'api:$idBuku' : 'local:$idBuku';
}

// Akses penuh jika buku sudah dibeli atau rental-nya sedang Aktif.
// Rental yang belum dimulai atau sudah selesai tidak termasuk (memakai fungsi transaksi yang sudah ada).
Future<bool> cekAksesPenuh(String idBuku) async {
  final TransaksiService transaksiService = TransaksiService();
  if (await transaksiService.sudahDimiliki(idBuku)) {
    return true;
  }
  final List<Map<String, String>> rentalAktif =
      await transaksiService.getRentalAktif();
  return rentalAktif.any((rental) => rental['id'] == idBuku);
}

// Progres baca disimpan di key 'progres_baca' berupa List<String> JSON, satu data per buku.
// Data terbaru selalu di urutan pertama, jadi buku terakhir dibaca = data pertama.
// Sumber pola: PPT Pertemuan 10 - Data Persistence (SharedPreferencesAsync, List<String>).
Future<List<Map<String, String>>> ambilSemuaProgres() async {
  final List<String> daftar =
      await SharedPreferencesAsync().getStringList('progres_baca') ?? [];
  return daftar.map((teks) => Map<String, String>.from(jsonDecode(teks))).toList();
}

Future<Map<String, String>?> ambilProgresTerakhir() async {
  final List<Map<String, String>> semua = await ambilSemuaProgres();
  return semua.isEmpty ? null : semua.first;
}

// Nilainya bertambah setiap progres disimpan, agar kartu Lanjutkan Membaca di Beranda
// tahu bahwa datanya perlu dimuat ulang (dari halaman mana pun buku dibaca)
final ValueNotifier<int> progresBerubah = ValueNotifier(0);

// Menyimpan bab terakhir yang dibuka. Data buku lain tidak ikut berubah.
Future<void> simpanProgres(Book buku, int bab) async {
  final List<Map<String, String>> semua = await ambilSemuaProgres();
  semua.removeWhere((data) => data['idBaca'] == idBaca(buku.id));
  semua.insert(0, {
    'idBaca': idBaca(buku.id),
    // Data buku secukupnya agar bisa dibuka lagi dari Beranda
    'id': buku.id,
    'judul': buku.judul,
    'penulis': buku.penulis,
    'gambar': buku.gambar,
    'subjek': buku.subjek,
    'bab': '$bab',
    'waktu': DateTime.now().toIso8601String(),
  });
  await SharedPreferencesAsync().setStringList(
    'progres_baca',
    semua.map((data) => jsonEncode(data)).toList(),
  );
  progresBerubah.value++;
}

// Halaman Baca Buku (mockup pembaca): navigasi bab, ukuran huruf, mode gelap, dan progres bab.
class BacaNovelPage extends StatefulWidget {
  final Book buku;
  // true jika dibuka dari Detail Buku, dipakai tombol pada bab yang terkunci
  final bool dariDetail;

  const BacaNovelPage({super.key, required this.buku, this.dariDetail = false});

  @override
  State<BacaNovelPage> createState() => _BacaNovelPageState();
}

class _BacaNovelPageState extends State<BacaNovelPage> {
  final SharedPreferencesAsync prefs = SharedPreferencesAsync();
  final ScrollController scrollController = ScrollController();

  bool memuat = true;
  bool aksesPenuh = false;
  int bab = 0;
  double ukuranFont = 17;
  bool modeGelap = false;
  // Isi bacaan buku ini (buku tertentu punya isi sendiri)
  late final List<Map<String, dynamic>> isiBuku = ambilIsiBacaan(widget.buku.id);

  @override
  void initState() {
    super.initState();
    muatData();
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  // Mengambil hak akses, pengaturan baca, dan bab terakhir buku ini
  Future<void> muatData() async {
    final bool akses = await cekAksesPenuh(widget.buku.id);
    final double font = await prefs.getDouble('ukuran_font_baca') ?? 17;
    final bool gelap = await prefs.getBool('mode_gelap_baca') ?? false;

    int babTerakhir = 0;
    for (Map<String, String> data in await ambilSemuaProgres()) {
      if (data['idBaca'] == idBaca(widget.buku.id)) {
        babTerakhir = int.parse(data['bab']!);
      }
    }

    if (!mounted) return;
    setState(() {
      aksesPenuh = akses;
      ukuranFont = font;
      modeGelap = gelap;
      // Tanpa akses penuh, pembaca selalu mulai dari bab 1 (cuplikan)
      bab = akses ? babTerakhir : 0;
      memuat = false;
    });
    await simpanProgres(widget.buku, bab);
  }

  bool babTerkunci(int nomorBab) => !aksesPenuh && nomorBab > 0;

  void gantiBab(int babBaru) {
    setState(() {
      bab = babBaru;
    });
    scrollController.jumpTo(0);
    // Hanya bab yang benar-benar bisa dibaca yang dicatat sebagai progres
    if (!babTerkunci(babBaru)) {
      simpanProgres(widget.buku, babBaru);
    }
  }

  // Panel pengaturan: Slider ukuran huruf dan Switch mode gelap, langsung berlaku di halaman
  void bukaPengaturan() {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheet) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pengaturan Baca',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Text('Ukuran huruf: ${ukuranFont.round()}'),
                  Slider(
                    value: ukuranFont,
                    min: 14,
                    max: 24,
                    divisions: 10,
                    label: '${ukuranFont.round()}',
                    onChanged: (nilai) {
                      setSheet(() {});
                      setState(() {
                        ukuranFont = nilai;
                      });
                    },
                    // Disimpan saat slider dilepas, agar tidak menyimpan terus saat digeser
                    onChangeEnd: (nilai) => prefs.setDouble('ukuran_font_baca', nilai),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Mode gelap'),
                    value: modeGelap,
                    onChanged: (nilai) {
                      setSheet(() {});
                      setState(() {
                        modeGelap = nilai;
                      });
                      prefs.setBool('mode_gelap_baca', nilai);
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Ditampilkan sebagai pengganti isi bab jika pengguna belum punya akses penuh
  Widget panelTerkunci(Color warnaTeks) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: modeGelap ? const Color(0xff2a2a2a) : const Color(0xfff3f6ff),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Icon(Icons.lock_outline, size: 40, color: Color(0xff3164ff)),
          const SizedBox(height: 10),
          Text(
            'Bab ini terkunci',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: warnaTeks,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Beli buku ini atau rental (rental yang sedang aktif) untuk membaca semua bab.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: warnaTeks, height: 1.5),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: () {
              if (widget.dariDetail) {
                Navigator.pop(context);
              } else {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetailBukuPage(buku: widget.buku),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff3164ff),
              foregroundColor: Colors.white,
            ),
            child: const Text('Beli atau Rental Buku'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color latar = modeGelap ? const Color(0xff121212) : Colors.white;
    final Color warnaTeks = modeGelap ? Colors.white70 : Colors.black87;
    final Map<String, dynamic> isiBab = isiBuku[bab];

    return Scaffold(
      backgroundColor: latar,

      //Ini bagian AppBar: judul buku dan posisi bab
      appBar: AppBar(
        backgroundColor: latar,
        foregroundColor: modeGelap ? Colors.white : Colors.black,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.buku.judul,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              'Cuplikan · Bagian ${bab + 1} dari ${isiBuku.length}',
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Pengaturan baca',
            icon: const Icon(Icons.text_fields),
            onPressed: bukaPengaturan,
          ),
        ],
      ),

      body: memuat
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
              child: Center(
                child: ConstrainedBox(
                  // Lebar teks dibatasi agar tetap nyaman dibaca di layar lebar
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      //Ini bagian Informasi Buku
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: coverBuku(widget.buku.gambar, 56, 80),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.buku.judul,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: warnaTeks,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  widget.buku.penulis,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                                ),
                                if (!aksesPenuh)
                                  const Padding(
                                    padding: EdgeInsets.only(top: 4),
                                    child: Text(
                                      'Mode cuplikan: hanya Bab 1 yang dapat dibaca',
                                      style: TextStyle(fontSize: 12, color: Colors.orange),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      //Ini bagian Pilihan Bab (Dropdown)
                      DropdownButton<int>(
                        value: bab,
                        isExpanded: true,
                        dropdownColor: latar,
                        style: TextStyle(fontSize: 14, color: warnaTeks),
                        items: [
                          for (int i = 0; i < isiBuku.length; i++)
                            DropdownMenuItem(
                              value: i,
                              child: Row(
                                children: [
                                  Expanded(child: Text(isiBuku[i]['judul'])),
                                  if (babTerkunci(i))
                                    const Icon(Icons.lock_outline, size: 16, color: Colors.grey),
                                ],
                              ),
                            ),
                        ],
                        onChanged: (nilai) => gantiBab(nilai!),
                      ),

                      const SizedBox(height: 18),

                      //Ini bagian Judul Bab
                      Text(
                        isiBab['judul'],
                        style: TextStyle(
                          fontSize: ukuranFont + 5,
                          fontWeight: FontWeight.bold,
                          color: warnaTeks,
                        ),
                      ),

                      const SizedBox(height: 16),

                      //Ini bagian Isi Bab (diganti panel terkunci jika belum punya akses)
                      if (babTerkunci(bab))
                        panelTerkunci(warnaTeks)
                      else
                        for (String paragraf in isiBab['paragraf'])
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Text(
                              paragraf.replaceAll('{judul}', widget.buku.judul),
                              style: TextStyle(
                                fontSize: ukuranFont,
                                height: 1.7,
                                color: warnaTeks,
                              ),
                            ),
                          ),

                      const SizedBox(height: 20),

                      //Ini bagian Tombol Bab Sebelumnya dan Berikutnya
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: bab == 0 ? null : () => gantiBab(bab - 1),
                              icon: const Icon(Icons.chevron_left),
                              label: const Text('Sebelumnya'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: bab == isiBuku.length - 1
                                  ? null
                                  : () => gantiBab(bab + 1),
                              icon: const Icon(Icons.chevron_right),
                              label: const Text('Berikutnya'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xff3164ff),
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
