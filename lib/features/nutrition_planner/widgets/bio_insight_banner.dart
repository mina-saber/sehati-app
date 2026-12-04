import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';

/// Indigo AI coaching card (`SEHATI BIO-INSIGHT`) on Screen 14.
class BioInsightBanner extends StatelessWidget {
  const BioInsightBanner({
    required this.title,
    required this.badgeLabel,
    required this.message,
    super.key,
  });

  final String title;
  final String badgeLabel;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.accentAIContainer,
        borderRadius: AppRadius.cardBorderRadius,
        border: Border.all(
          color: AppColors.accentAI.withValues(alpha: 0.18),
        ),
        boxShadow: AppShadows.level3AI,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.accentAI,
              borderRadius: AppRadius.thumbnailBorderRadius,
              boxShadow: AppShadows.level1,
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: AppColors.onPrimary,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: AppSpacing.space8,
                  runSpacing: AppSpacing.space4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      title,
                      style: AppTextStyles.labelChip.copyWith(
                        color: const Color(0xFF1E1B4B),
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentAI.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        badgeLabel,
                        style: AppTextStyles.labelSmall.copyWith(
                          fontSize: 10,
                          color: const Color(0xFF3730A3),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.space8),
                Text(
                  message,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: const Color(0xFF312E81),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
