import 'package:flutter/material.dart';

import 'tema.dart';
import 'warna.dart';

/// Halaman Tentang: identitas aplikasi, penyusun, dosen pembimbing, bahan yang dikenali, dan batasannya.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  static const _penyusun = [
    ['Nama', 'Luis Fernando'],
    ['NIM', '535220116'],
    ['Dosen pembimbing', 'Dra. Chairisni Lubis, M.Kom.'],
    ['Program studi', 'Teknik Informatika'],
    ['Fakultas', 'Teknologi Informasi'],
    ['Universitas', 'Universitas Tarumanagara'],
    ['Tahun', '2026'],
  ];

  static const _teknis = [
    ['Metode deteksi', 'RT-DETR-L (Real-Time Detection Transformer)'],
    ['Dataset latih', '2.029 citra, 10 kelas bahan'],
    ['Data gizi', 'TKPI 2020, per 100 g bahan'],
    ['Teknologi', 'Flutter (aplikasi), FastAPI (server)'],
  ];

  static const _bahan = [
    ['almond', 'Almond'],
    ['daging_ayam', 'Daging ayam'],
    ['mete', 'Kacang mete'],
    ['kentang', 'Kentang'],
    ['tahu', 'Tahu'],
    ['telur', 'Telur'],
    ['tempe', 'Tempe'],
    ['timun', 'Timun'],
    ['tomat', 'Tomat'],
    ['wortel', 'Wortel'],
  ];

  static const _belum = [
    'Tempe yang dimasak kecap, dibuat orek, atau dibumbui hingga warnanya berubah',
    'Telur dadar, telur orak-arik, telur puyuh, dan telur bebek',
    'Kacang mete dan almond yang sudah dibelah, diiris, atau dihaluskan',
    'Bahan di luar 10 kelas di atas, misalnya ikan, nasi, atau sayuran hijau',
  ];

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: barJudul(context, 'Tentang'),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            // Kepala: ikon, nama, versi
            Center(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: const [BoxShadow(color: Color(0x404E7A64), blurRadius: 18, offset: Offset(0, 6))],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Image.asset('assets/ikon/ikon_foodtect.png', width: 84, height: 84),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(namaAplikasi, textAlign: TextAlign.center, style: t.headlineSmall?.copyWith(fontSize: 22)),
            const SizedBox(height: 2),
            Text(subjudulAplikasi, textAlign: TextAlign.center, style: t.bodyMedium?.copyWith(color: W.redup)),
            const SizedBox(height: 2),
            Text('Versi $versiAplikasi', textAlign: TextAlign.center, style: t.bodySmall),
            const SizedBox(height: 16),
            Text(
              'FoodTect (food detector) mengenali bahan makanan pada foto makanan siap saji menggunakan metode '
              'RT-DETR. Setiap bahan yang dikenali ditandai dengan kotak dan dilengkapi informasi gizi per 100 gram.',
              textAlign: TextAlign.center,
              style: t.bodyMedium?.copyWith(fontSize: 13.5),
            ),
            const SizedBox(height: 22),

            const _Label('Penyusun'),
            _Grup(baris: _penyusun),
            const SizedBox(height: 18),

            const _Label('Bahan yang dikenali'),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _bahan
                  .map((b) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: W.kartu,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: W.garis),
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(color: warnaUntuk(b[0]), shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 6),
                          Text(b[1], style: const TextStyle(fontSize: 12.5, color: W.teks)),
                        ]),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 18),

            const _Label('Belum dapat dikenali'),
            Kartu(
              radius: 18,
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
              child: Column(
                children: _belum
                    .map((s) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 2),
                              child: Icon(Icons.remove_circle_outline_rounded, size: 15, color: W.redup),
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(s, style: const TextStyle(fontSize: 12.5, height: 1.45, color: W.teks))),
                          ]),
                        ))
                    .toList(),
              ),
            ),
            const SizedBox(height: 18),

            const _Label('Informasi teknis'),
            _Grup(baris: _teknis),
            const SizedBox(height: 22),
            Text(
              'Dibuat sebagai bagian dari skripsi Program Studi Teknik Informatika, '
              'Fakultas Teknologi Informasi, Universitas Tarumanagara.',
              textAlign: TextAlign.center,
              style: t.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String teks;
  const _Label(this.teks);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(teks.toUpperCase(),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: W.redup, letterSpacing: 0.5)),
      );
}

class _Grup extends StatelessWidget {
  final List<List<String>> baris;
  const _Grup({required this.baris});

  @override
  Widget build(BuildContext context) => Kartu(
        radius: 18,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        child: Column(children: [
          for (var i = 0; i < baris.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 11),
              decoration: BoxDecoration(
                border: i < baris.length - 1 ? const Border(bottom: BorderSide(color: Color(0xFFF0F1EE))) : null,
              ),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(width: 118, child: Text(baris[i][0], style: const TextStyle(fontSize: 13, color: W.redup))),
                Expanded(
                  child: Text(baris[i][1],
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: W.teks)),
                ),
              ]),
            ),
        ]),
      );
}
