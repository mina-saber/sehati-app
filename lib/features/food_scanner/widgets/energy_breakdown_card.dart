import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';

/// Nutrition summary hero card displaying calories, macro ratio bar, and macro tiles.
class EnergyBreakdownCard extends StatelessWidget {
  const EnergyBreakdownCard({
    required this.calories,
    required this.dailyCalorieGoal,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
    super.key,
  });

  final int calories;
  final int dailyCalorieGoal;
  final int proteinGrams;
  final int carbsGrams;
  final int fatGrams;

  static const Color _proteinColor = AppColors.accentAI;
  static const Color _carbsColor = AppColors.secondary;
  static const Color _fatColor = AppColors.primary;

  String _formatWithCommas(int number) {
    final String digits = number.toString();
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final int reverseIndex = digits.length - i;
      buffer.write(digits[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write(',');
      }
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool isDark = colorScheme.brightness == Brightness.dark;
    final Color secondaryText = isDark
        ? colorScheme.onSurfaceVariant
        : AppColors.textSecondary;
    final Color trackBg = isDark
        ? colorScheme.surfaceContainerHighest
        : AppColors.surfaceVariant;
    final int targetPercent = dailyCalorieGoal > 0
        ? ((calories / dailyCalorieGoal) * 100).round().clamp(0, 999)
        : 0;

    final int proteinKcal = proteinGrams * 4;
    final int carbsKcal = carbsGrams * 4;
    final int fatKcal = fatGrams * 9;
    final int totalMacroKcal = proteinKcal + carbsKcal + fatKcal;

    final int proteinFlex =
        totalMacroKcal > 0 ? proteinKcal.clamp(1, 100000) : 1;
    final int carbsFlex = totalMacroKcal > 0 ? carbsKcal.clamp(1, 100000) : 1;
    final int fatFlex = totalMacroKcal > 0 ? fatKcal.clamp(1, 100000) : 1;

    return SehatiCard(
      padding: const EdgeInsets.all(AppSpacing.space20),
      borderRadius: AppRadius.card,
      elevation: SehatiElevationLevel.level1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      context.tr('ENERGY BREAKDOWN', 'تفاصيل الطاقة'),
                      style: AppTextStyles.labelChip.copyWith(
                        color: secondaryText,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 2.0),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: <Widget>[
                        Text(
                          _formatWithCommas(calories),
                          style: AppTextStyles.metricDisplay.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 6.0),
                        Text(
                          context.tr('kcal', 'سعرة'),
                          style: AppTextStyles.titleSmall.copyWith(
                            color: secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space12,
                      vertical: 5.0,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer.withValues(alpha: 0.7),
                      borderRadius: AppRadius.pillBorderRadius,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(
                          Icons.pie_chart_outline_rounded,
                          size: 14.0,
                          color: AppColors.primaryDark,
                        ),
                        const SizedBox(width: 4.0),
                        Text(
                          context.tr(
                            '$targetPercent% Daily Target',
                            '$targetPercent% من الهدف اليومي',
                          ),
                          style: AppTextStyles.labelChip.copyWith(
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    context.tr(
                      'Goal: ${_formatWithCommas(dailyCalorieGoal)} kcal',
                      'الهدف: ${_formatWithCommas(dailyCalorieGoal)} سعرة',
                    ),
                    style: AppTextStyles.bodySmall.copyWith(color: secondaryText),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space16),
          ClipRRect(
            borderRadius: AppRadius.pillBorderRadius,
            child: SizedBox(
              height: 12.0,
              child: ColoredBox(
                color: trackBg,
                child: Row(
                  children: <Widget>[
                    Expanded(
                      flex: proteinFlex,
                      child: AnimatedContainer(
                        duration: AppConstants.mediumAnimation,
                        color: _proteinColor,
                      ),
                    ),
                    Expanded(
                      flex: carbsFlex,
                      child: AnimatedContainer(
                        duration: AppConstants.mediumAnimation,
                        color: _carbsColor,
                      ),
                    ),
                    Expanded(
                      flex: fatFlex,
                      child: AnimatedContainer(
                        duration: AppConstants.mediumAnimation,
                        color: _fatColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.space8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              _MacroLegendItem(
                color: _proteinColor,
                label: context.tr('Protein', 'البروتين'),
              ),
              _MacroLegendItem(
                color: _carbsColor,
                label: context.tr('Carbs', 'الكربوهيدرات'),
              ),
              _MacroLegendItem(
                color: _fatColor,
                label: context.tr('Healthy Fats', 'الدهون الصحية'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space16),
          Row(
            children: <Widget>[
              Expanded(
                child: _MacroTile(
                  icon: Icons.fitness_center_rounded,
                  grams: proteinGrams,
                  label: context.tr('Protein', 'البروتين'),
                  subtitle: context.tr('High Lean', 'صافي عالٍ'),
                  accentColor: _proteinColor,
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              Expanded(
                child: _MacroTile(
                  icon: Icons.grain_rounded,
                  grams: carbsGrams,
                  label: context.tr('Carbs', 'الكربوهيدرات'),
                  subtitle: context.tr('Complex', 'معقدة'),
                  accentColor: _carbsColor,
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              Expanded(
                child: _MacroTile(
                  icon: Icons.water_drop_outlined,
                  grams: fatGrams,
                  label: context.tr('Fat', 'الدهون'),
                  subtitle: context.tr('Unsaturated', 'غير مشبعة'),
                  accentColor: _fatColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MacroLegendItem extends StatelessWidget {
  const _MacroLegendItem({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 8.0,
          height: 8.0,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5.0),
        Text(
          label,
          style: AppTextStyles.labelSmall.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _MacroTile extends StatelessWidget {
  const _MacroTile({
    required this.icon,
    required this.grams,
    required this.label,
    required this.subtitle,
    required this.accentColor,
  });

  final IconData icon;
  final int grams;
  final String label;
  final String subtitle;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool isDark = colorScheme.brightness == Brightness.dark;
    final Color tileBg = isDark
        ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.45)
        : AppColors.background;
    final Color subtleBorder = isDark ? colorScheme.outline : AppColors.border;
    final Color secondaryText = isDark
        ? colorScheme.onSurfaceVariant
        : AppColors.textSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space8,
        vertical: AppSpacing.space12,
      ),
      decoration: BoxDecoration(
        color: tileBg,
        borderRadius: AppRadius.thumbnailBorderRadius,
        border: Border.all(color: subtleBorder, width: 1.0),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 20.0, color: accentColor),
          const SizedBox(height: AppSpacing.space4),
          RichText(
            text: TextSpan(
              children: <InlineSpan>[
                TextSpan(
                  text: '$grams',
                  style: AppTextStyles.tabular(AppTextStyles.headlineMedium)
                      .copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                ),
                TextSpan(
                  text: context.tr('g', 'جم'),
                  style: AppTextStyles.bodySmall.copyWith(color: secondaryText),
                ),
              ],
            ),
          ),
          const SizedBox(height: 2.0),
          Text(
            label,
            style: AppTextStyles.labelChip.copyWith(color: accentColor),
          ),
          const SizedBox(height: 2.0),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelSmall.copyWith(color: secondaryText),
          ),
        ],
      ),
    );
  }
}
