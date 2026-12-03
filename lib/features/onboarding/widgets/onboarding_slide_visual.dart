import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/onboarding_mock_data.dart';

/// Visual preview card rendered at the top of each onboarding slide.
class OnboardingSlideVisual extends StatelessWidget {
  const OnboardingSlideVisual({
    required this.slide,
    this.height = 280,
    super.key,
  });

  final OnboardingSlideData slide;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: AppShadows.level1,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Image.asset(
              slide.imagePath,
              fit: BoxFit.cover,
              errorBuilder: (
                BuildContext context,
                Object error,
                StackTrace? stackTrace,
              ) {
                return Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[
                        AppColors.primaryContainer,
                        AppColors.secondaryContainer,
                      ],
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      slide.badgeIcon,
                      size: 64,
                      color: AppColors.primary.withValues(alpha: 0.45),
                    ),
                  ),
                );
              },
            ),
            // Dark gradient scrim for crisp contrast on overlaid cards
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    const Color(0xFF1E293B).withValues(alpha: 0.10),
                    const Color(0xFF1E293B).withValues(alpha: 0.25),
                    const Color(0xFF1E293B).withValues(alpha: 0.78),
                  ],
                  stops: const <double>[0.0, 0.45, 1.0],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.space16),
              child: switch (slide.id) {
                0 => const _FoodRecognitionOverlay(),
                1 => const _MetabolicTargetOverlay(),
                _ => const _WeeklyProgressOverlay(),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _FoodRecognitionOverlay extends StatelessWidget {
  const _FoodRecognitionOverlay();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Top-left AI Scanner chip
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF4F46E5).withValues(alpha: 0.92),
                borderRadius: AppRadius.pillBorderRadius,
                boxShadow: AppShadows.level3AI,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.auto_awesome,
                    size: 15,
                    color: AppColors.onPrimary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    OnboardingMockData.slide1TopChip,
                    style: AppTextStyles.labelChip.copyWith(
                      color: AppColors.onPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.space8),
            // Floating detected meal annotation card aligned right
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space12,
                  vertical: AppSpacing.space8 + 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  boxShadow: AppShadows.level2,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          OnboardingMockData.slide1DetectedMeal,
                          style: AppTextStyles.labelChip.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          OnboardingMockData.slide1DetectedStats,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        // Bottom Macro Split Pill Bar
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space12,
            vertical: AppSpacing.space8 + 2,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(AppRadius.sm),
            boxShadow: AppShadows.level2,
          ),
          child: const Row(
            children: <Widget>[
              Expanded(
                child: _MacroMetricColumn(
                  value: OnboardingMockData.slide1Protein,
                  label: 'Protein',
                  valueColor: AppColors.primary,
                ),
              ),
              _VerticalBarDivider(),
              Expanded(
                child: _MacroMetricColumn(
                  value: OnboardingMockData.slide1Carbs,
                  label: 'Carbs',
                  valueColor: AppColors.secondary,
                ),
              ),
              _VerticalBarDivider(),
              Expanded(
                child: _MacroMetricColumn(
                  value: OnboardingMockData.slide1Fats,
                  label: 'Fats',
                  valueColor: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MacroMetricColumn extends StatelessWidget {
  const _MacroMetricColumn({
    required this.value,
    required this.label,
    required this.valueColor,
  });

  final String value;
  final String label;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          value,
          style: AppTextStyles.tabular(
            AppTextStyles.labelButton.copyWith(color: valueColor),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _VerticalBarDivider extends StatelessWidget {
  const _VerticalBarDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 26,
      color: AppColors.border,
    );
  }
}

class _MetabolicTargetOverlay extends StatelessWidget {
  const _MetabolicTargetOverlay();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.secondaryContainer,
                  borderRadius: AppRadius.pillBorderRadius,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.tune,
                      size: 15,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        OnboardingMockData.slide2TopChip,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelChip.copyWith(
                          color: AppColors.secondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.space8),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.92),
                borderRadius: AppRadius.pillBorderRadius,
              ),
              child: Text(
                OnboardingMockData.slide2BmrBadge,
                style: AppTextStyles.tabular(
                  AppTextStyles.labelChip.copyWith(color: AppColors.primary),
                ),
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(AppSpacing.space12 + 2),
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(AppRadius.sm),
            boxShadow: AppShadows.level2,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        OnboardingMockData.slide2DeficitLabel,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        OnboardingMockData.slide2TargetValue,
                        style: AppTextStyles.tabular(
                          AppTextStyles.titleSmall.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      color: AppColors.secondaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.flag_rounded,
                      size: 20,
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space8 + 2),
              ClipRRect(
                borderRadius: AppRadius.pillBorderRadius,
                child: const LinearProgressIndicator(
                  value: OnboardingMockData.slide2Progress,
                  minHeight: AppConstants.macroProgressBarHeight,
                  backgroundColor: AppColors.surfaceVariant,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ),
              const SizedBox(height: AppSpacing.space8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    OnboardingMockData.slide2BasalBurn,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    OnboardingMockData.slide2Tdee,
                    style: AppTextStyles.tabular(
                      AppTextStyles.bodySmall.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WeeklyProgressOverlay extends StatelessWidget {
  const _WeeklyProgressOverlay();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.92),
                  borderRadius: AppRadius.pillBorderRadius,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.trending_up_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        OnboardingMockData.slide3TopChip,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelChip.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.space8),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: AppRadius.pillBorderRadius,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.local_fire_department_rounded,
                    size: 14,
                    color: AppColors.onPrimary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    OnboardingMockData.slide3AdherenceBadge,
                    style: AppTextStyles.labelChip.copyWith(
                      color: AppColors.onPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(AppSpacing.space12 + 2),
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(AppRadius.sm),
            boxShadow: AppShadows.level2,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    OnboardingMockData.slide3ChartTitle,
                    style: AppTextStyles.labelChip.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    OnboardingMockData.slide3CycleDelta,
                    style: AppTextStyles.tabular(
                      AppTextStyles.labelChip.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space12),
              SizedBox(
                height: 64,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: OnboardingMockData.weeklyAdherenceBars.map((
                    WeeklyAdherenceBar bar,
                  ) {
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: <Widget>[
                            Expanded(
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: FractionallySizedBox(
                                  heightFactor: bar.heightFactor,
                                  widthFactor: 1.0,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: bar.isHighlighted
                                          ? AppColors.primary
                                          : AppColors.primaryContainer,
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(4),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              bar.dayLabel,
                              style: AppTextStyles.labelSmall.copyWith(
                                color: bar.isHighlighted
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                                fontWeight: bar.isHighlighted
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
