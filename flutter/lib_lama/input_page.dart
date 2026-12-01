import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

import 'api.dart';
import 'output_page.dart';
import 'riwayat.dart';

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
  String _status = 'Menyiapkan foto...';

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
    setState(() { _sibuk = true; _status = 'Memutar foto...'; });
    final b = await compute(_putar, _foto!);
    if (mounted) setState(() { _foto = b; _sibuk = false; });
  }

  Future<void> _analisis() async {
    if (_foto == null) return;
    setState(() { _sibuk = true; _status = 'Menganalisis makanan...'; });
    try {
      final hasil = await Api.analisis(_foto!);
      await Riwayat.tambah(hasil);
      if (!mounted) return;
      setState(() => _sibuk = false);
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => OutputPage(foto: _foto!, hasil: hasil)));
    } catch (e) {
      if (!mounted) return;
      setState(() => _sibuk = false);
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Gagal menganalisis'),
          content: Text('Tidak dapat terhubung ke server atau terjadi kesalahan.\n\n'
              'Pastikan server di laptop sudah berjalan, HP dan laptop di WiFi yang sama, '
              'dan alamat server di menu pengaturan sudah benar.\n\nDetail: $e'),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pratinjau Foto')),
      body: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.black12, borderRadius: BorderRadius.circular(12)),
              child: _foto == null
                  ? Center(child: _sibuk ? const CircularProgressIndicator() : Text(_status))
                  : ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.memory(_foto!, fit: BoxFit.contain)),
            ),
          ),
          if (_sibuk && _foto != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                const SizedBox(width: 12),
                Text(_status),
              ]),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Row(
              children: [
                OutlinedButton.icon(
                  onPressed: _sibuk || _foto == null ? null : _putarFoto,
                  icon: const Icon(Icons.rotate_right),
                  label: const Text('Putar'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _sibuk || _foto == null ? null : _analisis,
                    icon: const Icon(Icons.search),
                    label: const Padding(padding: EdgeInsets.symmetric(vertical: 14), child: Text('Analisis Makanan')),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
