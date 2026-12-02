import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/book.dart';

// Mengambil data buku dari Open Library API
class BookService {
  Future<List<Book>> cariBuku(String keyword) async {
    final url = Uri.https(
      'openlibrary.org',
      '/search.json',
      {
        'q': keyword,
        'limit': '20',
        // Hanya meminta data yang dipakai agar hasilnya lebih ringan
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
    final List<dynamic> items = data['docs'] ?? [];

    return items.map((item) => Book.fromJson(item)).toList();
  }

  // Mengambil deskripsi buku, hasilnya kosong jika tidak ada atau gagal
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
