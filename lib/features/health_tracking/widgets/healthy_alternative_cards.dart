part of '../screens/screen_16_healthy_alternatives.dart';

class _FeaturedAlternativeCard extends StatelessWidget {
  const _FeaturedAlternativeCard({
    required this.alternative,
    required this.isSelected,
    required this.onSelect,
    required this.onLogDiary,
  });

  final FoodAlternative alternative;
  final bool isSelected;
  final VoidCallback onSelect;
  final VoidCallback onLogDiary;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space12,
              vertical: AppSpacing.space8,
            ),
            color: AppColors.primaryDark,
            child: Row(
              children: <Widget>[
                const Icon(
                  Icons.verified,
                  color: AppColors.primaryContainer,
                  size: 17,
                ),
                const SizedBox(width: AppSpacing.space4),
                Expanded(
                  child: Text(
                    '${alternative.badge} • ${alternative.match}% MATCH',
                    style: AppTextStyles.labelChip.copyWith(
                      color: AppColors.onPrimary,
                    ),
                  ),
                ),
                _CalorieBadge(value: alternative.calorieDifference),
              ],
            ),
          ),
          Stack(
            alignment: Alignment.bottomLeft,
            children: <Widget>[
              (alternative.imagePath.startsWith('http://') ||
                      alternative.imagePath.startsWith('https://'))
                  ? Image.network(
                      alternative.imagePath,
                      height: 184,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (
                        BuildContext context,
                        Object error,
                        StackTrace? stackTrace,
                      ) =>
                          const _FoodImageFallback(height: 184),
                    )
                  : Image.asset(
                      alternative.imagePath,
                      height: 184,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (
                        BuildContext context,
                        Object error,
                        StackTrace? stackTrace,
                      ) =>
                          const _FoodImageFallback(height: 184),
                    ),
              Container(
                height: 74,
                padding: const EdgeInsets.all(AppSpacing.space12),
                alignment: Alignment.bottomLeft,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[Colors.transparent, Color(0xB3000000)],
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.space8,
                        vertical: AppSpacing.space4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentAI,
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                      ),
                      child: Text(
                        'AI Curated',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.onPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space8),
                    Expanded(
                      child: Text(
                        alternative.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.onPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.space16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(alternative.title, style: AppTextStyles.titleLarge),
                const SizedBox(height: AppSpacing.space12),
                _NutritionMetrics(
                  values: <String>[
                    '${alternative.calories}',
                    '${alternative.protein}g',
                    '${alternative.carbs}g',
                    '${alternative.fat}g',
                  ],
                  labels: <String>[
                    '${alternative.calorieDifference} kcal',
                    '+${alternative.proteinDifference}g P',
                    '${alternative.carbsDifference}g C',
                    '${alternative.fatDifference}g F',
                  ],
                  highlightedIndex: 0,
                ),
                const SizedBox(height: AppSpacing.space12),
                _ProteinDensityBar(value: alternative.proteinDensity ?? 0),
                const SizedBox(height: AppSpacing.space12),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.space12),
                  decoration: BoxDecoration(
                    color: AppColors.accentAIContainer,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Icon(
                        Icons.insights,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: AppSpacing.space8),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            text: 'Why it works: ',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                            children: <InlineSpan>[
                              TextSpan(
                                text: alternative.insight,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                          style: AppTextStyles.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.space16),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _ActionButton(
                        label: isSelected ? 'Selected' : 'Select Alternative',
                        icon: isSelected
                            ? Icons.check_circle
                            : Icons.check_circle_outline,
                        primary: true,
                        onPressed: onSelect,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space8),
                    _ActionButton(
                      label: 'Log Diary',
                      icon: Icons.add_task,
                      onPressed: onLogDiary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactAlternativeCard extends StatelessWidget {
  const _CompactAlternativeCard({
    required this.alternative,
    required this.isSelected,
    required this.onSelect,
    required this.onLogDiary,
  });

  final FoodAlternative alternative;
  final bool isSelected;
  final VoidCallback onSelect;
  final VoidCallback onLogDiary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.space16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Flexible(child: _MatchBadge(alternative: alternative)),
              const SizedBox(width: AppSpacing.space8),
              _CalorieBadge(value: alternative.calorieDifference),
            ],
          ),
          const SizedBox(height: AppSpacing.space12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: Image.asset(
                  alternative.imagePath,
                  width: 64,
                  height: 64,
                  fit: BoxFit.cover,
                  errorBuilder: (
                    BuildContext context,
                    Object error,
                    StackTrace? stackTrace,
                  ) => const _FoodImageFallback(height: 64, width: 64),
                ),
              ),
              const SizedBox(width: AppSpacing.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(alternative.title, style: AppTextStyles.titleMedium),
                    const SizedBox(height: AppSpacing.space4),
                    Text(
                      alternative.description,
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space12),
          _NutritionMetrics(
            values: <String>[
              '${alternative.calories}',
              '${alternative.protein}g',
              '${alternative.carbs}g',
              '${alternative.fat}g',
            ],
            labels: <String>[
              'kcal',
              '+${alternative.proteinDifference}g P',
              '${alternative.carbsDifference}g C',
              '${alternative.fatDifference}g F',
            ],
          ),
          const SizedBox(height: AppSpacing.space12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Icon(
                Icons.fiber_manual_record,
                size: 12,
                color: AppColors.secondary,
              ),
              const SizedBox(width: AppSpacing.space8),
              Expanded(
                child: Text(
                  alternative.insight,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space12),
          Row(
            children: <Widget>[
              Expanded(
                child: _ActionButton(
                  label: isSelected
                      ? context.tr('Selected', 'تم الاختيار')
                      : context.tr('Select Swap', 'اختيار البديل'),
                  icon: isSelected ? Icons.check_circle : Icons.swap_horiz,
                  primary: false,
                  onPressed: onSelect,
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              _ActionButton(
                label: context.tr('Log Diary', 'تسجيل'),
                icon: Icons.add_task,
                onPressed: onLogDiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MatchBadge extends StatelessWidget {
  const _MatchBadge({required this.alternative});

  final FoodAlternative alternative;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space8,
        vertical: AppSpacing.space4,
      ),
      decoration: BoxDecoration(
        color: AppColors.secondaryContainer,
        borderRadius: AppRadius.pillBorderRadius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(Icons.bolt, size: 14, color: AppColors.secondary),
          const SizedBox(width: AppSpacing.space4),
          Flexible(
            child: Text(
              '${alternative.badge} • ${alternative.match}% Match',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.secondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CalorieBadge extends StatelessWidget {
  const _CalorieBadge({required this.value});

  final int value;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$value kcal',
      style: AppTextStyles.labelChip.copyWith(color: AppColors.primaryDark),
    );
  }
}

class _NutritionMetrics extends StatelessWidget {
  const _NutritionMetrics({
    required this.values,
    required this.labels,
    this.highlightedIndex,
  });

  final List<String> values;
  final List<String> labels;
  final int? highlightedIndex;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space8,
        vertical: AppSpacing.space12,
      ),
      decoration: BoxDecoration(
        color: AppColors.accentAIContainer,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        children: List<Widget>.generate(values.length, (int index) {
          final bool highlighted = index == highlightedIndex;
          final Color valueColor = highlighted
              ? (values[index] == '840'
                    ? AppColors.error
                    : AppColors.primaryDark)
              : AppColors.textPrimary;
          return Expanded(
            child: Column(
              children: <Widget>[
                Text(
                  values[index],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(color: valueColor),
                ),
                const SizedBox(height: AppSpacing.space4),
                Text(
                  labels[index],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: highlighted
                        ? AppColors.primaryDark
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _ProteinDensityBar extends StatelessWidget {
  const _ProteinDensityBar({required this.value});

  final int value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            const Expanded(
              child: Text(
                'Protein Density Boost',
                style: AppTextStyles.bodySmall,
              ),
            ),
            Text(
              '$value% of original',
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.primaryDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space4),
        ClipRRect(
          borderRadius: AppRadius.pillBorderRadius,
          child: LinearProgressIndicator(
            value: (value / 300).clamp(0, 1),
            minHeight: 8,
            backgroundColor: AppColors.surfaceVariant,
            color: AppColors.primaryDark,
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.primary = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final Color background = primary
        ? AppColors.primaryDark
        : AppColors.accentAIContainer;
    final Color foreground = primary
        ? AppColors.onPrimary
        : AppColors.textPrimary;

    return SizedBox(
      height: primary ? 44 : 42,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: primary ? MainAxisSize.max : MainAxisSize.min,
              children: <Widget>[
                Icon(icon, size: 17, color: foreground),
                const SizedBox(width: AppSpacing.space4),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelSmall.copyWith(color: foreground),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FoodImageFallback extends StatelessWidget {
  const _FoodImageFallback({this.width, required this.height});

  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: AppColors.primaryContainer,
      child: const Icon(Icons.restaurant, color: AppColors.primaryDark),
    );
  }
}
