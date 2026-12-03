import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';

/// Displays a food image asset with rounded corners and graceful emoji fallback.
class FoodThumbnail extends StatelessWidget {
  const FoodThumbnail({
    required this.emoji,
    super.key,
    this.imageAssetPath,
    this.size = 48.0,
    this.borderRadius = AppRadius.sm,
    this.backgroundColor = AppColors.surfaceVariant,
  });

  final String? imageAssetPath;
  final String emoji;
  final double size;
  final double borderRadius;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(borderRadius);
    final Widget fallback = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: radius,
      ),
      alignment: Alignment.center,
      child: Text(
        emoji,
        style: TextStyle(fontSize: size * 0.45),
      ),
    );

    if (imageAssetPath == null || imageAssetPath!.isEmpty) {
      return fallback;
    }

    return ClipRRect(
      borderRadius: radius,
      child: SizedBox(
        width: size,
        height: size,
        child: Image.asset(
          imageAssetPath!,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallback,
        ),
      ),
    );
  }
}
