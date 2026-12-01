// Model data buku dari Open Library API.
// Sumber pola: PPT Pertemuan 11 - Networking (slide 14, Model dan fromJson).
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
      // Subject berisi tag seperti 'nyt:...', jadi yang memakai ':' dilewati
      subjek: daftarSubjek
          .map((s) => s.toString())
          .where((s) => !s.contains(':'))
          .take(3)
          .join(', '),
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
