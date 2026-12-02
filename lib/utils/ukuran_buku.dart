import 'package:flutter/material.dart';

// Ukuran cover buku yang dipakai bersama agar tampilan konsisten di semua halaman.

// Perbandingan lebar dibanding tinggi cover buku
const double rasioCover = 0.70;

// Batas lebar satu cover agar tidak terlalu besar di layar lebar
const double lebarMaksCover = 140;

// Lebar maksimal satu baris berisi 4 cover beserta jarak antar cover
double lebarMaksBarisBuku(double jarak) {
  return lebarMaksCover * 4 + jarak * 3;
}

// Baris untuk 4 buku, di HP selebar layar dan di layar lebar cover berhenti membesar
class BarisBuku extends StatelessWidget {
  final double jarak;
  final List<Widget> children;

  const BarisBuku({
    super.key,
    required this.jarak,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: lebarMaksBarisBuku(jarak)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }
}
