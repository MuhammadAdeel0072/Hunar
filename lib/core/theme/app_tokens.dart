import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Shared design tokens: one scale for spacing, corners, type and status
/// colours across the Customer, Professional and Admin areas. Screens use
/// these names instead of their own literal values.
abstract final class AppSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Standard scrolling-page padding.
  static const page = EdgeInsets.all(lg);

  /// Readable content width on tablets and desktop browsers.
  static const double maxContentWidth = 840;
}

abstract final class AppRadius {
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 16;
  static const double xl = 24;
  static const double pill = 999;

  static final smAll = BorderRadius.circular(sm);
  static final mdAll = BorderRadius.circular(md);
  static final lgAll = BorderRadius.circular(lg);
  static final pillAll = BorderRadius.circular(pill);
}

/// Type scale. The font family stays the system font.
abstract final class AppType {
  static const display = TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.3,
      height: 1.2,
      color: AppColors.text);
  static const title = TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.2,
      height: 1.25,
      color: AppColors.text);
  static const section = TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      height: 1.3,
      color: AppColors.text);
  static const body =
      TextStyle(fontSize: 14, height: 1.4, color: AppColors.text);
  static const bodyStrong = TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      height: 1.3,
      color: AppColors.text);
  static const caption =
      TextStyle(fontSize: 13, height: 1.35, color: AppColors.textSecondary);
  static const label = TextStyle(
      fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.text);
  static const price = TextStyle(
      fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.primary);
}

/// Meaning of a status, so one colour always says the same thing.
enum AppTone { success, warning, danger, info, neutral }

extension AppToneColors on AppTone {
  /// Text/icon colour; at least 4.5:1 on both [background] and white.
  Color get foreground => switch (this) {
        AppTone.success => AppColors.primaryPressed,
        AppTone.warning => AppColors.warningText,
        AppTone.danger => AppColors.dangerText,
        AppTone.info => AppColors.infoText,
        AppTone.neutral => AppColors.textSecondary,
      };

  Color get background => switch (this) {
        AppTone.success => AppColors.tint,
        AppTone.warning => AppColors.warningTint,
        AppTone.danger => AppColors.dangerTint,
        AppTone.info => AppColors.infoTint,
        AppTone.neutral => AppColors.neutralTint,
      };

  IconData get icon => switch (this) {
        AppTone.success => Icons.check_circle_outline,
        AppTone.warning => Icons.schedule_outlined,
        AppTone.danger => Icons.error_outline,
        AppTone.info => Icons.info_outline,
        AppTone.neutral => Icons.remove_circle_outline,
      };
}

/// Tone for the status values stored in Firestore (display only).
AppTone statusTone(Object? status) => switch ('$status') {
      'approved' ||
      'verified' ||
      'completed' ||
      'done_by_worker' ||
      'done' ||
      'accepted' ||
      'resolved' ||
      'active' =>
        AppTone.success,
      'pending' ||
      'under_review' ||
      'awaiting_acceptance' ||
      'countered' ||
      'submitted' ||
      'unpaid' =>
        AppTone.warning,
      'rejected' ||
      'declined' ||
      'disputed' ||
      'suspended' ||
      'failed' =>
        AppTone.danger,
      'open' || 'booked' || 'on_the_way' || 'in_progress' => AppTone.info,
      _ => AppTone.neutral,
    };
