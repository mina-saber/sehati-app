import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';

/// Top pill banner communicating AI recognition confidence and USDA linkage.
class AiConfidenceBanner extends StatelessWidget {
  const AiConfidenceBanner({
    required this.confidencePercent,
    required this.isUsdaLinked,
    super.key,
  });

  final int confidencePercent;
  final bool isUsdaLinked;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space16,
        vertical: AppSpacing.space8,
      ),
      decoration: BoxDecoration(
        color: AppColors.accentAIContainer,
        borderRadius: AppRadius.pillBorderRadius,
        border: Border.all(
          color: AppColors.accentAI.withValues(alpha: 0.16),
          width: 1.0,
        ),
        boxShadow: AppShadows.level1,
      ),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.auto_awesome_rounded,
            size: 18.0,
            color: AppColors.accentAI,
          ),
          const SizedBox(width: AppSpacing.space8),
          Expanded(
            child: Text(
              context.tr(
                'Identified with $confidencePercent% AI confidence',
                'تم التعرف بدقة ذكاء اصطناعي $confidencePercent%',
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelChip.copyWith(
                color: const Color(0xFF1E1B4B),
              ),
            ),
          ),
          if (isUsdaLinked) ...<Widget>[
            const SizedBox(width: AppSpacing.space8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(
                  Icons.verified_rounded,
                  size: 14.0,
                  color: AppColors.accentAI,
                ),
                const SizedBox(width: 4.0),
                Text(
                  context.tr('USDA Linked', 'مرتبط بقاعدة USDA'),
                  style: AppTextStyles.labelChip.copyWith(
                    color: AppColors.accentAI,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
