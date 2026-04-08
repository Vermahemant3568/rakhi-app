import 'package:flutter/material.dart';

class AppColors {
  // Primary
  static const primary     = Color(0xFF7C3AED);
  static const primaryDark = Color(0xFF5B21B6);
  static const accent      = Color(0xFFEC4899);

  // Background
  static const background  = Color(0xFF0F0F0F);
  static const surface     = Color(0xFF1A1A2E);
  static const card        = Color(0xFF16213E);

  // Text
  static const textPrimary   = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFF9CA3AF);
  static const textHint      = Color(0xFF4B5563);

  // Status
  static const success = Color(0xFF10B981);
  static const error   = Color(0xFFEF4444);
  static const warning = Color(0xFFF59E0B);

  // Rakhi gradient
  static const gradientStart = Color(0xFF7C3AED);
  static const gradientEnd   = Color(0xFFEC4899);

  static const LinearGradient rakhiGradient = LinearGradient(
    colors: [gradientStart, gradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
