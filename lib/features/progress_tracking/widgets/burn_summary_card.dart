import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/progress_mock_data.dart';

/// "Today's Dynamic Burn" card with progress ring + two mini stats.
class BurnSummaryCard extends StatelessWidget {
  const BurnSummaryCard({
    super.key,
    required this.burned,
    required this.goal,
    required this.activeMinutes,
    required this.steps,
  });

  final int burned;
  final int goal;
  final int activeMinutes;
  final int steps;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final double progress = (burned / goal).clamp(0.0, 1.0).toDouble();
    return SehatiCard(
      padding: AppSpacing.heroCardPadding,
      borderRadius: AppRadius.lg,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              colors.surface,
              isDark ? colors.primaryContainer : AppColors.primaryContainer,
            ],
          ),
          borderRadius: const BorderRadius.all(Radius.circular(AppRadius.sm)),
        ),
        padding: const EdgeInsets.all(AppSpacing.space12),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        context.tr("TODAY'S DYNAMIC BURN", 'حرق السعرات اليوم'),
                        style: AppTextStyles.labelSmall.copyWith(
                          color: colors.onSurfaceVariant,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text.rich(
                          TextSpan(
                            children: <InlineSpan>[
                              TextSpan(
                                text: '$burned',
                                style: AppTextStyles.metricDisplay.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                              TextSpan(
                                text: context.tr(' / $goal kcal', ' / $goal سعرة'),
                                style: AppTextStyles.titleLarge.copyWith(
                                  color: colors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.space8),
                SizedBox(
                  width: 84,
                  height: 84,
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      CustomPaint(
                        size: const Size(84, 84),
                        painter: _RingPainter(progress),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(
                            Icons.local_fire_department_outlined,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          Text(
                            '${(progress * 100).round()}%',
                            style: AppTextStyles.tabular(
                              AppTextStyles.labelChip.copyWith(
                                color: colors.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.space16),
            Row(
              children: <Widget>[
                Expanded(
                  child: _MiniStat(
                    icon: Icons.timer_outlined,
                    iconBg: colors.primaryContainer,
                    iconColor: AppColors.primary,
                    label: context.tr('Active Time', 'وقت النشاط'),
                    value: Text.rich(
                      TextSpan(
                        children: <InlineSpan>[
                          TextSpan(
                            text: '$activeMinutes',
                            style: AppTextStyles.tabular(
                              AppTextStyles.titleLarge.copyWith(
                                color: colors.onSurface,
                              ),
                            ),
                          ),
                          TextSpan(
                            text: context.tr(' mins', ' د'),
                            style: AppTextStyles.bodySmall.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.space12),
                Expanded(
                  child: _MiniStat(
                    icon: Icons.directions_walk,
                    iconBg: colors.secondaryContainer,
                    iconColor: AppColors.secondary,
                    label: context.tr('Daily Steps', 'الخطوات اليومية'),
                    value: Text.rich(
                      TextSpan(
                        children: <InlineSpan>[
                          TextSpan(
                            text: formatNumber(steps),
                            style: AppTextStyles.tabular(
                              AppTextStyles.titleLarge.copyWith(
                                color: colors.onSurface,
                              ),
                            ),
                          ),
                          TextSpan(
                            text: ' / ${formatNumber(mockStepsGoal)}',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.space12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: colors.outline),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: AppSpacing.space8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall,
                ),
                const SizedBox(height: 2),
                DefaultTextStyle.merge(
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  child: value,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = size.width / 2;

    canvas.drawCircle(
      center,
      radius,
      Paint()..color = AppColors.accentAIContainer,
    );
    canvas.drawCircle(
      center,
      radius - 14,
      Paint()..color = AppColors.surface,
    );

    final Rect ringRect = Rect.fromCircle(center: center, radius: radius - 7);
    final Paint track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..color = AppColors.border;
    canvas.drawArc(ringRect, 0, math.pi * 2, false, track);

    final Paint arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..color = AppColors.primary;
    canvas.drawArc(ringRect, -math.pi / 2, math.pi * 2 * progress, false, arc);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.progress != progress;
}
