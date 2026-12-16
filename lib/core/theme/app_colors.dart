import 'package:flutter/material.dart';

/// Design tokens from SRS section 14.2 (green and white concept).
class AppColors {
  static const primary = Color(0xFF0E7C46);
  static const primaryPressed = Color(0xFF0A5C35);
  static const tint = Color(0xFFE8F5EE);
  static const accent = Color(0xFFF5A623);
  static const danger = Color(0xFFD93025);
  static const warning = Color(0xFFF29900);
  static const success = Color(0xFF188038);
  static const text = Color(0xFF1F2937);
  static const textSecondary = Color(0xFF596270);
  static const hint = Color(0xFF6B7280);
  static const border = Color(0xFFE5E7EB);
  static const borderStrong = Color(0xFFD1D8DE);
  static const surface = Color(0xFFF4F7F5);

  // Readable text (4.5:1 or better) and soft background per status.
  // [warning] and [accent] are for icons and fills, never small text.
  static const warningText = Color(0xFF855800);
  static const warningTint = Color(0xFFFFF3D6);
  static const dangerText = Color(0xFFB3261E);
  static const dangerTint = Color(0xFFFDECEA);
  static const infoText = Color(0xFF1558B0);
  static const infoTint = Color(0xFFE8F0FE);
  static const neutralTint = Color(0xFFEDF0F2);
  static const online = Color(0xFF1FA45F);
}
