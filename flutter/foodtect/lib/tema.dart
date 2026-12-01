import 'package:flutter/material.dart';

/// Palet warna FoodTect: kalem, bersih, nuansa hijau sage.
class W {
  static const latar = Color(0xFFF5F6F3);
  static const kartu = Color(0xFFFFFFFF);
  static const hijau = Color(0xFF4E7A64);
  static const hijauTua = Color(0xFF3D604F);
  static const hijauMuda = Color(0xFFE7EFEA);
  static const teks = Color(0xFF1E2723);
  static const redup = Color(0xFF6E7873);
  static const garis = Color(0xFFE4E7E2);
  static const abuLembut = Color(0xFFF7F8F6);
  static const trek = Color(0xFFEEF0EC);
  static const merahLembut = Color(0xFFB5544A);
}

const namaAplikasi = 'FoodTect';
const subjudulAplikasi = 'Pengenalan Bahan Makanan Siap Saji';
const versiAplikasi = '1.1.0';

ThemeData temaFoodTect() {
  final skema = ColorScheme.fromSeed(
    seedColor: W.hijau,
    primary: W.hijau,
    surface: W.latar,
    brightness: Brightness.light,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: skema,
    scaffoldBackgroundColor: W.latar,
    appBarTheme: const AppBarTheme(
      backgroundColor: W.latar,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      foregroundColor: W.teks,
      titleTextStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: W.teks),
    ),
    textTheme: const TextTheme(
      headlineSmall: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: W.teks, letterSpacing: -0.3),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: W.teks),
      titleSmall: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: W.teks),
      bodyMedium: TextStyle(fontSize: 14, color: W.teks, height: 1.4),
      bodySmall: TextStyle(fontSize: 12.5, color: W.redup, height: 1.4),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: W.teks,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

/// Kartu putih bersudut bulat dengan garis tipis.
class Kartu extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color warna;
  final double radius;
  const Kartu({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.warna = W.kartu,
    this.radius = 20,
  });

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: warna,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: W.garis),
        ),
        child: child,
      );
}

/// Tombol ikon bulat kecil (dipakai di bagian atas halaman).
class TombolBulat extends StatelessWidget {
  final IconData ikon;
  final VoidCallback onTap;
  final String tooltip;
  const TombolBulat({super.key, required this.ikon, required this.onTap, required this.tooltip});

  @override
  Widget build(BuildContext context) => Tooltip(
        message: tooltip,
        child: Material(
          color: W.kartu,
          shape: const CircleBorder(side: BorderSide(color: W.garis)),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(width: 40, height: 40, child: Icon(ikon, size: 20, color: W.teks)),
          ),
        ),
      );
}

/// Bilah judul sederhana dengan tombol kembali bulat.
PreferredSizeWidget barJudul(BuildContext context, String judul) => AppBar(
      title: Text(judul),
      leadingWidth: 64,
      leading: Padding(
        padding: const EdgeInsets.only(left: 16),
        child: Center(
          child: TombolBulat(
            ikon: Icons.arrow_back_ios_new_rounded,
            tooltip: 'Kembali',
            onTap: () => Navigator.maybePop(context),
          ),
        ),
      ),
    );

/// Angka dengan koma desimal (format Indonesia): 201.0 -> "201", 13.5 -> "13,5".
String angkaId(double v, {int desimal = 1}) {
  if (v == v.roundToDouble()) return v.toStringAsFixed(0);
  return v.toStringAsFixed(desimal).replaceAll('.', ',');
}
