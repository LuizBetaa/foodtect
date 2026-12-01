import 'package:flutter/material.dart';

/// Warna kalem untuk kotak pembatas dan kartu setiap kelas bahan.
const Map<String, Color> warnaKelas = {
  'almond': Color(0xFFA07855),
  'daging_ayam': Color(0xFFC98A4B),
  'kentang': Color(0xFFBF9A3A),
  'mete': Color(0xFF8C7A5B),
  'tahu': Color(0xFF5F928A),
  'telur': Color(0xFFD0A04A),
  'tempe': Color(0xFF94744F),
  'timun': Color(0xFF6F9A73),
  'tomat': Color(0xFFC2665A),
  'wortel': Color(0xFFD08454),
};

Color warnaUntuk(String kelas) => warnaKelas[kelas] ?? const Color(0xFF5F7F95);

/// Versi sangat muda dari warna kelas (untuk latar ikon kecil).
Color warnaMuda(String kelas) => Color.lerp(warnaUntuk(kelas), Colors.white, 0.84)!;
