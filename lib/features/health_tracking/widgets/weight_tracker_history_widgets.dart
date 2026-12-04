part of '../screens/screen_17_weight_tracker.dart';

class _WeightHistoryTile extends StatelessWidget {
  const _WeightHistoryTile({
    required this.entry,
    required this.dateLabel,
    required this.onDelete,
  });

  final WeightLogEntry entry;
  final String dateLabel;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final Color iconBackground = entry.isBaseline
        ? AppColors.secondaryContainer
        : AppColors.primaryContainer;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space12,
        vertical: AppSpacing.space12,
      ),
      decoration: _weightCardDecoration(),
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(
              entry.isBaseline ? Icons.flag_outlined : Icons.calendar_today,
              size: 20,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(width: AppSpacing.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.space8,
                  runSpacing: AppSpacing.space4,
                  children: <Widget>[
                    Text(
                      '${entry.weight.toStringAsFixed(1)} kg',
                      style: AppTextStyles.titleMedium,
                    ),
                    if (entry.changeLabel != null) ...<Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius: AppRadius.pillBorderRadius,
                        ),
                        child: Text(
                          entry.changeLabel!,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                    ] else if (entry.isBaseline) ...<Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: AppRadius.pillBorderRadius,
                        ),
                        child: const Text(
                          'Baseline',
                          style: AppTextStyles.labelSmall,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.space4),
                Text(
                  '$dateLabel • ${entry.context}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Entry options',
            onSelected: (String value) {
              if (value == 'delete') onDelete();
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'delete',
                enabled: !entry.isBaseline,
                child: const Text('Delete entry'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GoalsNavigationBar extends StatelessWidget {
  const _GoalsNavigationBar({required this.onSelected});

  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SehatiBottomNavBar(
      currentIndex: 3,
      onTabSelected: (int index) {
        switch (index) {
          case 0:
            onSelected('home');
          case 1:
            onSelected('diary');
          case 2:
            onSelected('scan-ai');
          case 3:
            onSelected('goals');
          case 4:
            onSelected('profile');
        }
      },
    );
  }
}

BoxDecoration _weightCardDecoration() {
  return BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(AppRadius.lg),
    border: Border.all(color: AppColors.border),
    boxShadow: <BoxShadow>[
      BoxShadow(
        color: AppColors.textPrimary.withValues(alpha: 0.035),
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
    ],
  );
}
