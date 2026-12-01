import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'api.dart';
import 'input_page.dart';
import 'riwayat.dart';

/// Modul Home (Gambar 3.13): judul, panduan memotret, tombol kamera & galeri, riwayat terakhir.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _picker = ImagePicker();
  List<ItemRiwayat> _riwayat = [];

  @override
  void initState() {
    super.initState();
    _muatRiwayat();
  }

  Future<void> _muatRiwayat() async {
    final r = await Riwayat.ambil();
    if (mounted) setState(() => _riwayat = r);
  }

  Future<void> _ambilFoto(ImageSource sumber) async {
    try {
      final f = await _picker.pickImage(source: sumber, maxWidth: 1920, maxHeight: 1920, imageQuality: 90);
      if (f == null || !mounted) return;
      final bytes = await f.readAsBytes();
      if (!mounted) return;
      await Navigator.push(context, MaterialPageRoute(builder: (_) => InputPage(bytesAwal: bytes)));
      _muatRiwayat();
    } catch (e) {
      _pesan('Gagal membuka ${sumber == ImageSource.camera ? 'kamera' : 'galeri'}: $e');
    }
  }

  void _pesan(String s) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));

  Future<void> _aturServer() async {
    final ctrl = TextEditingController(text: await Api.ambilUrl());
    if (!mounted) return;
    String status = '';
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Alamat Server'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Isi dengan alamat yang muncul saat server dijalankan di laptop.'),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'http://192.168.1.10:8000'),
              ),
              if (status.isNotEmpty) ...[const SizedBox(height: 12), Text(status)],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                await Api.simpanUrl(ctrl.text);
                setD(() => status = 'Menghubungi server...');
                try {
                  final s = await Api.cekServer();
                  setD(() => status = '✅ $s');
                } catch (e) {
                  setD(() => status = '❌ Tidak terhubung. Pastikan HP dan laptop di WiFi yang sama.');
                }
              },
              child: const Text('Tes Koneksi'),
            ),
            FilledButton(
              onPressed: () async {
                await Api.simpanUrl(ctrl.text);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Deteksi Gizi Makanan'),
        actions: [IconButton(onPressed: _aturServer, icon: const Icon(Icons.settings), tooltip: 'Alamat server')],
      ),
      body: RefreshIndicator(
        onRefresh: _muatRiwayat,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Kenali bahan makanan dan kandungan gizinya dari satu foto.', style: tema.textTheme.titleMedium),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tips memotret', style: tema.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const _Tips('Foto dari atas atau sedikit miring, seluruh piring terlihat.'),
                    const _Tips('Gunakan cahaya yang cukup, hindari bayangan gelap.'),
                    const _Tips('Jangan terlalu jauh agar potongan bahan terlihat jelas.'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _ambilFoto(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera),
                    label: const Padding(padding: EdgeInsets.symmetric(vertical: 14), child: Text('Kamera')),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _ambilFoto(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Padding(padding: EdgeInsets.symmetric(vertical: 14), child: Text('Galeri')),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: Text('Riwayat pemindaian terakhir', style: tema.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold))),
                if (_riwayat.isNotEmpty)
                  TextButton(
                    onPressed: () async {
                      await Riwayat.hapus();
                      _muatRiwayat();
                    },
                    child: const Text('Hapus'),
                  ),
              ],
            ),
            if (_riwayat.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Belum ada pemindaian.'),
              )
            else
              ..._riwayat.map((r) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.restaurant),
                      title: Text(r.bahan.isEmpty ? 'Tidak ada bahan terdeteksi' : r.bahan.join(', ')),
                      subtitle: Text(
                          '${r.jumlahObjek} objek terdeteksi\n'
                          '${_tgl(r.waktu)}'),
                      isThreeLine: true,
                    ),
                  )),
          ],
        ),
      ),
    );
  }

  String _tgl(DateTime t) {
    String dua(int n) => n.toString().padLeft(2, '0');
    return '${dua(t.day)}/${dua(t.month)}/${t.year} ${dua(t.hour)}:${dua(t.minute)}';
  }
}

class _Tips extends StatelessWidget {
  final String teks;
  const _Tips(this.teks);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [const Text('•  '), Expanded(child: Text(teks))],
        ),
      );
}
