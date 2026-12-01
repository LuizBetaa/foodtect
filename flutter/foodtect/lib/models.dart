// Model data hasil dari backend /api/v1/detect-nutrition

double _d(dynamic v) => (v as num?)?.toDouble() ?? 0.0;

class Deteksi {
  final String kelas;
  final String nama;
  final double confidence;
  final List<double> bbox; // x1, y1, x2, y2 (piksel gambar asli)

  Deteksi({required this.kelas, required this.nama, required this.confidence, required this.bbox});

  factory Deteksi.fromJson(Map<String, dynamic> j) => Deteksi(
        kelas: j['kelas'] as String,
        nama: (j['nama'] ?? j['kelas']) as String,
        confidence: _d(j['confidence']),
        bbox: (j['bbox'] as List).map(_d).toList(),
      );
}

/// Nilai gizi per 100 g (TKPI 2020) untuk satu jenis bahan yang terdeteksi.
class GiziBahan {
  final String kelas;
  final String nama;
  final int jumlahTerdeteksi;
  final double kaloriKkal;
  final double karbohidratG;
  final double proteinG;

  GiziBahan({
    required this.kelas,
    required this.nama,
    required this.jumlahTerdeteksi,
    required this.kaloriKkal,
    required this.karbohidratG,
    required this.proteinG,
  });

  factory GiziBahan.fromJson(Map<String, dynamic> j) => GiziBahan(
        kelas: j['kelas'] as String,
        nama: (j['nama'] ?? j['kelas']) as String,
        jumlahTerdeteksi: (j['jumlah_terdeteksi'] as num).toInt(),
        kaloriKkal: _d(j['kalori_kkal']),
        karbohidratG: _d(j['karbohidrat_g']),
        proteinG: _d(j['protein_g']),
      );
}

class HasilAnalisis {
  final List<Deteksi> deteksi;
  final List<GiziBahan> gizi;
  final double lebarGambar;
  final double tinggiGambar;
  final double waktuProsesMs;

  HasilAnalisis({
    required this.deteksi,
    required this.gizi,
    required this.lebarGambar,
    required this.tinggiGambar,
    required this.waktuProsesMs,
  });

  factory HasilAnalisis.fromJson(Map<String, dynamic> j) => HasilAnalisis(
        deteksi: (j['deteksi'] as List).map((e) => Deteksi.fromJson(e as Map<String, dynamic>)).toList(),
        gizi: (j['gizi_per_bahan'] as List).map((e) => GiziBahan.fromJson(e as Map<String, dynamic>)).toList(),
        lebarGambar: _d(j['ukuran_gambar']['lebar']),
        tinggiGambar: _d(j['ukuran_gambar']['tinggi']),
        waktuProsesMs: _d(j['waktu_proses_ms']),
      );
}
