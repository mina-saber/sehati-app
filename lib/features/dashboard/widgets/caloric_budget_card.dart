import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/dashboard_mock_data.dart';

/// Caloric Budget ring & macro breakdown card for Screen 09 (Home Dashboard).
class CaloricBudgetCard extends StatelessWidget {
  const CaloricBudgetCard({
    required this.dashboardState,
    this.onTap,
    super.key,
  });

  final HomeDashboardState dashboardState;
  final VoidCallback? onTap;

  String _formatNumber(int value) {
    final String str = value.toString();
    if (str.length <= 3) return str;
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      final int reverseIndex = str.length - i;
      if (i > 0 && reverseIndex % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(str[i]);
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    return SehatiCard(
      padding: const EdgeInsets.all(AppSpacing.space16),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              const Row(
                children: <Widget>[
                  Icon(
                    Icons.local_fire_department_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  SizedBox(width: AppSpacing.space8),
                  Text('Caloric Budget', style: AppTextStyles.titleSmall),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space12,
                  vertical: AppSpacing.space4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: AppRadius.pillBorderRadius,
                ),
                child: Text(
                  'Goal: ${_formatNumber(dashboardState.calorieGoal)} kcal',
                  style: AppTextStyles.tabular(
                    AppTextStyles.labelChip.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space16),
          // Ring + Consumed / Burned split
          Row(
            children: <Widget>[
              Expanded(
                flex: 5,
                child: Center(
                  child: SizedBox(
                    width: 112,
                    height: 112,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(
                        begin: 0,
                        end: dashboardState.calorieProgress,
                      ),
                      duration: const Duration(milliseconds: 650),
                      curve: Curves.easeOutCubic,
                      builder: (BuildContext context, double progress, _) {
                        return CustomPaint(
                          painter: _CalorieRingPainter(
                            progress: progress,
                            trackColor: AppColors.surfaceVariant,
                            progressColor: AppColors.primaryDark,
                          ),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  _formatNumber(
                                    dashboardState.caloriesRemaining,
                                  ),
                                  style: AppTextStyles.tabular(
                                    AppTextStyles.displayMedium.copyWith(
                                      fontSize: 28,
                                      height: 1.05,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'KCAL LEFT',
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.space12),
              Expanded(
                flex: 7,
                child: Column(
                  children: <Widget>[
                    _CalorieStatPill(
                      dotColor: AppColors.primary,
                      label: 'Consumed',
                      value: _formatNumber(dashboardState.caloriesConsumed),
                      valueColor: AppColors.textPrimary,
                    ),
                    const SizedBox(height: AppSpacing.space8),
                    _CalorieStatPill(
                      dotColor: AppColors.accentAI,
                      label: 'Burned',
                      value: '-${_formatNumber(dashboardState.caloriesBurned)}',
                      valueColor: AppColors.accentAI,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space16),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: AppSpacing.space12),
          // Macro Progress Bars
          _MacroProgressRow(
            label: 'Protein',
            dotColor: AppColors.macroProtein,
            consumedGrams: dashboardState.proteinConsumedGrams,
            goalGrams: dashboardState.proteinGoalGrams,
          ),
          const SizedBox(height: AppSpacing.space8),
          _MacroProgressRow(
            label: 'Carbs',
            dotColor: AppColors.macroCarbs,
            consumedGrams: dashboardState.carbsConsumedGrams,
            goalGrams: dashboardState.carbsGoalGrams,
          ),
          const SizedBox(height: AppSpacing.space8),
          _MacroProgressRow(
            label: 'Fats',
            dotColor: AppColors.macroFat,
            consumedGrams: dashboardState.fatsConsumedGrams,
            goalGrams: dashboardState.fatsGoalGrams,
          ),
        ],
      ),
    );
  }
}

class _CalorieRingPainter extends CustomPainter {
  const _CalorieRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    const double strokeWidth = 9.0;
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final Paint trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final Paint arcPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress.clamp(0.0, 1.0),
        false,
        arcPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CalorieRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColor != progressColor;
  }
}

class _CalorieStatPill extends StatelessWidget {
  const _CalorieStatPill({
    required this.dotColor,
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final Color dotColor;
  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space8,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: RichText(
                text: TextSpan(
                  children: <InlineSpan>[
                    TextSpan(
                      text: value,
                      style: AppTextStyles.tabular(
                        AppTextStyles.labelButton.copyWith(color: valueColor),
                      ),
                    ),
                    TextSpan(
                      text: ' kcal',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MacroProgressRow extends StatelessWidget {
  const _MacroProgressRow({
    required this.label,
    required this.dotColor,
    required this.consumedGrams,
    required this.goalGrams,
  });

  final String label;
  final Color dotColor;
  final int consumedGrams;
  final int goalGrams;

  @override
  Widget build(BuildContext context) {
    final double ratio =
        goalGrams == 0 ? 0.0 : (consumedGrams / goalGrams).clamp(0.0, 1.0);
    final int percent = goalGrams == 0 ? 0 : ((consumedGrams / goalGrams) * 100).floor();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: AppTextStyles.labelChip.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            RichText(
              text: TextSpan(
                style: AppTextStyles.tabular(
                  AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                children: <InlineSpan>[
                  TextSpan(
                    text: '${consumedGrams}g',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextSpan(text: ' / ${goalGrams}g '),
                  TextSpan(
                    text: '($percent%)',
                    style: TextStyle(
                      color: dotColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: AppRadius.pillBorderRadius,
          child: Container(
            height: 6,
            width: double.infinity,
            color: AppColors.surfaceVariant,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: ratio),
              duration: AppConstants.mediumAnimation,
              curve: Curves.easeOutCubic,
              builder: (BuildContext context, double value, _) {
                return FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: value,
                  child: Container(
                    decoration: BoxDecoration(
                      color: dotColor,
                      borderRadius: AppRadius.pillBorderRadius,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
