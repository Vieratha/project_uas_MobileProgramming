// Smoke test sederhana: memastikan aplikasi bisa dibuka dan halaman Welcome tampil.
// Sumber pola: file test bawaan template Flutter (testWidgets, pumpWidget, expect).
import 'package:flutter_test/flutter_test.dart';

import 'package:project_uas/main.dart';

void main() {
  testWidgets('Halaman Welcome tampil saat aplikasi dibuka', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Selamat Datang di Libra Mobile'), findsOneWidget);
    expect(find.text('Masuk (Log In)'), findsOneWidget);
    expect(find.text('Daftar (Sign Up)'), findsOneWidget);
  });
}
