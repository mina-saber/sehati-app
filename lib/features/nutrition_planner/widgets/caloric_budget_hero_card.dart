import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/nutrition_planner_models.dart';
import 'nutrition_planner_formatters.dart';

/// Caloric budget bento card displayed at the top of Screen 14.
///
/// Supports both Day View (with animated circular progress gauge and remaining
/// / pace sub-cards) and Weekly Trend (with 7-day interactive bar chart).
class CaloricBudgetHeroCard extends StatefulWidget {
  const CaloricBudgetHeroCard({
    required this.summary,
    required this.isWeeklyMode,
    required this.weeklyPoints,
    super.key,
  });

  final NutritionDaySummary summary;
  final bool isWeeklyMode;
  final List<WeeklyNutritionDayPoint> weeklyPoints;

  @override
  State<CaloricBudgetHeroCard> createState() => _CaloricBudgetHeroCardState();
}

class _CaloricBudgetHeroCardState extends State<CaloricBudgetHeroCard> {
  int _selectedWeekDayIndex = 2; // Wed by default.

  @override
  Widget build(BuildContext context) {
    if (widget.isWeeklyMode) {
      return _buildWeeklyTrendCard();
    }
    return _buildDayViewCard();
  }

  Widget _buildDayViewCard() {
    final NutritionDaySummary summary = widget.summary;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool isDark = colorScheme.brightness == Brightness.dark;
    final Color secondaryText = isDark
        ? colorScheme.onSurfaceVariant
        : AppColors.textSecondary;

    return SehatiCard(
      padding: AppSpacing.heroCardPadding,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned(
            right: -36,
            top: -36,
            child: IgnorePointer(
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(alpha: 0.05),
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          context.tr('CALORIC BUDGET', 'ميزانية السعرات'),
                          style: AppTextStyles.labelSmall.copyWith(
                            color: secondaryText,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.space4),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.end,
                          spacing: AppSpacing.space4,
                          children: <Widget>[
                            Text(
                              NutritionPlannerFormatters.formatNumber(
                                summary.consumedCalories,
                              ),
                              style: AppTextStyles.displayMedium.copyWith(
                                fontSize: 30,
                                height: 1.05,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 3),
                              child: Text(
                                '/ ${NutritionPlannerFormatters.formatNumber(summary.targetCalories)} ${context.tr('kcal', 'سعرة')}',
                                style: AppTextStyles.tabular(
                                  AppTextStyles.bodySmall.copyWith(
                                    color: secondaryText,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.space8),
                        Row(
                          children: <Widget>[
                            const Icon(
                              Icons.check_circle_outline_rounded,
                              size: 16,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: AppSpacing.space4),
                            Flexible(
                              child: Text(
                                context.tr(
                                  '${summary.caloriePercentage}% of daily recommendation',
                                  '${summary.caloriePercentage}% من الاحتياج اليومي',
                                ),
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: secondaryText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space12),
                  _AnimatedCalorieRing(
                    progress: summary.calorieRatio,
                    percentageLabel: '${summary.caloriePercentage}%',
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space16),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _CaloricSubMetricTile(
                      icon: Icons.local_fire_department_rounded,
                      iconColor: AppColors.primary,
                      iconBackground: AppColors.primaryContainer,
                      label: context.tr('Remaining', 'المتبقي'),
                      value:
                          '${NutritionPlannerFormatters.formatNumber(summary.remainingCalories)} ${context.tr('kcal', 'سعرة')}',
                      valueColor: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space8),
                  Expanded(
                    child: _CaloricSubMetricTile(
                      icon: Icons.monitor_heart_rounded,
                      iconColor: AppColors.accentAI,
                      iconBackground: AppColors.accentAIContainer,
                      label: context.tr('Pace Status', 'معدل الالتزام'),
                      value: _localizedPaceStatus(summary.paceStatus),
                      valueColor: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _localizedPaceStatus(String raw) {
    return switch (raw.trim().toLowerCase()) {
      'on track' => context.tr('On Track', 'على المسار'),
      'over target' => context.tr('Over Target', 'تجاوز الهدف'),
      'slightly under' => context.tr('Slightly Under', 'أقل قليلاً'),
      'behind' => context.tr('Behind', 'متأخر'),
      _ => raw,
    };
  }

  Widget _buildWeeklyTrendCard() {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool isDark = colorScheme.brightness == Brightness.dark;
    final Color secondaryText = isDark
        ? colorScheme.onSurfaceVariant
        : AppColors.textSecondary;
    final Color innerBg = isDark
        ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.45)
        : AppColors.background;
    final List<WeeklyNutritionDayPoint> points = widget.weeklyPoints;
    final int avgCalories = points.isEmpty
        ? 0
        : (points.fold<int>(0, (int s, WeeklyNutritionDayPoint p) => s + p.calories) /
                points.length)
            .round();
    final int target = points.isEmpty ? 1750 : points.first.targetCalories;
    final double avgRatio = target <= 0 ? 0.0 : (avgCalories / target).clamp(0.0, 1.0);
    final WeeklyNutritionDayPoint selected = points[_selectedWeekDayIndex];

    return SehatiCard(
      padding: AppSpacing.heroCardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      context.tr(
                        '7-DAY AVERAGE INTAKE',
                        'متوسط السعرات (7 أيام)',
                      ),
                      style: AppTextStyles.labelSmall.copyWith(
                        color: secondaryText,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space4),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.end,
                      spacing: AppSpacing.space4,
                      children: <Widget>[
                        Text(
                          NutritionPlannerFormatters.formatNumber(avgCalories),
                          style: AppTextStyles.displayMedium.copyWith(
                            fontSize: 30,
                            height: 1.05,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: Text(
                            '/ ${NutritionPlannerFormatters.formatNumber(target)} ${context.tr('kcal', 'سعرة')}',
                            style: AppTextStyles.tabular(
                              AppTextStyles.bodySmall.copyWith(
                                color: secondaryText,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              _AnimatedCalorieRing(
                progress: avgRatio,
                percentageLabel: '${(avgRatio * 100).round()}%',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space16),
          SizedBox(
            height: 108,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List<Widget>.generate(points.length, (int index) {
                final WeeklyNutritionDayPoint point = points[index];
                final bool isSelected = index == _selectedWeekDayIndex;
                final double barFactor =
                    (point.calories / 2000).clamp(0.25, 1.0);

                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedWeekDayIndex = index),
                    behavior: HitTestBehavior.opaque,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: <Widget>[
                        Text(
                          '${point.calories}',
                          style: AppTextStyles.tabular(
                            AppTextStyles.labelSmall.copyWith(
                              fontSize: 10,
                              color: isSelected
                                  ? AppColors.primary
                                  : secondaryText,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedContainer(
                          duration: AppConstants.shortAnimation,
                          width: 22,
                          height: 62 * barFactor,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(AppRadius.xs),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          point.dayLabel,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: isSelected
                                ? colorScheme.onSurface
                                : secondaryText,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: AppSpacing.space12),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space12,
              vertical: AppSpacing.space8,
            ),
            decoration: BoxDecoration(
              color: innerBg,
              borderRadius: AppRadius.thumbnailBorderRadius,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  '${selected.dayLabel}: ${NutritionPlannerFormatters.formatNumber(selected.calories)} ${context.tr('kcal', 'سعرة')}',
                  style: AppTextStyles.labelChip.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                Text(
                  '${selected.proteinGrams}${context.tr('g P', 'جم ب')} · ${selected.carbsGrams}${context.tr('g C', 'جم ك')} · ${selected.fatGrams}${context.tr('g F', 'جم د')}',
                  style: AppTextStyles.tabular(
                    AppTextStyles.bodySmall.copyWith(
                      color: secondaryText,
                    ),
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

class _AnimatedCalorieRing extends StatelessWidget {
  const _AnimatedCalorieRing({
    required this.progress,
    required this.percentageLabel,
  });

  final double progress;
  final String percentageLabel;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 78,
      height: 78,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: progress),
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeOutCubic,
        builder: (BuildContext context, double value, Widget? child) {
          return CustomPaint(
            painter: _CalorieRingPainter(
              progress: value,
              trackColor: AppColors.surfaceVariant,
              activeColor: AppColors.primary,
            ),
            child: Center(
              child: Text(
                percentageLabel,
                style: AppTextStyles.tabular(
                  AppTextStyles.titleSmall.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CalorieRingPainter extends CustomPainter {
  const _CalorieRingPainter({
    required this.progress,
    required this.trackColor,
    required this.activeColor,
  });

  final double progress;
  final Color trackColor;
  final Color activeColor;

  @override
  void paint(Canvas canvas, Size size) {
    const double strokeWidth = 6.5;
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final Paint trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final Paint activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CalorieRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.activeColor != activeColor;
  }
}

class _CaloricSubMetricTile extends StatelessWidget {
  const _CaloricSubMetricTile({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool isDark = colorScheme.brightness == Brightness.dark;
    final Color tileBg = isDark
        ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.45)
        : AppColors.background;
    final Color secondaryText = isDark
        ? colorScheme.onSurfaceVariant
        : AppColors.textSecondary;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.space8),
      decoration: BoxDecoration(
        color: tileBg,
        borderRadius: AppRadius.thumbnailBorderRadius,
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(AppRadius.xs),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: AppSpacing.space8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: secondaryText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.tabular(
                    AppTextStyles.titleSmall.copyWith(
                      fontSize: 15,
                      color: valueColor,
                      fontWeight: FontWeight.w700,
                    ),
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
