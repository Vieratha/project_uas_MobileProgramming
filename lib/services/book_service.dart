import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/book.dart';

// Mengambil data buku dari Open Library API (gratis, tanpa API key).
// Sumber pola: PPT Pertemuan 11 - Networking (slide 16 Service, slide 20 Error Handling).
class BookService {
  Future<List<Book>> cariBuku(String keyword) async {
    // Uri.https otomatis mengubah spasi dan karakter khusus pada keyword agar alamatnya valid
    final url = Uri.https(
      'openlibrary.org',
      '/search.json',
      {
        'q': keyword,
        'limit': '20',
        // Hanya meminta data yang dipakai agar response lebih kecil
        'fields': 'key,title,author_name,cover_i,first_sentence,'
            'first_publish_year,number_of_pages_median,subject',
      },
    );

    final http.Response response;
    try {
      response = await http.get(url).timeout(const Duration(seconds: 15));
    } catch (e) {
      throw Exception('Gagal memuat data. Periksa koneksi internet.');
    }

    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil data: ${response.statusCode}');
    }

    final Map<String, dynamic> data = jsonDecode(response.body);
    // Daftar buku ada di key 'docs'
    final List<dynamic> items = data['docs'] ?? [];

    return items.map((item) => Book.fromJson(item)).toList();
  }

  // Mengambil deskripsi buku dari Works API, contoh: /works/OL20018811W.json
  // Mengembalikan '' jika tidak ada atau gagal, agar halaman detail tetap tampil
  Future<String> ambilDeskripsi(String id) async {
    if (!id.startsWith('/works/')) {
      return '';
    }

    try {
      final url = Uri.https('openlibrary.org', '$id.json');
      final response = await http.get(url).timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        return '';
      }

      final Map<String, dynamic> data = jsonDecode(response.body);
      final deskripsi = data['description'];
      // Deskripsi bisa berupa teks biasa atau object {"value": "..."}
      if (deskripsi is String) {
        return deskripsi;
      }
      if (deskripsi is Map) {
        return deskripsi['value'] ?? '';
      }
      return '';
    } catch (e) {
      return '';
    }
  }
}
