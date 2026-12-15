import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/progress_mock_data.dart';

/// "Weekly Rhythm" bar chart card.
class WeeklyRhythmCard extends StatelessWidget {
  const WeeklyRhythmCard({
    super.key,
    this.completedDays = 5,
    this.streakDays = 4,
    this.bars = mockWeeklyRhythm,
    this.todayIndex = mockTodayIndex,
  });

  final int completedDays;
  final int streakDays;
  final List<WeeklyBar> bars;
  final int todayIndex;

  static const double _maxBar = 81;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return SehatiCard(
      padding: AppSpacing.cardPadding,
      borderRadius: AppRadius.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      context.tr('Weekly Rhythm', 'الإيقاع الأسبوعي'),
                      style: AppTextStyles.titleLarge.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      context.tr(
                        '$completedDays of 7 days completed target',
                        'تم إنجاز $completedDays من أصل 7 أيام',
                      ),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space12,
                  vertical: AppSpacing.space4,
                ),
                decoration: BoxDecoration(
                  color: colors.tertiaryContainer,
                  borderRadius: AppRadius.pillBorderRadius,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.stars_outlined,
                      size: 15,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: AppSpacing.space4),
                    Text(
                      context.tr('Streak: ${streakDays}d', 'سلسلة: $streakDays ي'),
                      style: AppTextStyles.labelChip.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space20),
          SizedBox(
            height: _maxBar + 32,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                for (int i = 0; i < bars.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(width: AppSpacing.space4),
                  Expanded(child: _bar(context, i)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bar(BuildContext context, int i) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final WeeklyBar bar = bars[i];
    final bool isToday = i == todayIndex;
    final bool isFuture = i > todayIndex;
    final Color color = isToday
        ? AppColors.primary
        : (isFuture ? colors.tertiaryContainer : colors.primaryContainer);

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: <Widget>[
        Container(
          height: _maxBar * bar.fraction,
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.xs),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space8),
        Text(
          bar.day,
          style: AppTextStyles.labelMedium.copyWith(
            fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
            color: isToday ? AppColors.primary : colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
