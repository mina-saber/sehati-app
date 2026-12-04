import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Shared top navigation bar for Nutrition Planner screens.
///
/// Matches the clean clinical header in the design references with a back button,
/// SEHATI brand mark, screen title/optional subtitle, and trailing actions.
class NutritionPlannerHeader extends StatelessWidget {
  const NutritionPlannerHeader({
    required this.title,
    super.key,
    this.subtitle,
    this.showBrandLabel = false,
    this.onBack,
    this.onSubtitleTap,
    this.actions = const <Widget>[],
  });

  final String title;
  final String? subtitle;
  final bool showBrandLabel;
  final VoidCallback? onBack;
  final VoidCallback? onSubtitleTap;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.94),
        border: const Border(
          bottom: BorderSide(color: AppColors.border, width: 0.5),
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space8,
        vertical: AppSpacing.space8,
      ),
      child: Row(
        children: <Widget>[
          IconButton(
            onPressed: onBack ?? () => Navigator.of(context).maybePop(),
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 20,
              color: AppColors.textPrimary,
            ),
            tooltip: 'Back',
          ),
          _SehatiMiniBrandMark(showBrandLabel: showBrandLabel),
          const SizedBox(width: AppSpacing.space8),
          Expanded(
            child: GestureDetector(
              onTap: onSubtitleTap,
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (actions.isNotEmpty)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: actions,
            ),
        ],
      ),
    );
  }
}

class _SehatiMiniBrandMark extends StatelessWidget {
  const _SehatiMiniBrandMark({required this.showBrandLabel});

  final bool showBrandLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(AppRadius.xs),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x14059669),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.asset(
            AppConstants.sehatiLogoPath,
            fit: BoxFit.cover,
            errorBuilder: (
              BuildContext context,
              Object error,
              StackTrace? stackTrace,
            ) =>
                const Icon(
              Icons.eco_rounded,
              color: AppColors.onPrimary,
              size: 18,
            ),
          ),
        ),
        if (showBrandLabel) ...<Widget>[
          const SizedBox(width: 6),
          Text(
            AppConstants.appName,
            style: AppTextStyles.labelChip.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ],
    );
  }
}
