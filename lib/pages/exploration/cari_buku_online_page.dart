import 'package:flutter/material.dart';

// Menampilkan cover buku dari folder assets atau internet (dipakai di banyak halaman)
Widget coverBuku(String url, double lebar, double tinggi) {
  final Widget gambarKosong = Container(
    width: lebar,
    height: tinggi,
    color: const Color(0xffE8EEFF),
    child: const Icon(Icons.menu_book, color: Color(0xff3164ff)),
  );

  if (url.isEmpty) {
    return gambarKosong;
  }

  if (url.startsWith('images/')) {
    return Image.asset(url, width: lebar, height: tinggi, fit: BoxFit.cover);
  }

  return Image.network(
    url,
    width: lebar,
    height: tinggi,
    fit: BoxFit.cover,
    errorBuilder: (context, error, stackTrace) => gambarKosong,
  );
}
