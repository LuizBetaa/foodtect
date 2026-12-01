import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'warna.dart';
import 'models.dart';

/// Modul Output (Gambar 3.15): foto + kotak pembatas dan kandungan gizi per 100 g setiap bahan.
class OutputPage extends StatelessWidget {
  final Uint8List foto;
  final HasilAnalisis hasil;
  const OutputPage({super.key, required this.foto, required this.hasil});

  String _f(double v, [int d = 1]) => v.toStringAsFixed(d);

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final kosong = hasil.deteksi.isEmpty;
    final rasio = hasil.lebarGambar > 0 && hasil.tinggiGambar > 0 ? hasil.lebarGambar / hasil.tinggiGambar : 1.0;

    return Scaffold(
      appBar: AppBar(title: const Text('Hasil Analisis')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Foto dengan kotak pembatas
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: rasio,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.memory(foto, fit: BoxFit.fill),
                  CustomPaint(painter: _KotakPainter(hasil)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            kosong
                ? 'Tidak ada bahan makanan yang terdeteksi (keyakinan ≥ 50%).'
                : '${hasil.deteksi.length} objek terdeteksi · waktu proses ${_f(hasil.waktuProsesMs / 1000, 2)} detik',
            style: tema.textTheme.bodySmall,
          ),
          const SizedBox(height: 16),

          // Kandungan gizi per bahan (nilai TKPI 2020 per 100 g)
          if (!kosong) ...[
            Text('Kandungan Gizi per 100 g', style: tema.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...hasil.gizi.map((g) => Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Container(width: 12, height: 12, color: warnaUntuk(g.kelas)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(g.nama, style: tema.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                          ),
                          Text('${g.jumlahTerdeteksi} terdeteksi', style: tema.textTheme.bodySmall),
                        ]),
                        const SizedBox(height: 10),
                        Row(children: [
                          Expanded(child: _Nilai('Kalori', '${_f(g.kaloriKkal)} kkal')),
                          Expanded(child: _Nilai('Karbohidrat', '${_f(g.karbohidratG)} g')),
                          Expanded(child: _Nilai('Protein', '${_f(g.proteinG)} g')),
                        ]),
                      ],
                    ),
                  ),
                )),
            const SizedBox(height: 16),
            Text('Objek Terdeteksi', style: tema.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: hasil.deteksi
                  .map((d) => Chip(
                        avatar: CircleAvatar(backgroundColor: warnaUntuk(d.kelas), radius: 6),
                        label: Text('${d.nama} ${(d.confidence * 100).toStringAsFixed(0)}%'),
                      ))
                  .toList(),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            'Nilai gizi adalah kandungan per 100 g bahan menurut Tabel Komposisi Pangan Indonesia (TKPI) 2020.',
            style: tema.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.home),
            label: const Text('Kembali ke Beranda'),
          ),
        ],
      ),
    );
  }
}

class _Nilai extends StatelessWidget {
  final String judul, nilai;
  const _Nilai(this.judul, this.nilai);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(judul, style: t.bodyMedium),
        Text(nilai, style: t.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }
}

/// Menggambar kotak pembatas, nama bahan, dan persentase keyakinan di atas foto.
class _KotakPainter extends CustomPainter {
  final HasilAnalisis hasil;
  _KotakPainter(this.hasil);

  @override
  void paint(Canvas canvas, Size size) {
    if (hasil.lebarGambar <= 0) return;
    final sx = size.width / hasil.lebarGambar;
    final sy = size.height / hasil.tinggiGambar;
    for (final d in hasil.deteksi) {
      final warna = warnaUntuk(d.kelas);
      final rect = Rect.fromLTRB(d.bbox[0] * sx, d.bbox[1] * sy, d.bbox[2] * sx, d.bbox[3] * sy);
      canvas.drawRect(rect, Paint()
        ..color = warna
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5);

      final tp = TextPainter(
        text: TextSpan(
          text: ' ${d.nama} ${(d.confidence * 100).toStringAsFixed(0)}% ',
          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      var y = rect.top - tp.height;
      if (y < 0) y = rect.top;
      var x = rect.left;
      if (x + tp.width > size.width) x = size.width - tp.width;
      canvas.drawRect(Rect.fromLTWH(x, y, tp.width, tp.height), Paint()..color = warna);
      tp.paint(canvas, Offset(x, y));
    }
  }

  @override
  bool shouldRepaint(covariant _KotakPainter old) => old.hasil != hasil;
}
