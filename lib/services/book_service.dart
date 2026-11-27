import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/book.dart';

// Mengambil data buku dari Open Library API (gratis, tanpa API key).
// Sumber pola: PPT Pertemuan 11 - Networking (slide 16 Service, slide 20 Error Handling).
class BookService {
  Future<List<Book>> cariBuku(String keyword) async {
    // Uri.https otomatis meng-encode spasi dan karakter khusus pada keyword
    final url = Uri.https(
      'openlibrary.org',
      '/search.json',
      {
        'q': keyword,
        'limit': '20',
        // Hanya meminta data yang dipakai agar response lebih kecil
        'fields': 'key,title,author_name,cover_i,first_sentence',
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
}
