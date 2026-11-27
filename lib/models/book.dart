// Model data buku dari Google Books API.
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
    // Data utama buku ada di dalam key 'volumeInfo'
    final Map<String, dynamic> info = json['volumeInfo'] ?? {};
    final List<dynamic> daftarPenulis = info['authors'] ?? [];
    final Map<String, dynamic> imageLinks = info['imageLinks'] ?? {};

    // Tidak semua buku punya cover, penulis, atau deskripsi, jadi diberi nilai default
    return Book(
      id: json['id'] ?? '',
      judul: info['title'] ?? 'Tanpa Judul',
      penulis: daftarPenulis.isEmpty
          ? 'Penulis tidak diketahui'
          : daftarPenulis.join(', '),
      deskripsi: info['description'] ?? 'Deskripsi tidak tersedia.',
      // Link cover dari API memakai http, diubah ke https agar bisa dimuat
      gambar: (imageLinks['thumbnail'] ?? '').replaceFirst('http://', 'https://'),
    );
  }
}
