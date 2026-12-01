import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'models.dart';
import 'tema.dart';
import 'warna.dart';

/// Modul Output (Gambar 3.15): foto + kotak pembatas, persentase keyakinan,
/// dan kandungan gizi per 100 g setiap bahan (TKPI 2020).
class OutputPage extends StatelessWidget {
  final Uint8List foto;
  final HasilAnalisis hasil;
  const OutputPage({super.key, required this.foto, required this.hasil});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final kosong = hasil.deteksi.isEmpty;
    final rasio = hasil.lebarGambar > 0 && hasil.tinggiGambar > 0 ? hasil.lebarGambar / hasil.tinggiGambar : 1.0;
    final detik = angkaId(hasil.waktuProsesMs / 1000, desimal: 2);

    return Scaffold(
      appBar: barJudul(context, 'Hasil Analisis'),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            // Foto dengan kotak pembatas
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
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
            const SizedBox(height: 14),

            if (kosong)
              _KartuKosong()
            else ...[
              // Ringkasan
              Row(children: [
                Expanded(child: _Ringkas(nilai: '${hasil.gizi.length}', label: 'bahan dikenali')),
                const SizedBox(width: 8),
                Expanded(child: _Ringkas(nilai: '${hasil.deteksi.length}', label: 'objek')),
                const SizedBox(width: 8),
                Expanded(child: _Ringkas(nilai: '$detik dtk', label: 'waktu proses')),
              ]),
              const SizedBox(height: 22),
              Text('Bahan & gizi per 100 g', style: t.titleMedium),
              const SizedBox(height: 10),
              ...hasil.gizi.map((g) {
                final objek = hasil.deteksi.where((d) => d.kelas == g.kelas).toList();
                final rata = objek.isEmpty
                    ? 0.0
                    : objek.map((d) => d.confidence).reduce((a, b) => a + b) / objek.length;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _KartuBahan(gizi: g, keyakinan: rata, jumlahObjek: objek.length),
                );
              }),
              const SizedBox(height: 4),
              Text('Keyakinan setiap objek', style: t.titleMedium),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: hasil.deteksi.map((d) => _ChipObjek(d)).toList(),
              ),
            ],
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(Icons.info_outline_rounded, size: 15, color: W.redup),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Nilai gizi adalah kandungan per 100 g bahan menurut Tabel Komposisi Pangan Indonesia '
                    '(TKPI) 2020, bukan perhitungan porsi pada foto. Hanya objek dengan keyakinan ≥ 50% yang ditampilkan.',
                    style: t.bodySmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: () => Navigator.pop(context),
                style: FilledButton.styleFrom(
                  backgroundColor: W.hijau,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.home_outlined),
                label: const Text('Kembali ke Beranda', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Ringkas extends StatelessWidget {
  final String nilai, label;
  const _Ringkas({required this.nilai, required this.label});

  @override
  Widget build(BuildContext context) => Kartu(
        radius: 14,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(nilai, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: W.teks)),
          Text(label, style: const TextStyle(fontSize: 11.5, color: W.redup)),
        ]),
      );
}

class _KartuKosong extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Kartu(
        child: Column(children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(color: W.abuLembut, borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.no_food_outlined, color: W.redup, size: 26),
          ),
          const SizedBox(height: 12),
          const Text('Tidak ada bahan yang dikenali',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: W.teks)),
          const SizedBox(height: 6),
          Text(
            'Foto ini tidak memuat 10 bahan yang dikenali aplikasi, atau keyakinan model di bawah 50%. '
            'Coba foto ulang dari atas dengan cahaya yang cukup.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ]),
      );
}

class _KartuBahan extends StatelessWidget {
  final GiziBahan gizi;
  final double keyakinan;
  final int jumlahObjek;
  const _KartuBahan({required this.gizi, required this.keyakinan, required this.jumlahObjek});

