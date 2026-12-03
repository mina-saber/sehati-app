import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';

/// Elevation tiers matching `DESIGN.md` Elevation & Depth rules.
enum SehatiElevationLevel {
  level0,
  level1,
  level2,
  level3AI,
}

/// Reusable card container implementing SEHATI borders, radii, and shadows.
class SehatiCard extends StatelessWidget {
  const SehatiCard({
    required this.child,
    super.key,
    this.padding = AppSpacing.cardPadding,
    this.margin,
    this.elevation = SehatiElevationLevel.level1,
    this.backgroundColor = AppColors.surface,
    this.borderColor = AppColors.border,
    this.showBorder = true,
    this.borderRadius = AppRadius.card,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final SehatiElevationLevel elevation;
  final Color backgroundColor;
  final Color borderColor;
  final bool showBorder;
  final double borderRadius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(borderRadius);
    final List<BoxShadow> shadows = switch (elevation) {
      SehatiElevationLevel.level0 => AppShadows.level0,
      SehatiElevationLevel.level1 => AppShadows.level1,
      SehatiElevationLevel.level2 => AppShadows.level2,
      SehatiElevationLevel.level3AI => AppShadows.level3AI,
    };

    final Widget surface = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: radius,
        border: showBorder ? Border.all(color: borderColor, width: 1.0) : null,
        boxShadow: shadows,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );

    return surface;
  }
}
