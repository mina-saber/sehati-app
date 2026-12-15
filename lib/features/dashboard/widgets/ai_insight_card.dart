import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';

/// AI Nutrition Coach insight card displayed on Screen 09 (Home Dashboard).
class AiInsightCard extends StatelessWidget {
  const AiInsightCard({
    required this.remainingProteinGrams,
    required this.remainingCalories,
    this.onTap,
    super.key,
  });

  final int remainingProteinGrams;
  final int remainingCalories;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String proteinTargetText =
        remainingProteinGrams > 0 ? '${remainingProteinGrams}g more protein' : 'your 110g protein goal';

    return SehatiCard(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      elevation: SehatiElevationLevel.level0,
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.space16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            margin: const EdgeInsets.only(top: 2),
            decoration: BoxDecoration(
              color: colors.tertiaryContainer,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              size: 18,
              color: AppColors.accentAI,
            ),
          ),
          const SizedBox(width: AppSpacing.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      context.tr('AI INSIGHT', 'توصية ذكية'),
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.accentAI,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.7,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.space8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentAI.withValues(alpha: 0.14),
                        borderRadius: AppRadius.pillBorderRadius,
                      ),
                      child: Text(
                        context.tr('RECOMMENDED', 'موصى به'),
                        style: AppTextStyles.labelSmall.copyWith(
                          fontSize: 10,
                          color: AppColors.accentAI,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text.rich(
                  TextSpan(
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.onSurface,
                      height: 1.5,
                    ),
                    children: context.isArabic
                        ? <InlineSpan>[
                            const TextSpan(text: 'لتحقيق هدف '),
                            TextSpan(
                              text: remainingProteinGrams > 0
                                  ? '110 جم بروتين'
                                  : '$remainingProteinGrams جم بروتين إضافي',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const TextSpan(text: ' ضمن السعرات المتبقية ('),
                            TextSpan(
                              text: '$remainingCalories سعرة',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const TextSpan(
                              text:
                                  ')، جرّب سلطة السلمون المشوي أو طبق التوفو بالكينوا للعشاء.',
                            ),
                          ]
                        : <InlineSpan>[
                            const TextSpan(text: 'To hit '),
                            TextSpan(
                              text: remainingProteinGrams > 0
                                  ? '110g protein'
                                  : proteinTargetText,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const TextSpan(text: ' goal within your remaining '),
                            TextSpan(
                              text: '$remainingCalories kcal',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const TextSpan(
                              text:
                                  ', consider a grilled salmon salad or crisp tofu quinoa bowl for dinner.',
                            ),
                          ],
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
