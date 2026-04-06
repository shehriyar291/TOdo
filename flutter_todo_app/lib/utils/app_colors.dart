import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Palette
  static const Color primary = Color(0xFF6366F1); // Modern indigo
  static const Color primaryDark = Color(0xFF4F46E5);
  static const Color secondary = Color(0xFF8B5CF6); // Violet
  static const Color accent = Color(0xFF06B6D4); // Cyan

  // Backgrounds
  static const Color background = Color(0xFFFAFAFA);
  static const Color darkBackground = Color(0xFF0F0F0F);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color darkSurface = Color(0xFF1A1A1A);

  // Cards
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF242424);

  // Text
  static const Color textPrimary = Color(0xFF1F2937);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textLight = Color(0xFFF9FAFB);
  static const Color textDarkSecondary = Color(0xFFD1D5DB);

  // Status
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);

  // Priority colors
  static const Color low = Color(0xFF10B981);
  static const Color medium = Color(0xFFF59E0B);
  static const Color high = Color(0xFFEF4444);

  // Category colors
  static const Color work = Color(0xFF3B82F6);
  static const Color personal = Color(0xFF8B5CF6);
  static const Color shopping = Color(0xFFF97316);
  static const Color health = Color(0xFF10B981);
  static const Color education = Color(0xFF06B6D4);
  static const Color other = Color(0xFF6B7280);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFFF8FAFC), Color(0xFFE2E8F0)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
