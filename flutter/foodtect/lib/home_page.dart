import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'about_page.dart';
import 'api.dart';
import 'input_page.dart';
import 'riwayat.dart';
import 'tema.dart';

/// Modul Home (Gambar 3.13): judul, tombol kamera & galeri, tips memotret, riwayat terakhir.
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

  Future<void> _hapusRiwayat() async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: W.kartu,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Hapus riwayat?'),
        content: const Text('Semua riwayat pemindaian di HP ini akan dihapus.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: W.merahLembut),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ya == true) {
      await Riwayat.hapus();
      _muatRiwayat();
    }
  }

  Future<void> _aturServer() async {
    final ctrl = TextEditingController(text: await Api.ambilUrl());
    if (!mounted) return;
    String status = '';
    bool? berhasil;
    bool menghubungi = false;
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          backgroundColor: W.kartu,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: const Text('Alamat Server'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Isi dengan alamat yang muncul saat server dijalankan di laptop.',
                  style: Theme.of(ctx).textTheme.bodySmall),
              const SizedBox(height: 14),
              TextField(
                controller: ctrl,
                keyboardType: TextInputType.url,
                autocorrect: false,
                decoration: InputDecoration(
                  hintText: 'http://192.168.1.10:8000',
                  prefixIcon: const Icon(Icons.dns_outlined, size: 20),
                  filled: true,
                  fillColor: W.abuLembut,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: W.garis)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: W.garis)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: W.hijau, width: 1.5)),
                ),
              ),
              if (menghubungi || status.isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: berhasil == null ? W.abuLembut : (berhasil! ? W.hijauMuda : const Color(0xFFF8EAE8)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(children: [
                    if (menghubungi)
                      const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: W.hijau))
                    else
                      Icon(berhasil! ? Icons.check_circle_rounded : Icons.error_outline_rounded,
                          size: 18, color: berhasil! ? W.hijau : W.merahLembut),
                    const SizedBox(width: 10),
                    Expanded(child: Text(menghubungi ? 'Menghubungi server…' : status, style: const TextStyle(fontSize: 13))),
                  ]),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: menghubungi
                  ? null
                  : () async {
                      await Api.simpanUrl(ctrl.text);
                      setD(() {
                        menghubungi = true;
                        berhasil = null;
                      });
                      try {
                        final s = await Api.cekServer();
                        setD(() {
                          berhasil = true;
                          status = s;
                        });
                      } catch (e) {
                        setD(() {
                          berhasil = false;
                          status = 'Tidak terhubung. Pastikan server berjalan dan HP serta laptop di WiFi yang sama.';
                        });
                      }
                      setD(() => menghubungi = false);
                    },
              child: const Text('Tes Koneksi'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: W.hijau),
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
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: W.hijau,
          onRefresh: _muatRiwayat,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              // Judul + tombol Tentang & Pengaturan server
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(namaAplikasi, style: t.headlineSmall),
                        const SizedBox(height: 2),
                        Text(subjudulAplikasi, style: t.bodySmall),
                      ],
                    ),
                  ),
                  TombolBulat(
                    ikon: Icons.info_outline_rounded,
                    tooltip: 'Tentang aplikasi',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutPage())),
                  ),
                  const SizedBox(width: 8),
                  TombolBulat(ikon: Icons.settings_outlined, tooltip: 'Alamat server', onTap: _aturServer),
                ],
              ),
              const SizedBox(height: 20),

              // Kartu utama: ajakan + tombol Kamera & Galeri
              _KartuUtama(
                onKamera: () => _ambilFoto(ImageSource.camera),
                onGaleri: () => _ambilFoto(ImageSource.gallery),
              ),

              // Tips memotret
              const SizedBox(height: 24),
              Text('Tips memotret', style: t.titleMedium),
              const SizedBox(height: 10),
              const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _Tip(ikon: Icons.crop_free_rounded, teks: 'Foto dari atas, seluruh piring terlihat')),
                  SizedBox(width: 10),
                  Expanded(child: _Tip(ikon: Icons.wb_sunny_outlined, teks: 'Cahaya cukup, hindari bayangan')),
                  SizedBox(width: 10),
                  Expanded(child: _Tip(ikon: Icons.zoom_in_rounded, teks: 'Jangan terlalu jauh dari makanan')),
                ],
              ),

              // Riwayat
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(child: Text('Riwayat terakhir', style: t.titleMedium)),
                  if (_riwayat.isNotEmpty)
                    TextButton(
                      onPressed: _hapusRiwayat,
                      style: TextButton.styleFrom(foregroundColor: W.hijau, padding: EdgeInsets.zero),
                      child: const Text('Hapus'),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              if (_riwayat.isEmpty)
                Kartu(
                  child: Row(children: [
                    const Icon(Icons.history_rounded, color: W.redup),
                    const SizedBox(width: 12),
                    Expanded(child: Text('Belum ada pemindaian. Hasil analisis akan muncul di sini.', style: t.bodySmall)),
                  ]),
                )
              else
                ..._riwayat.map((r) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _ItemRiwayat(item: r, waktu: _tgl(r.waktu)),
                    )),
            ],
          ),
        ),
      ),
    );
  }

  String _tgl(DateTime t) {
    const bulan = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    String dua(int n) => n.toString().padLeft(2, '0');
    return '${t.day} ${bulan[t.month - 1]} ${t.year}, ${dua(t.hour)}:${dua(t.minute)}';
  }
}