  @override
  Widget build(BuildContext context) {
    final warna = warnaUntuk(gizi.kelas);
    final persen = (keyakinan * 100).round();
    return Kartu(
      radius: 18,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(color: warnaMuda(gizi.kelas), borderRadius: BorderRadius.circular(10)),
              child: Center(
                child: Container(width: 12, height: 12, decoration: BoxDecoration(color: warna, shape: BoxShape.circle)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(gizi.nama, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, color: W.teks)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: W.hijauMuda, borderRadius: BorderRadius.circular(20)),
              child: Text('$jumlahObjek objek',
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: W.hijauTua)),
            ),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            SizedBox(
              width: 76,
              child: Text(jumlahObjek > 1 ? 'Keyakinan\n(rata-rata)' : 'Keyakinan',
                  style: const TextStyle(fontSize: 11.5, color: W.redup, height: 1.2)),
            ),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: keyakinan.clamp(0.0, 1.0).toDouble(),
                  minHeight: 7,
                  color: warna,
                  backgroundColor: W.trek,
                ),
              ),
            ),
            SizedBox(
              width: 44,
              child: Text('$persen%',
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: W.teks)),
            ),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _Nilai(judul: 'Kalori', nilai: angkaId(gizi.kaloriKkal), satuan: 'kkal')),
            const SizedBox(width: 8),
            Expanded(child: _Nilai(judul: 'Karbohidrat', nilai: angkaId(gizi.karbohidratG), satuan: 'g')),
            const SizedBox(width: 8),
            Expanded(child: _Nilai(judul: 'Protein', nilai: angkaId(gizi.proteinG), satuan: 'g')),
          ]),
        ],
      ),
    );
  }
}

class _Nilai extends StatelessWidget {
  final String judul, nilai, satuan;
  const _Nilai({required this.judul, required this.nilai, required this.satuan});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(color: W.abuLembut, borderRadius: BorderRadius.circular(12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(judul, style: const TextStyle(fontSize: 11, color: W.redup)),
          const SizedBox(height: 2),
          Text.rich(TextSpan(children: [
            TextSpan(text: nilai, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: W.teks)),
            TextSpan(text: ' $satuan', style: const TextStyle(fontSize: 11, color: W.redup)),
          ])),
        ]),
      );
}

class _ChipObjek extends StatelessWidget {
  final Deteksi d;
  const _ChipObjek(this.d);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: W.kartu,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: W.garis),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: warnaUntuk(d.kelas), shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text('${d.nama} ${(d.confidence * 100).round()}%', style: const TextStyle(fontSize: 12, color: W.teks)),
        ]),
      );
}

/// Menggambar kotak pembatas bersudut bulat dan label berbentuk pil di atas foto.
class _KotakPainter extends CustomPainter {
  final HasilAnalisis hasil;
  _KotakPainter(this.hasil);

  @override
  void paint(Canvas canvas, Size size) {
    if (hasil.lebarGambar <= 0) return;
    final sx = size.width / hasil.lebarGambar;
    final sy = size.height / hasil.tinggiGambar;
    final banyak = hasil.deteksi.length > 25; // label diperkecil kalau objek sangat banyak
    for (final d in hasil.deteksi) {
      final warna = warnaUntuk(d.kelas);
      final rect = Rect.fromLTRB(d.bbox[0] * sx, d.bbox[1] * sy, d.bbox[2] * sx, d.bbox[3] * sy);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        Paint()
          ..color = warna
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: '${d.nama} ${(d.confidence * 100).round()}%',
          style: TextStyle(color: Colors.white, fontSize: banyak ? 8.5 : 10.5, fontWeight: FontWeight.w600),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final w = tp.width + 10, h = tp.height + 5;
      var y = rect.top - h - 2;
      if (y < 0) y = rect.top + 2;
      var x = rect.left;
      if (x + w > size.width) x = size.width - w;
      if (x < 0) x = 0;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), const Radius.circular(6)),
        Paint()..color = warna,
      );
      tp.paint(canvas, Offset(x + 5, y + 2.5));
    }
  }

  @override
  bool shouldRepaint(covariant _KotakPainter old) => old.hasil != hasil;
}
