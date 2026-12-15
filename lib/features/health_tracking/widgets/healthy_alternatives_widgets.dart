part of '../screens/screen_16_healthy_alternatives.dart';

class _HealthyAlternativesHeader extends StatelessWidget {
  const _HealthyAlternativesHeader({
    required this.onBack,
    required this.onProfileTap,
    required this.onMoreTap,
  });

  final VoidCallback? onBack;
  final VoidCallback? onProfileTap;
  final VoidCallback onMoreTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space8),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.outline)),
      ),
      child: Row(
        children: <Widget>[
          IconButton(
            tooltip: context.tr('Go back', 'رجوع'),
            onPressed: onBack ?? () => Navigator.maybePop(context),
            icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          ),
          Expanded(
            child: Text(
              context.tr('Healthy Alternatives', 'بدائل صحية مقترحة'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.titleLarge.copyWith(color: colors.onSurface),
            ),
          ),
          IconButton(
            tooltip: context.tr('More options', 'خيارات إضافية'),
            onPressed: onMoreTap,
            icon: const Icon(Icons.more_vert),
          ),
          _ProfileButton(onPressed: onProfileTap),
        ],
      ),
    );
  }
}

class _ProfileButton extends StatelessWidget {
  const _ProfileButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Profile',
      onPressed: onPressed,
      icon: Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(
          color: AppColors.primaryDark,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.person_outline,
          size: 19,
          color: AppColors.onPrimary,
        ),
      ),
    );
  }
}

class _GoalBanner extends StatelessWidget {
  const _GoalBanner();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.space16),
      decoration: BoxDecoration(
        color: colors.tertiaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: AppColors.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.auto_awesome,
              color: AppColors.primaryDark,
              size: 21,
            ),
          ),
          const SizedBox(width: AppSpacing.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  context.tr('Smart Food Swaps', 'بدائل غذائية ذكية'),
                  style: AppTextStyles.titleMedium.copyWith(
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.space4),
                Text.rich(
                  TextSpan(
                    text: context.tr('Tailored to your ', 'مخصصة لهدف '),
                    children: <InlineSpan>[
                      TextSpan(
                        text: context.tr('Weight Loss', 'إنقاص الوزن'),
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(text: context.tr(' goal & ', ' و')),
                      TextSpan(
                        text: context.tr('High Protein target', 'رفع البروتين'),
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const TextSpan(text: '.'),
                    ],
                  ),
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.onSurfaceVariant,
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

class _CurrentMealCard extends StatelessWidget {
  const _CurrentMealCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.space16),
      decoration: _cardDecoration(),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space8,
                    vertical: AppSpacing.space4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.errorContainer,
                    borderRadius: AppRadius.pillBorderRadius,
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(Icons.swap_calls, size: 15, color: AppColors.error),
                      SizedBox(width: AppSpacing.space4),
                      Flexible(
                        child: Text(
                          'CURRENT MEAL TARGET',
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelSmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              const Flexible(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    Icon(
                      Icons.restaurant,
                      size: 15,
                      color: AppColors.textSecondary,
                    ),
                    SizedBox(width: AppSpacing.space4),
                    Flexible(
                      child: Text(
                        'Standard Plate',
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: const Icon(
                  Icons.dinner_dining,
                  size: 32,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: AppSpacing.space12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Creamy Alfredo Fettuccine Pasta',
                      style: AppTextStyles.titleMedium,
                    ),
                    SizedBox(height: AppSpacing.space4),
                    Text(
                      'Standard Restaurant Serving • High saturated fat',
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space12),
          const _NutritionMetrics(
            values: <String>['840', '18g', '86g', '48g'],
            labels: <String>['kcal', 'Protein', 'Carbs', 'Fat'],
            highlightedIndex: 0,
          ),
        ],
      ),
    );
  }
}

class _AlternativesHeading extends StatelessWidget {
  const _AlternativesHeading();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const Icon(Icons.psychology, color: AppColors.accentAI, size: 20),
        const SizedBox(width: AppSpacing.space4),
        const Expanded(
          child: Text(
            'Top Nutritional Alternatives',
            style: AppTextStyles.titleMedium,
          ),
        ),
        Text('2 matches calculated', style: AppTextStyles.labelSmall),
      ],
    );
  }
}

class _SimulationDisclaimer extends StatelessWidget {
  const _SimulationDisclaimer();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space12,
          vertical: AppSpacing.space8,
        ),
        decoration: BoxDecoration(
          color: AppColors.accentAIContainer,
          borderRadius: AppRadius.pillBorderRadius,
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.storage, size: 15, color: AppColors.accentAI),
            SizedBox(width: AppSpacing.space8),
            Flexible(
              child: Text(
                'Simulated Nutrition Engine • Sample nutrition values',
                textAlign: TextAlign.center,
                style: AppTextStyles.labelSmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

BoxDecoration _cardDecoration() {
  return BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(AppRadius.md),
    border: Border.all(color: AppColors.border),
    boxShadow: <BoxShadow>[
      BoxShadow(
        color: AppColors.textPrimary.withValues(alpha: 0.04),
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
    ],
  );
}
