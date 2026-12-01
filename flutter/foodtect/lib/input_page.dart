import 'dart:typed_data';
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

import 'api.dart';
import 'output_page.dart';
import 'riwayat.dart';
import 'tema.dart';

/// Menormalkan orientasi (EXIF) lalu menyimpan ulang sebagai JPG,
/// supaya gambar yang ditampilkan dan yang dikirim ke server sama persis.
Uint8List _normalkan(Uint8List bytes) {
  final g = img.decodeImage(bytes);
  if (g == null) throw Exception('Gambar tidak dapat dibaca');
  return Uint8List.fromList(img.encodeJpg(img.bakeOrientation(g), quality: 90));
}

Uint8List _putar(Uint8List bytes) {
  final g = img.decodeImage(bytes)!;
  return Uint8List.fromList(img.encodeJpg(img.copyRotate(g, angle: 90), quality: 90));
}

/// Modul Input (Gambar 3.14): pratinjau foto, putar foto, tombol "Analisis Makanan".
class InputPage extends StatefulWidget {
  final Uint8List bytesAwal;
  const InputPage({super.key, required this.bytesAwal});

  @override
  State<InputPage> createState() => _InputPageState();
}

class _InputPageState extends State<InputPage> {
  Uint8List? _foto;
  bool _sibuk = true;
  bool _menganalisis = false;
  String _status = 'Menyiapkan foto…';

  @override
  void initState() {
    super.initState();
    _siapkan();
  }

  Future<void> _siapkan() async {
    try {
      final b = await compute(_normalkan, widget.bytesAwal);
      if (mounted) setState(() { _foto = b; _sibuk = false; });
    } catch (e) {
      if (mounted) setState(() { _sibuk = false; _status = 'Foto tidak dapat dibaca: $e'; });
    }
  }

  Future<void> _putarFoto() async {
    if (_foto == null) return;
    setState(() { _sibuk = true; _status = 'Memutar foto…'; });
    final b = await compute(_putar, _foto!);
    if (mounted) setState(() { _foto = b; _sibuk = false; });
  }

  Future<void> _analisis() async {
    if (_foto == null) return;
    setState(() { _sibuk = true; _menganalisis = true; });
    try {
      final hasil = await Api.analisis(_foto!);
      await Riwayat.tambah(hasil);
      if (!mounted) return;
      setState(() { _sibuk = false; _menganalisis = false; });
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => OutputPage(foto: _foto!, hasil: hasil)));
    } catch (e) {
      if (!mounted) return;
      setState(() { _sibuk = false; _menganalisis = false; });
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: W.kartu,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          icon: const Icon(Icons.wifi_off_rounded, color: W.merahLembut),
          title: const Text('Gagal menganalisis'),
          content: Text(
            'Tidak dapat terhubung ke server atau terjadi kesalahan.\n\n'
            'Pastikan server di laptop sudah berjalan, HP dan laptop di WiFi yang sama, '
            'dan alamat server di menu pengaturan (⚙) sudah benar.\n\nDetail: $e',
            style: const TextStyle(fontSize: 13.5, height: 1.45),
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: barJudul(context, 'Pratinjau Foto'),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Container(
                    width: double.infinity,
                    color: const Color(0xFFE9ECE7),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (_foto != null)
                          Image.memory(_foto!, fit: BoxFit.contain)
                        else
                          Center(
                            child: _sibuk
                                ? const CircularProgressIndicator(color: W.hijau)
                                : Padding(padding: const EdgeInsets.all(24), child: Text(_status, textAlign: TextAlign.center)),
                          ),
                        if (_foto != null && _sibuk) _Muat(menganalisis: _menganalisis, status: _status),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.screen_rotation_alt_rounded, size: 15, color: W.redup),
                const SizedBox(width: 6),
                Text('Pastikan foto tegak sebelum dianalisis', style: Theme.of(context).textTheme.bodySmall),
              ]),
              const SizedBox(height: 14),
              Row(
                children: [
                  SizedBox(
                    width: 112,
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: _sibuk || _foto == null ? null : _putarFoto,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: W.teks,
                        backgroundColor: W.kartu,
                        side: const BorderSide(color: W.garis),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: const Icon(Icons.rotate_right_rounded),
                      label: const Text('Putar', style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: FilledButton.icon(
                        onPressed: _sibuk || _foto == null ? null : _analisis,
                        style: FilledButton.styleFrom(
                          backgroundColor: W.hijau,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        icon: const Icon(Icons.search_rounded),
                        label: const Text('Analisis Makanan', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lapisan buram di atas foto saat foto diproses atau dianalisis.
class _Muat extends StatelessWidget {
  final bool menganalisis;
  final String status;
  const _Muat({required this.menganalisis, required this.status});

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
      child: Container(
        color: const Color(0xB8F5F6F3),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 46,
              height: 46,
              child: CircularProgressIndicator(strokeWidth: 3.5, color: W.hijau, backgroundColor: W.hijauMuda),
            ),
            const SizedBox(height: 16),
            Text(menganalisis ? 'Menganalisis makanan…' : status,
                style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, color: W.teks)),
            if (menganalisis) ...[
              const SizedBox(height: 4),
              Text('Mengenali bahan dengan model RT-DETR', style: Theme.of(context).textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}
