import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/progress_mock_data.dart';

/// One row of "Today's Completed Workouts".
class WorkoutTile extends StatelessWidget {
  const WorkoutTile({super.key, required this.entry});

  final WorkoutEntry entry;

  @override
  Widget build(BuildContext context) {
    return SehatiCard(
      padding: AppSpacing.cardPadding,
      child: Row(
        children: <Widget>[
          ClipRRect(
            borderRadius: AppRadius.thumbnailBorderRadius,
            child: SizedBox(width: 56, height: 56, child: _thumb()),
          ),
          const SizedBox(width: AppSpacing.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  entry.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium,
                ),
                const SizedBox(height: AppSpacing.space4),
                Text(
                  entry.detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.space8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                '${entry.kcal}',
                style: AppTextStyles.tabular(
                  AppTextStyles.titleLarge.copyWith(color: AppColors.primary),
                ),
              ),
              const Text('kcal', style: AppTextStyles.bodySmall),
            ],
          ),
        ],
      ),
    );
  }

  Widget _thumb() {
    Widget fallback() => Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.primaryContainer, AppColors.secondaryContainer],
        ),
      ),
      child: Icon(entry.icon, color: AppColors.primary, size: 26),
    );
    final String? asset = entry.thumbAsset;
    if (asset == null) return fallback();
    return Image.asset(
      asset,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => fallback(),
    );
  }
}
