import 'package:flutter/material.dart';

/// Core application constants, spacing grid, and shape radii for SEHATI.
abstract final class AppConstants {
  static const String appName = 'SEHATI';
  static const String appTagline =
      'AI-Powered Smart Nutrition & Weight Management';

  /// Centralized logo asset path shared across features.
  static const String sehatiLogoPath = 'assets/images/sehati_logo.png';

  /// Standard component dimensions from DESIGN.md.
  static const double primaryButtonHeight = 52.0;
  static const double searchFieldHeight = 48.0;
  static const double filterChipHeight = 36.0;
  static const double macroProgressBarHeight = 8.0;
  static const double habitCheckboxSize = 22.0;
  static const double appBarHeight = 56.0;

  /// Standard animation durations.
  static const Duration shortAnimation = Duration(milliseconds: 180);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
}

/// 8pt spacing grid and layout margins.
abstract final class AppSpacing {
  static const double space4 = 4.0;
  static const double space8 = 8.0;
  static const double space12 = 12.0;
  static const double space16 = 16.0;
  static const double space20 = 20.0;
  static const double space24 = 24.0;
  static const double space32 = 32.0;

  /// Semantic layout aliases.
  static const double xs = space4;
  static const double sm = space8;
  static const double gutterMobile = space12;
  static const double md = space16;
  static const double screenMargin = space20;
  static const double lg = space24;
  static const double xl = space32;

  /// Default screen canvas padding (20px horizontal, 16px vertical).
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: screenMargin,
    vertical: space16,
  );

  /// Standard horizontal margin for screens.
  static const EdgeInsets screenHorizontalPadding = EdgeInsets.symmetric(
    horizontal: screenMargin,
  );

  /// Standard card inner padding (16px).
  static const EdgeInsets cardPadding = EdgeInsets.all(space16);

  /// Hero metric summary card inner padding (24px).
  static const EdgeInsets heroCardPadding = EdgeInsets.all(space24);
}

/// Centralized corner radius tokens.
abstract final class AppRadius {
  static const double checkbox = 6.0;
  static const double xs = 8.0;
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double full = 9999.0;

  /// Component-specific radii.
  static const double textField = md;
  static const double button = md;
  static const double card = md;
  static const double dialog = md;
  static const double thumbnail = sm;
  static const double bottomSheet = lg;
  static const double pill = full;

  static BorderRadius get checkboxBorderRadius =>
      BorderRadius.circular(checkbox);
  static BorderRadius get textFieldBorderRadius =>
      BorderRadius.circular(textField);
  static BorderRadius get buttonBorderRadius => BorderRadius.circular(button);
  static BorderRadius get cardBorderRadius => BorderRadius.circular(card);
  static BorderRadius get dialogBorderRadius => BorderRadius.circular(dialog);
  static BorderRadius get thumbnailBorderRadius =>
      BorderRadius.circular(thumbnail);
  static BorderRadius get bottomSheetBorderRadius =>
      const BorderRadius.vertical(top: Radius.circular(bottomSheet));
  static BorderRadius get pillBorderRadius => BorderRadius.circular(pill);
}
