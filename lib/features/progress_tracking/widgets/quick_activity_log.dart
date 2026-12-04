import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/progress_mock_data.dart';

/// Section header + horizontally scrolling preset chips.
class QuickActivityLog extends StatelessWidget {
  const QuickActivityLog({super.key, required this.onPresetTap});

  final ValueChanged<ActivityPreset> onPresetTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            const Text('Quick Activity Log', style: AppTextStyles.titleMedium),
            Text(
              'Instant Preset',
              style: AppTextStyles.labelChip.copyWith(color: AppColors.primary),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space12),
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(bottom: AppSpacing.space8),
            itemCount: mockActivityPresets.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.space8),
            itemBuilder: (BuildContext context, int i) {
              final ActivityPreset preset = mockActivityPresets[i];
              return SizedBox(
                width: 74,
                child: SehatiCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space8,
                    vertical: AppSpacing.space8,
                  ),
                  borderRadius: AppRadius.sm,
                  onTap: () => onPresetTap(preset),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Container(
                        width: 38,
                        height: 38,
                        decoration: const BoxDecoration(
                          color: AppColors.accentAIContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          preset.icon,
                          size: 20,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space4),
                      Text(
                        preset.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelMedium.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
