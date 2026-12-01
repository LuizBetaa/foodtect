import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

/// Riwayat pemindaian terakhir (disimpan di HP, maksimal 10).
class ItemRiwayat {
  final DateTime waktu;
  final int jumlahObjek;
  final List<String> bahan;

  ItemRiwayat({required this.waktu, required this.jumlahObjek, required this.bahan});

  Map<String, dynamic> toJson() => {
        'waktu': waktu.toIso8601String(),
        'jumlah_objek': jumlahObjek,
        'bahan': bahan,
      };

  factory ItemRiwayat.fromJson(Map<String, dynamic> j) => ItemRiwayat(
        waktu: DateTime.parse(j['waktu'] as String),
        jumlahObjek: (j['jumlah_objek'] as num?)?.toInt() ?? 0,
        bahan: (j['bahan'] as List).cast<String>(),
      );
}

class Riwayat {
  static const _kunci = 'riwayat_v2';

  static Future<List<ItemRiwayat>> ambil() async {
    final p = await SharedPreferences.getInstance();
    final s = p.getString(_kunci);
    if (s == null) return [];
    try {
      return (jsonDecode(s) as List).map((e) => ItemRiwayat.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> tambah(HasilAnalisis h) async {
    final daftar = await ambil();
    daftar.insert(
      0,
      ItemRiwayat(
        waktu: DateTime.now(),
        jumlahObjek: h.deteksi.length,
        bahan: h.gizi.map((g) => g.nama).toList(),
      ),
    );
    final p = await SharedPreferences.getInstance();
    await p.setString(_kunci, jsonEncode(daftar.take(10).map((e) => e.toJson()).toList()));
  }

  static Future<void> hapus() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_kunci);
  }
}
