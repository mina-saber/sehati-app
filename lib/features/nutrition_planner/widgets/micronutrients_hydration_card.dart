import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/nutrition_planner_models.dart';
import 'nutrition_planner_formatters.dart';

/// Combined card for Micronutrients (Fiber, Sugar, Sodium) and Water Hydration.
class MicronutrientsHydrationCard extends StatelessWidget {
  const MicronutrientsHydrationCard({
    required this.micronutrients,
    required this.waterLiters,
    required this.waterTargetLiters,
    this.onHydrationTap,
    super.key,
  });

  final List<MicronutrientItem> micronutrients;
  final double waterLiters;
  final double waterTargetLiters;
  final VoidCallback? onHydrationTap;

  IconData _iconForItem(String id) {
    return switch (id) {
      'fiber' => Icons.grain_rounded,
      'sugar' => Icons.spa_outlined,
      _ => Icons.science_outlined,
    };
  }

  Color _colorForItem(String id) {
    return switch (id) {
      'fiber' => AppColors.primary,
      'sugar' => AppColors.secondary,
      _ => AppColors.textSecondary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final int waterPct = waterTargetLiters <= 0
        ? 0
        : ((waterLiters / waterTargetLiters) * 100).round();
    final bool isGoalReached = waterPct >= 100;
    final String waterText = NutritionPlannerFormatters.formatLiters(
      waterLiters,
    );

    return SehatiCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space16,
        vertical: AppSpacing.space8,
      ),
      child: Column(
        children: <Widget>[
          for (int i = 0; i < micronutrients.length; i++) ...<Widget>[
            _MetricRow(
              icon: _iconForItem(micronutrients[i].id),
              iconColor: _colorForItem(micronutrients[i].id),
              iconBackground: AppColors.surfaceVariant,
              title: micronutrients[i].name,
              subtitle: micronutrients[i].subtitle,
              subtitleColor: micronutrients[i].isPositiveStatus
                  ? AppColors.primary
                  : AppColors.textSecondary,
              currentValue: micronutrients[i].currentLabel,
              targetValue: micronutrients[i].targetLabel,
            ),
            const Divider(height: 1),
          ],
          InkWell(
            onTap: onHydrationTap,
            borderRadius: AppRadius.thumbnailBorderRadius,
            child: _MetricRow(
              icon: Icons.water_drop_rounded,
              iconColor: const Color(0xFF2563EB),
              iconBackground: const Color(0xFFDBEAFE),
              title: 'Water Hydration',
              subtitle: isGoalReached ? 'Goal Reached!' : '$waterPct% achieved',
              subtitleColor: isGoalReached
                  ? AppColors.primary
                  : const Color(0xFF2563EB),
              currentValue: waterText,
              targetValue: '/ ${waterTargetLiters.toStringAsFixed(1)}L',
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.subtitle,
    required this.subtitleColor,
    required this.currentValue,
    required this.targetValue,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String subtitle;
  final Color subtitleColor;
  final String currentValue;
  final String targetValue;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.space12),
      child: Row(
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(AppRadius.xs),
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(width: AppSpacing.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: AppTextStyles.bodyMediumStrong.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: subtitleColor,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Text(
                currentValue,
                style: AppTextStyles.tabular(
                  AppTextStyles.labelButton.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 2),
              Text(
                targetValue,
                style: AppTextStyles.tabular(
                  AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
