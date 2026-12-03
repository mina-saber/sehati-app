import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Centralized typography tokens for SEHATI.
///
/// Uses `PlusJakartaSans` for headings, numeric metrics, and labels,
/// and `Inter` for body copy and meal logs.
abstract final class AppTextStyles {
  static const String headingFontFamily = 'PlusJakartaSans';
  static const String bodyFontFamily = 'Inter';

  static const List<FontFeature> _tabularFigures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  /// Hero metric display (36px Bold) with tabular figures for nutrition counters.
  static const TextStyle metricDisplay = TextStyle(
    fontFamily: headingFontFamily,
    fontSize: 36.0,
    fontWeight: FontWeight.w700,
    height: 44.0 / 36.0,
    letterSpacing: -1.08,
    color: AppColors.textPrimary,
    fontFeatures: _tabularFigures,
  );

  /// Splash branding and hero metrics (32px Bold).
  static const TextStyle displayLarge = TextStyle(
    fontFamily: headingFontFamily,
    fontSize: 32.0,
    fontWeight: FontWeight.w700,
    height: 40.0 / 32.0,
    letterSpacing: -0.5,
    color: AppColors.textPrimary,
  );

  /// Large caloric highlight / mobile display (28px Bold).
  static const TextStyle displayMedium = TextStyle(
    fontFamily: headingFontFamily,
    fontSize: 28.0,
    fontWeight: FontWeight.w700,
    height: 36.0 / 28.0,
    letterSpacing: -0.25,
    color: AppColors.textPrimary,
    fontFeatures: _tabularFigures,
  );

  /// Onboarding titles and primary screen headers (24px Bold).
  static const TextStyle headlineLarge = TextStyle(
    fontFamily: headingFontFamily,
    fontSize: 24.0,
    fontWeight: FontWeight.w700,
    height: 32.0 / 24.0,
    letterSpacing: 0.0,
    color: AppColors.textPrimary,
  );

  /// Section headings and modal titles (20px SemiBold).
  static const TextStyle headlineMedium = TextStyle(
    fontFamily: headingFontFamily,
    fontSize: 20.0,
    fontWeight: FontWeight.w600,
    height: 28.0 / 20.0,
    letterSpacing: -0.2,
    color: AppColors.textPrimary,
  );

  /// Card header emphasis (`title-md` 18px SemiBold).
  static const TextStyle titleLarge = TextStyle(
    fontFamily: headingFontFamily,
    fontSize: 18.0,
    fontWeight: FontWeight.w600,
    height: 24.0 / 18.0,
    letterSpacing: -0.09,
    color: AppColors.textPrimary,
  );

  /// Card titles and list headers (16px SemiBold).
  static const TextStyle titleMedium = TextStyle(
    fontFamily: headingFontFamily,
    fontSize: 16.0,
    fontWeight: FontWeight.w600,
    height: 24.0 / 16.0,
    letterSpacing: 0.1,
    color: AppColors.textPrimary,
  );

  /// Compact section title (`title-sm` 16px SemiBold).
  static const TextStyle titleSmall = TextStyle(
    fontFamily: headingFontFamily,
    fontSize: 16.0,
    fontWeight: FontWeight.w600,
    height: 22.0 / 16.0,
    letterSpacing: 0.0,
    color: AppColors.textPrimary,
  );

  /// Main body copy and readable guides (Inter 16px Regular).
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: bodyFontFamily,
    fontSize: 16.0,
    fontWeight: FontWeight.w400,
    height: 24.0 / 16.0,
    letterSpacing: 0.15,
    color: AppColors.textSecondary,
  );

  /// Form inputs and meal descriptions (Inter 14px Regular).
  static const TextStyle bodyMedium = TextStyle(
    fontFamily: bodyFontFamily,
    fontSize: 14.0,
    fontWeight: FontWeight.w400,
    height: 20.0 / 14.0,
    letterSpacing: 0.25,
    color: AppColors.textSecondary,
  );

  /// Emphasized food item titles and serving sizes (`body-md-medium` Inter 14px Medium).
  static const TextStyle bodyMediumStrong = TextStyle(
    fontFamily: bodyFontFamily,
    fontSize: 14.0,
    fontWeight: FontWeight.w500,
    height: 20.0 / 14.0,
    letterSpacing: 0.0,
    color: AppColors.textPrimary,
  );

  /// Secondary descriptions and helper text (`body-sm` Inter 12px Regular).
  static const TextStyle bodySmall = TextStyle(
    fontFamily: bodyFontFamily,
    fontSize: 12.0,
    fontWeight: FontWeight.w400,
    height: 16.0 / 12.0,
    letterSpacing: 0.0,
    color: AppColors.textMuted,
  );

  /// Primary button text (Plus Jakarta Sans 15px SemiBold).
  static const TextStyle labelLarge = TextStyle(
    fontFamily: headingFontFamily,
    fontSize: 15.0,
    fontWeight: FontWeight.w600,
    height: 20.0 / 15.0,
    letterSpacing: 0.1,
    color: AppColors.textPrimary,
  );

  /// Compact button / control label (`label-md` Plus Jakarta Sans 14px SemiBold).
  static const TextStyle labelButton = TextStyle(
    fontFamily: headingFontFamily,
    fontSize: 14.0,
    fontWeight: FontWeight.w600,
    height: 18.0 / 14.0,
    letterSpacing: 0.1,
    color: AppColors.textPrimary,
  );

  /// Macro category tags and badges (Plus Jakarta Sans 12px Medium).
  static const TextStyle labelMedium = TextStyle(
    fontFamily: headingFontFamily,
    fontSize: 12.0,
    fontWeight: FontWeight.w500,
    height: 16.0 / 12.0,
    letterSpacing: 0.5,
    color: AppColors.textSecondary,
  );

  /// Uppercase/chip emphasis label (`label-sm` Plus Jakarta Sans 12px SemiBold).
  static const TextStyle labelChip = TextStyle(
    fontFamily: headingFontFamily,
    fontSize: 12.0,
    fontWeight: FontWeight.w600,
    height: 16.0 / 12.0,
    letterSpacing: 0.24,
    color: AppColors.textSecondary,
  );

  /// Timestamps and footnote estimates (Plus Jakarta Sans 11px Medium).
  static const TextStyle labelSmall = TextStyle(
    fontFamily: headingFontFamily,
    fontSize: 11.0,
    fontWeight: FontWeight.w500,
    height: 14.0 / 11.0,
    letterSpacing: 0.5,
    color: AppColors.textMuted,
  );

  /// Returns a copy of [base] with OpenType tabular figures enabled.
  static TextStyle tabular(TextStyle base) =>
      base.copyWith(fontFeatures: _tabularFigures);

  /// Flutter [TextTheme] wired into [ThemeData].
  static const TextTheme textTheme = TextTheme(
    displayLarge: displayLarge,
    displayMedium: displayMedium,
    headlineLarge: headlineLarge,
    headlineMedium: headlineMedium,
    titleLarge: titleLarge,
    titleMedium: titleMedium,
    titleSmall: titleSmall,
    bodyLarge: bodyLarge,
    bodyMedium: bodyMedium,
    bodySmall: bodySmall,
    labelLarge: labelLarge,
    labelMedium: labelMedium,
    labelSmall: labelSmall,
  );
}
