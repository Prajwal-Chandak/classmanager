import 'package:flutter/material.dart';

class AppColors {
  // Brand colors
  static const Color primary = Color(0xFF4F46E5); // Indigo 600
  static const Color primaryLight = Color(0xFF818CF8); // Indigo 400
  static const Color primaryDark = Color(0xFF3730A3); // Indigo 800
  static const Color accent = Color(0xFF7C3AED); // Violet 600

  // Semantic status colors
  static const Color success = Color(0xFF10B981); // Emerald 500
  static const Color successBg = Color(0xFFECFDF5);
  static const Color successBgDark = Color(0xFF064E3B);

  static const Color danger = Color(0xFFEF4444); // Red 500
  static const Color dangerBg = Color(0xFFFEF2F2);
  static const Color dangerBgDark = Color(0xFF7F1D1D);

  static const Color warning = Color(0xFFF59E0B); // Amber 500
  static const Color warningBg = Color(0xFFFFFBEB);
  static const Color warningBgDark = Color(0xFF78350F);

  static const Color info = Color(0xFF3B82F6); // Blue 500
  static const Color infoBg = Color(0xFFEFF6FF);
  static const Color infoBgDark = Color(0xFF1E3A8A);

  // Light theme neutrals
  static const Color lightBg = Color(0xFFF8FAFC);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightSurface = Color(0xFFF1F5F9);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF64748B);
  static const Color lightTextMuted = Color(0xFF94A3B8);

  // Dark theme neutrals
  static const Color darkBg = Color(0xFF090D16);
  static const Color darkCard = Color(0xFF111827);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkBorder = Color(0xFF2E384D);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkTextMuted = Color(0xFF64748B);

  // Dynamic status color helper matching original HTML logic
  static Color getStatusColor(
      String status, int optionIndex, String taskType, bool isDark) {
    final s = status.toLowerCase();
    if (s == 'present' || s == 'paid' || s == 'submitted' || s == 'received') {
      return success;
    }
    if (s == 'absent' || s == 'not submitted' || s == 'pending') {
      return danger;
    }
    if (s == 'late') {
      return warning;
    }

    // Fallback based on option index
    final palette = [success, warning, danger, primary, accent];
    return palette[optionIndex % palette.length];
  }

  static Color getStatusBgColor(Color statusColor, bool isDark) {
    return statusColor.withOpacity(isDark ? 0.18 : 0.12);
  }
}
