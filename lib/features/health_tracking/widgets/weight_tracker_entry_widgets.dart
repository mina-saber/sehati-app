part of '../screens/screen_17_weight_tracker.dart';

class _WeightEntryCard extends StatelessWidget {
  const _WeightEntryCard({
    required this.formKey,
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

  final GlobalKey<FormState> formKey;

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
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String differenceLabel = context.tr(
      '${difference > 0 ? '+' : ''}${difference.toStringAsFixed(1)} kg vs previous',
      '${difference > 0 ? '+' : ''}${difference.toStringAsFixed(1)} كجم مقارنة بالسابق',
    );

    return Container(
      padding: const EdgeInsets.all(AppSpacing.space16),
      decoration: _weightCardDecoration(context),
      child: Form(
        key: formKey,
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
              Expanded(
                child: Text(
                  context.tr('Log New Weigh-In', 'تسجيل قياس وزن جديد'),
                  style: AppTextStyles.titleLarge.copyWith(
                    color: colors.onSurface,
                  ),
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
              color: colors.tertiaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                IconButton.filledTonal(
                  tooltip: context.tr(
                    'Decrease weight by 0.1 kg',
                    'إنقاص الوزن بمقدار 0.1 كجم',
                  ),
                  onPressed: canDecrease ? () => onWeightChange(-0.1) : null,
                  icon: const Icon(Icons.remove),
                  style: IconButton.styleFrom(
                    backgroundColor: colors.surface,
                    foregroundColor: colors.onSurface,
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
                              style: AppTextStyles.metricDisplay.copyWith(
                                color: colors.onSurface,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.space4),
                            Text(
                              context.tr('kg', 'كجم'),
                              style: AppTextStyles.titleMedium.copyWith(
                                color: colors.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        differenceLabel,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: difference <= 0
                              ? AppColors.primary
                              : AppColors.warning,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: context.tr(
                    'Increase weight by 0.1 kg',
                    'زيادة الوزن بمقدار 0.1 كجم',
                  ),
                  onPressed: canIncrease ? () => onWeightChange(0.1) : null,
                  icon: const Icon(Icons.add),
                  style: IconButton.styleFrom(
                    backgroundColor: colors.surface,
                    foregroundColor: colors.onSurface,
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
                    padding: const EdgeInsetsDirectional.only(end: AppSpacing.space8),
                    child: FilterChip(
                      label: Text(
                        context.tr(
                          label,
                          switch (label) {
                            'Fasted' => 'على معدة فارغة',
                            'Morning' => 'صباحاً',
                            'Post Workout' => 'بعد التمرين',
                            'Evening' => 'مساءً',
                            _ => label,
                          },
                        ),
                      ),
                      selected: selectedContexts.contains(label),
                      showCheckmark: false,
                      labelStyle: AppTextStyles.labelSmall.copyWith(
                        color: selectedContexts.contains(label)
                            ? AppColors.primaryDark
                            : colors.onSurfaceVariant,
                      ),
                      backgroundColor: colors.surfaceContainerHighest,
                      selectedColor: AppColors.primaryContainer,
                      onSelected: (bool selected) => onContextToggle(label),
                    ),
                  ),
                ],
              ],
            ),
          ),
          CustomTextField(
            controller: noteController,
            hintText: context.tr(
              'Add context note (e.g. hydration, workout)...',
              'أضف ملاحظة (مثلاً: بعد التمرين، شرب الماء)...',
            ),
            prefixIcon: const Icon(Icons.edit_note),
            fillColor: Theme.of(context).scaffoldBackgroundColor,
            maxLength: 120,
            validator: (String? value) {
              final String trimmed = value?.trim() ?? '';
              if (trimmed.isEmpty && selectedContexts.isEmpty) {
                return context.tr(
                  'Select a context tag or enter a short note.',
                  'اختر حالة أو أضف ملاحظة قصيرة.',
                );
              }
              if (trimmed.length > 120) {
                return context.tr(
                  'Note must be 120 characters or fewer.',
                  'يجب ألا تتجاوز الملاحظة ١٢٠ حرفاً.',
                );
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.space12),
          CustomButton(
            text: context.tr('Save Weight Entry', 'حفظ قياس الوزن'),
            leadingIcon: const Icon(Icons.check),
            onPressed: onSave,
          ),
        ],
      ),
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
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            context.tr('Log History', 'سجل القياسات'),
            style: AppTextStyles.titleLarge.copyWith(color: colors.onSurface),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space8,
            vertical: AppSpacing.space4,
          ),
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: AppRadius.pillBorderRadius,
          ),
          child: Text(
            context.tr('$entryCount entries', '$entryCount قياس'),
            style: AppTextStyles.labelSmall.copyWith(
              color: colors.onSurfaceVariant,
            ),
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
          child: Text(context.tr('Export CSV', 'تصدير CSV')),
        ),
      ],
    );
  }
}
