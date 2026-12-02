// Memastikan data buku lokal terpusat valid: id unik, data lengkap, dan file cover ada.
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

import 'package:project_uas/data/buku_lokal.dart';

void main() {
  test('Setiap buku lokal punya id unik dan data lengkap', () {
    final List<String> semuaId = [];
    for (Map<String, String> buku in semuaBukuLokal) {
      expect(buku['id'], isNotEmpty);
      expect(buku['judul'], isNotEmpty);
      expect(buku['penulis'], isNotEmpty);
      expect(buku['gambar'], isNotEmpty);
      semuaId.add(buku['id']!);
    }
    expect(semuaId.toSet().length, semuaId.length);
  });

  test('File cover setiap buku ada dengan huruf besar/kecil yang sama', () {
    // Nama file dibandingkan persis karena Android membedakan huruf besar dan kecil
    final List<String> namaFile = Directory('images/assets')
        .listSync()
        .map((file) => file.uri.pathSegments.last)
        .toList();

    for (Map<String, String> buku in semuaBukuLokal) {
      final String nama = buku['gambar']!.split('/').last;
      expect(namaFile, contains(nama), reason: 'Cover ${buku['judul']}');
    }
  });

  test('ambilBuku mengembalikan buku sesuai urutan id', () {
    final List<Map<String, String>> hasil = ambilBuku(['bumi', 'injustice-2']);
    expect(hasil[0]['judul'], 'Bumi');
    expect(hasil[1]['judul'], 'Injustice 2');
  });

  test('Buku khusus yang tidak ada di Open Library tersedia di data lokal', () {
    final Map<String, String> buku = ambilBuku(['whether-you-call-me-a-dragon']).first;
    expect(buku['judul'], "Whether You Call Me a Dragon or Not, I'm Going to Sleep");
    expect(buku['kategori'], 'Fantasi');
  });
}
