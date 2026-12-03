import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/ai_assistant_models.dart';

/// Interactive notification card for meal reminders, hydration prompts, and AI insights.
class NotificationReminderCard extends StatelessWidget {
  const NotificationReminderCard({
    required this.item,
    super.key,
    this.onLogDinner,
    this.onSnoozeDinner,
    this.onQuickAddWater,
    this.onViewReport,
  });

  final NotificationItem item;
  final VoidCallback? onLogDinner;
  final VoidCallback? onSnoozeDinner;
  final VoidCallback? onQuickAddWater;
  final VoidCallback? onViewReport;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: AppConstants.shortAnimation,
      opacity: item.isSnoozed ? 0.55 : 1.0,
      child: SehatiCard(
        elevation: SehatiElevationLevel.level1,
        padding: const EdgeInsets.all(AppSpacing.space16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _LeadingVisual(item: item),
            const SizedBox(width: AppSpacing.space12),
            Expanded(
              child: switch (item.category) {
                NotificationCategory.mealReminder => _MealReminderBody(
                    item: item,
                    onLogDinner: onLogDinner,
                    onSnoozeDinner: onSnoozeDinner,
                  ),
                NotificationCategory.hydration => _HydrationBody(
                    item: item,
                    onQuickAddWater: onQuickAddWater,
                  ),
                NotificationCategory.aiInsight => _AiInsightBody(
                    item: item,
                    onViewReport: onViewReport,
                  ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _LeadingVisual extends StatelessWidget {
  const _LeadingVisual({required this.item});

  final NotificationItem item;

  @override
  Widget build(BuildContext context) {
    Widget avatar;
    Color dotColor = AppColors.primary;

    switch (item.category) {
      case NotificationCategory.mealReminder:
        dotColor = AppColors.primary;
        avatar = ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: item.imageAssetPath != null
              ? Image.asset(
                  item.imageAssetPath!,
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                )
              : Container(
                  width: 48,
                  height: 48,
                  color: AppColors.primaryContainer,
                  child: const Icon(
                    Icons.restaurant_rounded,
                    color: AppColors.primary,
                  ),
                ),
        );
      case NotificationCategory.hydration:
        dotColor = AppColors.secondary;
        avatar = Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.secondaryContainer.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: const Icon(
            Icons.water_drop_outlined,
            color: AppColors.secondary,
            size: 26,
          ),
        );
      case NotificationCategory.aiInsight:
        dotColor = AppColors.accentAI;
        avatar = Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.accentAIContainer,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: const Icon(
            Icons.psychology_rounded,
            color: AppColors.accentAI,
            size: 26,
          ),
        );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        avatar,
        if (item.isUnread)
          Positioned(
            top: -3,
            right: -3,
            child: Container(
              width: 11,
              height: 11,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.surface, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}

class _MealReminderBody extends StatelessWidget {
  const _MealReminderBody({
    required this.item,
    this.onLogDinner,
    this.onSnoozeDinner,
  });

  final NotificationItem item;
  final VoidCallback? onLogDinner;
  final VoidCallback? onSnoozeDinner;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleSmall.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.space8),
            Text(
              item.timestampLabel,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        RichText(
          text: TextSpan(
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              height: 1.4,
            ),
            children: <TextSpan>[
              const TextSpan(text: 'You have '),
              TextSpan(
                text: '${item.remainingKcal ?? 630} kcal',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const TextSpan(
                text:
                    " remaining today. Don't forget to log your evening meal to keep your ",
              ),
              TextSpan(
                text: '${item.streakDays ?? 12}-day streak',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const TextSpan(text: ' alive! 🔥'),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space12),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space12,
            vertical: AppSpacing.space8,
          ),
          decoration: BoxDecoration(
            color: AppColors.accentAIContainer.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(AppRadius.xs),
          ),
          child: Row(
            children: <Widget>[
              const Icon(
                Icons.pie_chart_outline_rounded,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.space8),
              Expanded(
                child: Text(
                  'Target: ${_formatNumber(item.targetKcal ?? 2100)} kcal  •  Consumed: ${_formatNumber(item.consumedKcal ?? 1470)} kcal',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space12),
        Wrap(
          spacing: AppSpacing.space8,
          runSpacing: AppSpacing.space8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            CustomButton(
              text: item.isActionCompleted ? 'Logged!' : 'Log Now',
              isFullWidth: false,
              height: 40,
              borderRadius: AppRadius.sm,
              variant: item.isActionCompleted
                  ? CustomButtonVariant.secondary
                  : CustomButtonVariant.primary,
              leadingIcon: Icon(
                item.isActionCompleted
                    ? Icons.check_rounded
                    : Icons.restaurant_rounded,
                size: 17,
                color: item.isActionCompleted ? AppColors.primary : null,
              ),
              onPressed: item.isActionCompleted ? () {} : onLogDinner,
            ),
            TextButton(
              onPressed: item.isActionCompleted ? null : onSnoozeDinner,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                minimumSize: const Size(0, 40),
              ),
              child: Text(item.isSnoozed ? 'Snoozed 15m' : 'Snooze 15m'),
            ),
          ],
        ),
      ],
    );
  }

  static String _formatNumber(int value) {
    final String raw = value.toString();
    if (raw.length <= 3) return raw;
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < raw.length; i++) {
      final int remaining = raw.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(raw[i]);
    }
    return buffer.toString();
  }
}

class _HydrationBody extends StatelessWidget {
  const _HydrationBody({
    required this.item,
    this.onQuickAddWater,
  });

  final NotificationItem item;
  final VoidCallback? onQuickAddWater;

  @override
  Widget build(BuildContext context) {
    final double current = item.waterCurrentLiters ?? 1.8;
    final double goal = item.waterGoalLiters ?? 2.4;
    final int percent = (item.waterProgress * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleSmall.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.space8),
            Text(
              item.timestampLabel,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        RichText(
          text: TextSpan(
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              height: 1.4,
            ),
            children: <TextSpan>[
              const TextSpan(text: "Time to hydrate! You're at "),
              TextSpan(
                text: '${_formatLiters(current)}L',
                style: const TextStyle(
                  color: AppColors.secondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const TextSpan(text: ' of your '),
              TextSpan(
                text: '${_formatLiters(goal)}L',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const TextSpan(text: ' daily goal.'),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space12),
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'Hydration Progress',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.space8),
            Text(
              '$percent%',
              style: AppTextStyles.labelChip.copyWith(
                color: AppColors.secondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: AppRadius.pillBorderRadius,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: item.waterProgress),
            duration: AppConstants.mediumAnimation,
            builder: (BuildContext context, double value, _) {
              return LinearProgressIndicator(
                value: value,
                minHeight: 8,
                backgroundColor: AppColors.surfaceVariant,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(AppColors.secondary),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.space12),
        Wrap(
          spacing: AppSpacing.space12,
          runSpacing: AppSpacing.space8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            ElevatedButton.icon(
              onPressed: item.waterProgress >= 1.0 ? null : onQuickAddWater,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondaryContainer,
                foregroundColor: AppColors.secondary,
                disabledBackgroundColor: AppColors.surfaceVariant,
                disabledForegroundColor: AppColors.textMuted,
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                elevation: 0,
              ),
              icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
              label: const Text('Quick +250ml'),
            ),
            if (item.isActionCompleted)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.secondary,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Added!',
                    style: AppTextStyles.labelChip.copyWith(
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }

  static String _formatLiters(double liters) {
    final String fixed = liters.toStringAsFixed(2);
    if (fixed.endsWith('0')) {
      return liters.toStringAsFixed(1);
    }
    return fixed;
  }
}

class _AiInsightBody extends StatelessWidget {
  const _AiInsightBody({
    required this.item,
    this.onViewReport,
  });

  final NotificationItem item;
  final VoidCallback? onViewReport;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Row(
                children: <Widget>[
                  Flexible(
                    child: Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleSmall.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (item.badgeLabel != null) ...<Widget>[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentAIContainer,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        item.badgeLabel!,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.accentAI,
                          fontWeight: FontWeight.w700,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.space8),
            Text(
              item.timestampLabel,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        _buildInsightSummaryText(
          item.insightSummary ??
              'Your weekly metabolic projection is ready. You lost 0.5 kg ahead of target pace!',
        ),
        const SizedBox(height: AppSpacing.space12),
        Container(
          padding: const EdgeInsets.all(AppSpacing.space12),
          decoration: BoxDecoration(
            color: AppColors.accentAIContainer.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
                child: const Icon(
                  Icons.trending_down_rounded,
                  color: AppColors.accentAI,
                  size: 18,
                ),
              ),
              const SizedBox(width: AppSpacing.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      item.insightPredictedDate ?? 'Predicted Goal Date: Nov 18',
                      style: AppTextStyles.labelChip.copyWith(
                        color: AppColors.accentAI,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.insightExpenditureNote ??
                          'Metabolic expenditure +120 kcal/day vs last week',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space12),
        CustomButton(
          text: 'View Full Report',
          variant: CustomButtonVariant.ai,
          isFullWidth: false,
          height: 40,
          borderRadius: AppRadius.sm,
          trailingIcon: const Icon(Icons.chevron_right_rounded, size: 18),
          onPressed: onViewReport,
        ),
      ],
    );
  }

  Widget _buildInsightSummaryText(String summary) {
    const String highlight = '0.5 kg';
    final int index = summary.indexOf(highlight);
    final TextStyle baseStyle = AppTextStyles.bodyMedium.copyWith(
      color: AppColors.textSecondary,
      height: 1.4,
    );

    if (index == -1) {
      return Text(summary, style: baseStyle);
    }

    return RichText(
      text: TextSpan(
        style: baseStyle,
        children: <TextSpan>[
          TextSpan(text: summary.substring(0, index)),
          const TextSpan(
            text: highlight,
            style: TextStyle(
              color: AppColors.accentAI,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(text: summary.substring(index + highlight.length)),
        ],
      ),
    );
  }
}
