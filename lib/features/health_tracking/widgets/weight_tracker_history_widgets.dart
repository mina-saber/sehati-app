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
    return SafeArea(
      top: false,
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.96),
          border: const Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: <Widget>[
            _NavigationItem(
              label: 'Home',
              icon: Icons.home_outlined,
              onTap: () => onSelected('home'),
            ),
            _NavigationItem(
              label: 'Diary',
              icon: Icons.menu_book_outlined,
              onTap: () => onSelected('diary'),
            ),
            _ScanNavigationItem(onTap: () => onSelected('scan-ai')),
            _NavigationItem(
              label: 'Goals',
              icon: Icons.insights,
              selected: true,
              onTap: () => onSelected('goals'),
            ),
            _NavigationItem(
              label: 'Profile',
              icon: Icons.account_circle_outlined,
              onTap: () => onSelected('profile'),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.label,
    required this.icon,
    required this.onTap,
    this.selected = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final Color color = selected
        ? AppColors.primaryDark
        : AppColors.textSecondary;
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        width: 58,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 2),
            Text(label, style: AppTextStyles.labelSmall.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}

class _ScanNavigationItem extends StatelessWidget {
  const _ScanNavigationItem({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        width: 58,
        height: 64,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Positioned(
              top: -8,
              left: 6,
              child: Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                  color: AppColors.accentAI,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.camera_alt_outlined,
                  color: AppColors.onPrimary,
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Text(
                'Scan AI',
                textAlign: TextAlign.center,
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.accentAI,
                ),
              ),
            ),
          ],
        ),
      ),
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
