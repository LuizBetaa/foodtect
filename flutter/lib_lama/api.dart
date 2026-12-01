import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

/// Komunikasi dengan server backend FastAPI.
class Api {
  static const _kunciUrl = 'server_url';
  static const urlBawaan = 'http://192.168.1.10:8000';

  static Future<String> ambilUrl() async {
    final p = await SharedPreferences.getInstance();
    return p.getString(_kunciUrl) ?? urlBawaan;
  }

  static Future<void> simpanUrl(String url) async {
    var u = url.trim();
    if (u.isNotEmpty && !u.startsWith('http')) u = 'http://$u';
    while (u.endsWith('/')) {
      u = u.substring(0, u.length - 1);
    }
    final p = await SharedPreferences.getInstance();
    await p.setString(_kunciUrl, u);
  }

  /// Mengecek apakah server dapat dihubungi.
  static Future<String> cekServer() async {
    final url = await ambilUrl();
    final r = await http.get(Uri.parse('$url/api/v1/health')).timeout(const Duration(seconds: 8));
    if (r.statusCode != 200) throw Exception('Server menjawab kode ${r.statusCode}');
    final j = jsonDecode(r.body) as Map<String, dynamic>;
    return 'Terhubung (${j['device']}), ${(j['kelas'] as List).length} kelas';
  }

  /// Mengirim foto ke server dan mengembalikan hasil deteksi + gizi.
  static Future<HasilAnalisis> analisis(Uint8List jpg) async {
    final url = await ambilUrl();
    final req = http.MultipartRequest('POST', Uri.parse('$url/api/v1/detect-nutrition'))
      ..files.add(http.MultipartFile.fromBytes('file', jpg, filename: 'foto.jpg'));
    final streamed = await req.send().timeout(const Duration(seconds: 60));
    final body = await streamed.stream.bytesToString();
    if (streamed.statusCode != 200) {
      String pesan = body;
      try {
        pesan = (jsonDecode(body) as Map<String, dynamic>)['detail'].toString();
      } catch (_) {}
      throw Exception('Server error ${streamed.statusCode}: $pesan');
    }
    return HasilAnalisis.fromJson(jsonDecode(body) as Map<String, dynamic>);
  }
}
