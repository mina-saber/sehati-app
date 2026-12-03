import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/ai_assistant_models.dart';

/// Motivational streak card with 7-day completion indicators.
class StreakMomentumCard extends StatelessWidget {
  const StreakMomentumCard({
    required this.streakDays,
    required this.days,
    super.key,
    this.topPercentileLabel = 'TOP 5%',
  });

  final int streakDays;
  final String topPercentileLabel;
  final List<StreakDayStatus> days;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.space16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            AppColors.accentAIContainer.withValues(alpha: 0.65),
            AppColors.accentAIContainer.withValues(alpha: 0.95),
          ],
        ),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: AppColors.accentAI.withValues(alpha: 0.14),
        ),
        boxShadow: AppShadows.level1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: const Icon(
                  Icons.local_fire_department_rounded,
                  color: AppColors.primary,
                  size: 26,
                ),
              ),
              const SizedBox(width: AppSpacing.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(
                          '$streakDays-Day Health Streak!',
                          style: AppTextStyles.titleMedium.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryContainer,
                            borderRadius: AppRadius.pillBorderRadius,
                          ),
                          child: Text(
                            topPercentileLabel,
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.secondary,
                              fontWeight: FontWeight.w700,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Logging mindfully boosts goal success by 78%.',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: days
                .map((StreakDayStatus day) => _DayIndicator(day: day))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _DayIndicator extends StatelessWidget {
  const _DayIndicator({required this.day});

  final StreakDayStatus day;

  @override
  Widget build(BuildContext context) {
    final Color labelColor = day.isToday
        ? AppColors.primary
        : day.isLocked
            ? AppColors.textMuted
            : AppColors.textSecondary;

    Widget circle;
    if (day.isCompleted) {
      circle = Container(
        width: 28,
        height: 28,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.check_rounded,
          color: AppColors.onPrimary,
          size: 16,
        ),
      );
    } else if (day.isToday) {
      circle = Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: AppColors.primaryContainer,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
          boxShadow: AppShadows.level1,
        ),
        child: const Center(
          child: Text('🔥', style: TextStyle(fontSize: 13)),
        ),
      );
    } else {
      circle = Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.7),
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
        ),
        child: const Icon(
          Icons.lock_outline_rounded,
          color: AppColors.textMuted,
          size: 13,
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          day.dayLabel,
          style: AppTextStyles.labelSmall.copyWith(
            color: labelColor,
            fontWeight: day.isToday ? FontWeight.w700 : FontWeight.w600,
            fontSize: 10,
          ),
        ),
        const SizedBox(height: 6),
        circle,
      ],
    );
  }
}
