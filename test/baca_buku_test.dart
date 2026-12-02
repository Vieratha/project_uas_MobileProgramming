// Tes data halaman Baca Buku: ID progres dan isi bab.
import 'package:flutter_test/flutter_test.dart';

import 'package:project_uas/data/isi_bacaan.dart';
import 'package:project_uas/pages/detail/bacaNovelPage.dart';

void main() {
  test('ID baca buku API dan buku lokal tidak bisa tertukar', () {
    expect(idBaca('/works/OL123W'), 'api:/works/OL123W');
    expect(idBaca('rumah-lebah'), 'local:rumah-lebah');
    // Buku lokal dan API dengan nama mirip tetap punya ID berbeda
    expect(idBaca('atomic-habits') == idBaca('/works/atomic-habits'), false);
  });

  test('Isi bacaan punya 5 bab yang masing-masing berisi judul dan paragraf', () {
    expect(isiBacaan.length, 5);
    for (Map<String, dynamic> bab in isiBacaan) {
      expect((bab['judul'] as String).isNotEmpty, true);
      expect((bab['paragraf'] as List).isNotEmpty, true);
    }
  });

  test('Buku naga memakai isi Prolog dan Bab 1 sendiri, buku lain memakai isi umum', () {
    final List<Map<String, dynamic>> isiNaga =
        ambilIsiBacaan('whether-you-call-me-a-dragon');
    expect(isiNaga.length, 5);
    expect(isiNaga.first['judul'], 'Prolog');
    expect(ambilIsiBacaan('rumah-lebah'), isiBacaan);
  });
}
