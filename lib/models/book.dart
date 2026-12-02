// Model data buku dari Open Library API.
// Sumber pola: PPT Pertemuan 11 - Networking (slide 14, Model dan fromJson).

// Daftar subject Open Library yang dianggap genre, beserta nama genre yang ditampilkan.
// Subject lain (tokoh, tempat, topik umum seperti 'Restaurants') tidak dipakai sebagai genre.
const Map<String, String> daftarGenre = {
  'fiction': 'Fiksi',
  'contemporary fiction': 'Fiksi',
  'literary fiction': 'Fiksi Sastra',
  'juvenile fiction': 'Fiksi Anak',
  "children's fiction": 'Fiksi Anak',
  'young adult fiction': 'Remaja',
  'historical fiction': 'Fiksi Sejarah',
  'science fiction': 'Fiksi Ilmiah',
  'fantasy': 'Fantasi',
  'fantasy fiction': 'Fantasi',
  'romance': 'Romansa',
  'romance fiction': 'Romansa',
  'love stories': 'Romansa',
  'mystery': 'Misteri',
  'mystery fiction': 'Misteri',
  'detective and mystery stories': 'Misteri',
  'horror': 'Horor',
  'horror fiction': 'Horor',
  'horror tales': 'Horor',
  'thriller': 'Thriller',
  'thrillers': 'Thriller',
  'suspense fiction': 'Thriller',
  'adventure stories': 'Petualangan',
  'adventure fiction': 'Petualangan',
  'humor': 'Humor',
  'humorous stories': 'Humor',
  'poetry': 'Puisi',
  'drama': 'Drama',
  'comics': 'Komik',
  'comic books': 'Komik',
  'comic books, strips': 'Komik',
  'graphic novels': 'Komik',
  'manga': 'Komik',
  'biography': 'Biografi',
  'autobiography': 'Biografi',
  'nonfiction': 'Nonfiksi',
  'self-help': 'Pengembangan Diri',
  'self-help techniques': 'Pengembangan Diri',
  'business': 'Bisnis',
  'personal finance': 'Keuangan',
  'finance, personal': 'Keuangan',
  'psychology': 'Psikologi',
  'philosophy': 'Filsafat',
  'spirituality': 'Spiritual',
};

// Memilih maksimal 3 genre dari daftar subject API (tanpa duplikat).
// Mengembalikan '' jika tidak ada subject yang dikenali sebagai genre.
String ambilGenre(List<dynamic> daftarSubjek) {
  final List<String> hasil = [];
  for (var subjek in daftarSubjek) {
    // Contoh: 'Finance, Personal.' menjadi 'finance, personal'
    String kunci = subjek.toString().trim().toLowerCase();
    if (kunci.endsWith('.')) {
      kunci = kunci.substring(0, kunci.length - 1);
    }

    final String? genre = daftarGenre[kunci];
    if (genre != null && !hasil.contains(genre)) {
      hasil.add(genre);
    }
    if (hasil.length == 3) {
      break;
    }
  }
  return hasil.join(', ');
}

class Book {
  final String id;
  final String judul;
  final String penulis;
  final String deskripsi;
  final String gambar;
  // Data tambahan untuk halaman detail, berisi '' jika tidak tersedia
  final String tahun;
  final String halaman;
  final String subjek;

  Book({
    required this.id,
    required this.judul,
    required this.penulis,
    required this.deskripsi,
    required this.gambar,
    this.tahun = '',
    this.halaman = '',
    this.subjek = '',
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    final List<dynamic> daftarPenulis = json['author_name'] ?? [];
    final List<dynamic> kalimatPertama = json['first_sentence'] ?? [];
    final List<dynamic> daftarSubjek = json['subject'] ?? [];
    final int? idCover = json['cover_i'];

    // Tidak semua buku punya cover, penulis, atau deskripsi, jadi diberi nilai default
    return Book(
      id: json['key'] ?? '',
      judul: json['title'] ?? 'Tanpa Judul',
      penulis: daftarPenulis.isEmpty
          ? 'Penulis tidak diketahui'
          : daftarPenulis.join(', '),
      deskripsi: kalimatPertama.isEmpty ? '' : kalimatPertama.first,
      // Open Library hanya mengirim id cover, alamat gambarnya disusun sendiri
      gambar: idCover == null
          ? ''
          : 'https://covers.openlibrary.org/b/id/$idCover-M.jpg',
      tahun: json['first_publish_year']?.toString() ?? '',
      halaman: json['number_of_pages_median']?.toString() ?? '',
      // Hanya subject yang termasuk genre yang disimpan
      subjek: ambilGenre(daftarSubjek),
    );
  }

  // Mengubah Book menjadi Map agar bisa disimpan ke tabel SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'judul': judul,
      'penulis': penulis,
      'deskripsi': deskripsi,
      'gambar': gambar,
    };
  }

  // Map berisi semua data buku, dipakai oleh card buku dan penyimpanan transaksi
  Map<String, String> keMap() {
    return {
      'id': id,
      'judul': judul,
      'penulis': penulis,
      'deskripsi': deskripsi,
      'gambar': gambar,
      'tahun': tahun,
      'halaman': halaman,
      'subjek': subjek,
    };
  }

  // Membuat Book dari Map (baris SQLite, data lokal, atau keMap)
  // Buku lokal memakai key 'kategori', jadi dipakai sebagai subjek
  factory Book.fromMap(Map<String, dynamic> map) {
    return Book(
      id: map['id'] ?? '',
      judul: map['judul'] ?? '',
      penulis: map['penulis'] ?? '',
      deskripsi: map['deskripsi'] ?? '',
      gambar: map['gambar'] ?? '',
      tahun: map['tahun'] ?? '',
      halaman: map['halaman'] ?? '',
      subjek: map['subjek'] ?? map['kategori'] ?? '',
    );
  }
}
