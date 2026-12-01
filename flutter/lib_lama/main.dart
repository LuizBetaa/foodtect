import 'package:flutter/material.dart';

import 'home_page.dart';

void main() {
  runApp(const AplikasiGizi());
}

class AplikasiGizi extends StatelessWidget {
  const AplikasiGizi({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Deteksi Gizi Makanan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF2E7D32),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}
