import 'package:flutter/material.dart';

/// Warna kotak pembatas untuk setiap kelas.
const Map<String, Color> warnaKelas = {
  'almond': Color(0xFF8D6E63),
  'daging_ayam': Color(0xFFE65100),
  'kentang': Color(0xFFF9A825),
  'mete': Color(0xFF6D4C41),
  'tahu': Color(0xFF00897B),
  'telur': Color(0xFFFFB300),
  'tempe': Color(0xFF5D4037),
  'timun': Color(0xFF43A047),
  'tomat': Color(0xFFD32F2F),
  'wortel': Color(0xFFFF7043),
};

Color warnaUntuk(String kelas) => warnaKelas[kelas] ?? Colors.blue;
