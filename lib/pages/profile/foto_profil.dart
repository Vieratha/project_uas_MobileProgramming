import 'dart:convert';
import 'package:flutter/material.dart';

// Foto profil bulat untuk halaman Profil dan Informasi Akun
Widget fotoProfilBulat(String fotoBase64, double ukuran) {
  return Container(
    width: ukuran,
    height: ukuran,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.grey,
    ),
    child: ClipOval(
      // Foto disimpan dalam bentuk teks, jika kosong dipakai gambar default
      child: fotoBase64.isNotEmpty
          ? Image.memory(
              base64Decode(fotoBase64),
              fit: BoxFit.cover,
            )
          : Image.asset(
              'images/assets/uriel.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Icon(
                  Icons.person,
                  size: ukuran * 0.7,
                  color: Colors.white,
                );
              },
            ),
    ),
  );
}
