import 'package:flutter/painting.dart';

abstract final class AppColors {
  static const textPrimary = Color(0xFF29212E);
  static const textSecondary = Color(0xFF605966);
  static const primary = Color(0xFFBF4B00);
  static const primaryPressed = Color(0xFF923700);
  static const outlinePressed = Color(0xFFFFE6CF);
  static const disabledBorder = Color(0xFFB9BDC7);
  static const reward = Color(0xFF6442CD);
  static const success = Color(0xFF3E691F);
  static const retry = Color(0xFFAE2849);
  static const blush = Color(0xFFFFF0F2);
  static const divider = Color(0xFFE6DFE3);
  static const surface = Color(0xFFFFFFFF);
  static const lesson = Color(0xFFFFF9F2);
  static const lavender = Color(0xFFEEE7FF);
  static const mint = Color(0xFFEDF6C7);
  static const sky = Color(0xFFD5F4FF);
  static const mapWater = Color(0xFF30ABEF);
  static const ocean = Color(0xFF0C537F);
  static const honey = Color(0xFFFFEEC1);
  static const amber = Color(0xFF8B4800);
  static const orchid = Color(0xFF834A86);
  static const plum = Color(0xFF59345D);
  static const blossom = Color(0xFFFBE7FE);
  static const lilac = Color(0xFFF5C3FB);

  static const actionShadow = Color(0x29923700);
  static const cardShadow = Color(0x14342334);
  static const groundShadow = Color(0x40557526);

  static const sun = Color(0xFFFFF8E4);
  static const horizon = Color(0xFFFFE4C9);
  static const progressTrack = Color(0xFFF8ECE5);
  static const progressFill = LinearGradient(
    colors: [Color(0xFFFEC265), Color(0xFFFE940F)],
  );
  static const sunrise = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFE6CDEA), horizon],
  );
}
