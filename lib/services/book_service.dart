import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/book.dart';

// Mengambil data buku dari Google Books API.
// Sumber pola: PPT Pertemuan 11 - Networking (slide 16 Service, slide 20 Error Handling).
class BookService {
  Future<List<Book>> cariBuku(String keyword) async {
    // Uri.https otomatis meng-encode spasi dan karakter khusus pada keyword
    final url = Uri.https(
      'www.googleapis.com',
      '/books/v1/volumes',
      {'q': keyword, 'maxResults': '20'},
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
    // Jika tidak ada hasil, API tidak mengirim key 'items'
    final List<dynamic> items = data['items'] ?? [];

    return items.map((item) => Book.fromJson(item)).toList();
  }
}