class _KartuUtama extends StatelessWidget {
  final VoidCallback onKamera, onGaleri;
  const _KartuUtama({required this.onKamera, required this.onGaleri});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        color: W.hijau,
        child: Stack(
          children: [
            Positioned(right: -36, top: -36, child: _lingkaran(140, 0x14)),
            Positioned(right: 36, top: 52, child: _lingkaran(60, 0x12)),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Kenali bahan makanan\ndari satu foto',
                      style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600, height: 1.3)),
                  const SizedBox(height: 6),
                  const Text('Bahan yang dikenali dilengkapi informasi gizi per 100 g.',
                      style: TextStyle(color: Color(0xDDFFFFFF), fontSize: 13.5, height: 1.4)),
                  const SizedBox(height: 18),
                  Row(children: [
                    Expanded(
                      child: _TombolHero(
                        ikon: Icons.photo_camera_outlined,
                        teks: 'Kamera',
                        latar: Colors.white,
                        warna: W.hijauTua,
                        onTap: onKamera,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _TombolHero(
                        ikon: Icons.photo_library_outlined,
                        teks: 'Galeri',
                        latar: const Color(0x24FFFFFF),
                        warna: Colors.white,
                        garis: const Color(0x59FFFFFF),
                        onTap: onGaleri,
                      ),
                    ),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _lingkaran(double d, int alpha) => Container(
        width: d,
        height: d,
        decoration: BoxDecoration(shape: BoxShape.circle, color: Color((alpha << 24) | 0xFFFFFF)),
      );
}

class _TombolHero extends StatelessWidget {
  final IconData ikon;
  final String teks;
  final Color latar, warna;
  final Color? garis;
  final VoidCallback onTap;
  const _TombolHero({
    required this.ikon,
    required this.teks,
    required this.latar,
    required this.warna,
    required this.onTap,
    this.garis,
  });

  @override
  Widget build(BuildContext context) => Material(
        color: latar,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: garis == null ? BorderSide.none : BorderSide(color: garis!),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: SizedBox(
            height: 50,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(ikon, color: warna, size: 21),
              const SizedBox(width: 8),
              Text(teks, style: TextStyle(color: warna, fontSize: 15.5, fontWeight: FontWeight.w600)),
            ]),
          ),
        ),
      );
}

class _Tip extends StatelessWidget {
  final IconData ikon;
  final String teks;
  const _Tip({required this.ikon, required this.teks});

  @override
  Widget build(BuildContext context) => Kartu(
        radius: 16,
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(color: W.hijauMuda, borderRadius: BorderRadius.circular(10)),
              child: Icon(ikon, size: 18, color: W.hijau),
            ),
            const SizedBox(height: 8),
            Text(teks, style: const TextStyle(fontSize: 12, height: 1.35, color: W.teks)),
          ],
        ),
      );
}

class _ItemRiwayat extends StatelessWidget {
  final ItemRiwayat item;
  final String waktu;
  const _ItemRiwayat({required this.item, required this.waktu});

  @override
  Widget build(BuildContext context) {
    final kosong = item.bahan.isEmpty;
    return Kartu(
      radius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: kosong ? W.abuLembut : W.hijauMuda,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(kosong ? Icons.no_food_outlined : Icons.rice_bowl_outlined,
              size: 21, color: kosong ? W.redup : W.hijau),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(kosong ? 'Tidak ada bahan terdeteksi' : item.bahan.join(', '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: W.teks)),
              const SizedBox(height: 2),
              Text('${item.jumlahObjek} objek · $waktu', style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ]),
    );
  }
}
