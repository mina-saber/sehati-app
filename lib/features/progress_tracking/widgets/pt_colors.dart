import 'package:flutter/material.dart';

/// Local palette for the progress_tracking feature (kept inside the feature
/// folder on purpose so the shared Theme is never touched).
class PtColors {
  PtColors._();

  static const background = Color(0xFFF9F8FF);
  static const primary = Color(0xFF00694B);
  static const ink = Color(0xFF191B24);
  static const body = Color(0xFF454B5A);
  static const muted = Color(0xFF5E636E);
  static const grid = Color(0xFFDADAE8);
  static const mintChip = Color(0xFFC3F6DF);
  static const mint = Color(0xFF86F8C6);
  static const teal = Color(0xFF79F2E1);
  static const indigo = Color(0xFF4749BE);
  static const lavender = Color(0xFFE1E0FF);
  static const lavenderSoft = Color(0xFFF0EFFB);
  static const infoBg = Color(0xFFEBEBFF);

  static const List<BoxShadow> cardShadow = [
    BoxShadow(color: Color(0x14191B24), blurRadius: 16, offset: Offset(0, 4)),
  ];
}
