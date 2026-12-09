import 'package:flutter/material.dart';

/// Palet pastel biru - ungu - pink.
class AppColors {
  AppColors._();

  static const Color blue = Color(0xFF8EC5FF);
  static const Color blueSoft = Color(0xFFD3E8FF);
  static const Color purple = Color(0xFFB39DFF);
  static const Color purpleSoft = Color(0xFFE6DCFF);
  static const Color pink = Color(0xFFFF9FCB);
  static const Color pinkSoft = Color(0xFFFFDAEC);
  static const Color mint = Color(0xFFC8F1E1);
  static const Color peach = Color(0xFFFFE3D3);
  static const Color star = Color(0xFFFFC56E);

  static const Color ink = Color(0xFF4A3D6B); // teks utama (ungu tua)
  static const Color inkSoft = Color(0xFF8A80AE); // teks sekunder
  static const Color surface = Color(0xFFFCFAFF);
  static const Color danger = Color(0xFFF0629B);

  /// Latar halaman: biru muda -> lavender -> pink muda.
  static const LinearGradient background = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD6E9FF), Color(0xFFE8DEFF), Color(0xFFFFE1F0)],
    stops: [0.0, 0.5, 1.0],
  );

  /// Tombol / elemen utama.
  static const LinearGradient primary = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF94C4FF), Color(0xFFB59BFF), Color(0xFFFF9FCB)],
  );

  /// Variasi lembut untuk kartu / placeholder poster.
  static const List<LinearGradient> posterGradients = [
    LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFBFDCFF), Color(0xFFDCCBFF)],
    ),
    LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFFCFE5), Color(0xFFDCCBFF)],
    ),
    LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFD9CCFF), Color(0xFFBFE3FF)],
    ),
    LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFFD9EC), Color(0xFFC6E2FF)],
    ),
  ];
}
