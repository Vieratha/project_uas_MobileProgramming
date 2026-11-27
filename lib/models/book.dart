// Model data buku dari Open Library API.
// Sumber pola: PPT Pertemuan 11 - Networking (slide 14, Model dan fromJson).
class Book {
  final String id;
  final String judul;
  final String penulis;
  final String deskripsi;
  final String gambar;

  Book({
    required this.id,
    required this.judul,
    required this.penulis,
    required this.deskripsi,
    required this.gambar,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    final List<dynamic> daftarPenulis = json['author_name'] ?? [];
    final List<dynamic> kalimatPertama = json['first_sentence'] ?? [];
    final int? idCover = json['cover_i'];

    // Tidak semua buku punya cover, penulis, atau deskripsi, jadi diberi nilai default
    return Book(
      id: json['key'] ?? '',
      judul: json['title'] ?? 'Tanpa Judul',
      penulis: daftarPenulis.isEmpty
          ? 'Penulis tidak diketahui'
          : daftarPenulis.join(', '),
      deskripsi: kalimatPertama.isEmpty
          ? 'Deskripsi tidak tersedia.'
          : kalimatPertama.first,
      // Open Library hanya mengirim id cover, alamat gambarnya disusun sendiri
      gambar: idCover == null
          ? ''
          : 'https://covers.openlibrary.org/b/id/$idCover-M.jpg',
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

  // Membuat Book dari satu baris tabel SQLite
  factory Book.fromMap(Map<String, dynamic> map) {
    return Book(
      id: map['id'],
      judul: map['judul'],
      penulis: map['penulis'],
      deskripsi: map['deskripsi'],
      gambar: map['gambar'],
    );
  }
}
