import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Ana renkler
  static const Color navy = Color(0xFF12355B);
  static const Color primary = navy;

  static const Color blue = Color(0xFF1E88E5);
  static const Color lightBlue = Color(0xFFE7F4FF);

  static const Color green = Color(0xFF4CAF50);
  static const Color turquoise = Color(0xFF00B8D4);

  // Arka plan / kart
  static const Color background = Color(0xFFF3F7FB);
  static const Color card = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE2E8F0);

  // Yazılar
  static const Color textDark = Color(0xFF102A43);
  static const Color textPrimary = textDark;

  static const Color textGrey = Color(0xFF607D8B);
  static const Color textSecondary = textGrey;

  // Durum renkleri
  static const Color red = Color(0xFFE53935);
  static const Color error = red;

  static const Color orange = Color(0xFFFF8C00);
  static const Color warning = orange;

  static const Color purple = Color(0xFF7E57C2);
  static const Color success = green;

  // Soft renkler
  static const Color greenSoft = Color(0xFFE8F5E9);
  static const Color blueSoft = Color(0xFFE3F2FD);
  static const Color redSoft = Color(0xFFFFEBEE);
  static const Color orangeSoft = Color(0xFFFFF3E0);
  static const Color purpleSoft = Color(0xFFEDE7F6);

  // Gölge
  static const Color shadow = Color.fromRGBO(18, 53, 91, 0.10);

  // Gradientler
  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      navy,
      blue,
    ],
  );

  static const LinearGradient pageGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFEAF6FF),
      Color(0xFFF3FBF4),
    ],
  );
}