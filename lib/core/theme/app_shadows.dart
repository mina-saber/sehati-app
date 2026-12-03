import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Four-level elevation and ambient shadow definitions from DESIGN.md.
abstract final class AppShadows {
  /// Level 0: Flat canvas surfaces without elevation.
  static const List<BoxShadow> level0 = <BoxShadow>[];

  /// Level 1: Default cards and meal logs (`0 4px 20px -2px rgba(15, 23, 42, 0.05)`).
  static const List<BoxShadow> level1 = <BoxShadow>[
    BoxShadow(
      color: Color(0x0D0F172A),
      blurRadius: 20.0,
      spreadRadius: -2.0,
      offset: Offset(0, 4),
    ),
  ];

  /// Level 2: Elevated sheets, dialogs, and floating pickers (`0 8px 30px -4px rgba(15, 23, 42, 0.08)`).
  static const List<BoxShadow> level2 = <BoxShadow>[
    BoxShadow(
      color: Color(0x140F172A),
      blurRadius: 30.0,
      spreadRadius: -4.0,
      offset: Offset(0, 8),
    ),
  ];

  /// Level 3: AI focus overlays and smart scanner cards (`0 12px 36px -4px rgba(99, 102, 241, 0.12)`).
  static const List<BoxShadow> level3AI = <BoxShadow>[
    BoxShadow(
      color: Color(0x1F6366F1),
      blurRadius: 36.0,
      spreadRadius: -4.0,
      offset: Offset(0, 12),
    ),
  ];

  /// Standard subtle 1px border applied to Level 1 surfaces.
  static final Border cardBorder = Border.all(
    color: AppColors.border,
    width: 1.0,
  );
}
