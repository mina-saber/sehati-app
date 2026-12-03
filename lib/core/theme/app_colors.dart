import 'package:flutter/material.dart';

/// Unified SEHATI color palette (Emerald & Slate with Indigo AI accents).
abstract final class AppColors {
  // Brand Core Colors
  static const Color primary = Color(0xFF059669);
  static const Color primaryContainer = Color(0xFFD1FAE5);
  static const Color primaryDark = Color(0xFF047857);
  static const Color secondary = Color(0xFF0D9488);
  static const Color secondaryContainer = Color(0xFFCCFBF1);
  static const Color accentAI = Color(0xFF6366F1);
  static const Color accentAIContainer = Color(0xFFEEF2FF);

  // Surfaces & Backgrounds
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F5F9);

  // Typography & Content
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color onPrimary = Color(0xFFFFFFFF);

  // Borders & Dividers
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderFocused = Color(0xFF059669);

  // Semantic Status
  static const Color success = Color(0xFF10B981);
  static const Color successContainer = Color(0xFFD1FAE5);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningContainer = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFEF4444);
  static const Color errorContainer = Color(0xFFFEE2E2);

  // Macronutrient Semantic Colors
  static const Color macroProtein = Color(0xFF3B82F6);
  static const Color macroCarbs = Color(0xFFF59E0B);
  static const Color macroFat = Color(0xFFEC4899);
  static const Color macroCalories = Color(0xFF059669);
}
