import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/health_tracking_mock_data.dart';

class Screen16HealthyAlternatives extends StatefulWidget {
  const Screen16HealthyAlternatives({
    super.key,
    this.onBack,
    this.onProfileTap,
    this.onLogDiary,
  });

  final VoidCallback? onBack;
  final VoidCallback? onProfileTap;
  final ValueChanged<FoodAlternative>? onLogDiary;

  @override
  State<Screen16HealthyAlternatives> createState() =>
      _Screen16HealthyAlternativesState();
}

class _Screen16HealthyAlternativesState
    extends State<Screen16HealthyAlternatives> {
  int? _selectedAlternative;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _selectAlternative(int index) {
    setState(() => _selectedAlternative = index);
    _showMessage(
      'Selected: ${HealthTrackingMockData.foodAlternatives[index].title}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<FoodAlternative> alternatives =
        HealthTrackingMockData.foodAlternatives;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            _HealthyAlternativesHeader(
              onBack: widget.onBack,
              onProfileTap: widget.onProfileTap,
              onMoreTap: () => showModalBottomSheet<void>(
                context: context,
                builder: (BuildContext context) => SafeArea(
                  child: ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: const Text('Nutrition values are sample data'),
                    onTap: () => Navigator.pop(context),
                  ),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenMargin,
                  AppSpacing.space16,
                  AppSpacing.screenMargin,
                  AppSpacing.space32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const _GoalBanner(),
                    const SizedBox(height: AppSpacing.space16),
                    const _CurrentMealCard(),
                    const SizedBox(height: AppSpacing.space24),
                    const _AlternativesHeading(),
                    const SizedBox(height: AppSpacing.space12),
                    _FeaturedAlternativeCard(
                      alternative: alternatives[0],
                      isSelected: _selectedAlternative == 0,
                      onSelect: () => _selectAlternative(0),
                      onLogDiary: () {
                        widget.onLogDiary?.call(alternatives[0]);
                        _showMessage(
                          'Logged Garlic Herb Salmon to today’s diary (+42g protein).',
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.space16),
                    _CompactAlternativeCard(
                      alternative: alternatives[1],
                      isSelected: _selectedAlternative == 1,
                      onSelect: () => _selectAlternative(1),
                    ),
                    const SizedBox(height: AppSpacing.space24),
                    const _SimulationDisclaimer(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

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
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space8),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: <Widget>[
          IconButton(
            tooltip: 'Go back',
            onPressed: onBack ?? () => Navigator.maybePop(context),
            icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          ),
          const Expanded(
            child: Text(
              'Healthy Alternatives',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.titleLarge,
            ),
          ),
          IconButton(
            tooltip: 'More options',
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
    return Container(
      padding: const EdgeInsets.all(AppSpacing.space16),
      decoration: BoxDecoration(
        color: AppColors.accentAIContainer,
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
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Smart Food Swaps', style: AppTextStyles.titleMedium),
                SizedBox(height: AppSpacing.space4),
                Text.rich(
                  TextSpan(
                    text: 'Tailored to your ',
                    children: <InlineSpan>[
                      TextSpan(
                        text: 'Weight Loss',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(text: ' goal & '),
                      TextSpan(
                        text: 'High Protein target',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(text: '.'),
                    ],
                  ),
                  style: AppTextStyles.bodySmall,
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
              Image.asset(
                alternative.imagePath,
                height: 184,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (
                  BuildContext context,
                  Object error,
                  StackTrace? stackTrace,
                ) => const _FoodImageFallback(height: 184),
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
  });

  final FoodAlternative alternative;
  final bool isSelected;
  final VoidCallback onSelect;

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
          _ActionButton(
            label: isSelected ? 'Selected' : 'Consider This Swap',
            icon: isSelected ? Icons.check_circle : Icons.swap_horiz,
            primary: false,
            onPressed: onSelect,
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
