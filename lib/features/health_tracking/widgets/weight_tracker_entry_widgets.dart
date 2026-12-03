part of '../screens/screen_17_weight_tracker.dart';

class _WeightEntryCard extends StatelessWidget {
  const _WeightEntryCard({
    required this.currentWeight,
    required this.difference,
    required this.dateLabel,
    required this.availableContexts,
    required this.selectedContexts,
    required this.noteController,
    required this.canDecrease,
    required this.canIncrease,
    required this.onWeightChange,
    required this.onContextToggle,
    required this.onPickDate,
    required this.onSave,
  });

  final double currentWeight;
  final double difference;
  final String dateLabel;
  final List<String> availableContexts;
  final Set<String> selectedContexts;
  final TextEditingController noteController;
  final bool canDecrease;
  final bool canIncrease;
  final ValueChanged<double> onWeightChange;
  final ValueChanged<String> onContextToggle;
  final VoidCallback onPickDate;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final String differenceLabel =
        '${difference > 0 ? '+' : ''}${difference.toStringAsFixed(1)} kg vs previous';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.space16),
      decoration: _weightCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
                child: const Icon(
                  Icons.scale,
                  size: 20,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              const Expanded(
                child: Text(
                  'Log New Weigh-In',
                  style: AppTextStyles.titleLarge,
                ),
              ),
              TextButton.icon(
                onPressed: onPickDate,
                icon: const Icon(Icons.event, size: 17),
                label: Text(dateLabel),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space8,
                  ),
                  textStyle: AppTextStyles.labelSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space12),
          Container(
            padding: const EdgeInsets.all(AppSpacing.space8),
            decoration: BoxDecoration(
              color: AppColors.accentAIContainer,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                IconButton.filledTonal(
                  tooltip: 'Decrease weight by 0.1 kg',
                  onPressed: canDecrease ? () => onWeightChange(-0.1) : null,
                  icon: const Icon(Icons.remove),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.textPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    children: <Widget>[
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: <Widget>[
                            Text(
                              currentWeight.toStringAsFixed(1),
                              style: AppTextStyles.metricDisplay,
                            ),
                            const SizedBox(width: AppSpacing.space4),
                            Text('kg', style: AppTextStyles.titleMedium),
                          ],
                        ),
                      ),
                      Text(
                        differenceLabel,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: difference <= 0
                              ? AppColors.primaryDark
                              : AppColors.warning,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Increase weight by 0.1 kg',
                  onPressed: canIncrease ? () => onWeightChange(0.1) : null,
                  icon: const Icon(Icons.add),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.textPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.space12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                for (final String label in availableContexts) ...<Widget>[
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.space8),
                    child: FilterChip(
                      label: Text(label),
                      selected: selectedContexts.contains(label),
                      showCheckmark: false,
                      labelStyle: AppTextStyles.labelSmall.copyWith(
                        color: selectedContexts.contains(label)
                            ? AppColors.primaryDark
                            : AppColors.textSecondary,
                      ),
                      backgroundColor: AppColors.surfaceVariant,
                      selectedColor: AppColors.primaryContainer,
                      onSelected: (bool selected) => onContextToggle(label),
                    ),
                  ),
                ],
              ],
            ),
          ),
          TextField(
            controller: noteController,
            decoration: const InputDecoration(
              hintText: 'Add context note (e.g. hydration, workout)...',
              prefixIcon: Icon(Icons.edit_note),
              isDense: true,
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.all(Radius.circular(AppRadius.sm)),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.space12),
          SizedBox(
            height: AppConstants.primaryButtonHeight,
            child: ElevatedButton.icon(
              onPressed: onSave,
              icon: const Icon(Icons.check),
              label: const Text('Save Weight Entry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryDark,
                foregroundColor: AppColors.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                elevation: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeightHistoryHeading extends StatelessWidget {
  const _WeightHistoryHeading({
    required this.entryCount,
    required this.onExport,
  });

  final int entryCount;
  final VoidCallback onExport;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const Expanded(
          child: Text('Log History', style: AppTextStyles.titleLarge),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space8,
            vertical: AppSpacing.space4,
          ),
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: AppRadius.pillBorderRadius,
          ),
          child: Text(
            '$entryCount entries',
            style: AppTextStyles.labelSmall,
          ),
        ),
        const SizedBox(width: AppSpacing.space8),
        TextButton(
          onPressed: onExport,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size(48, 40),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text('Export CSV'),
        ),
      ],
    );
  }
}
