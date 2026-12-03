import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';

/// Top navigation and progress header shared across `user_setup` steps.
class SetupStepHeader extends StatelessWidget {
  const SetupStepHeader({
    required this.stepNumber,
    required this.totalSteps,
    required this.progress,
    required this.percentLabel,
    required this.onBackPressed,
    super.key,
    this.compactCenteredBar = false,
  });

  final int stepNumber;
  final int totalSteps;
  final double progress;
  final String percentLabel;
  final VoidCallback onBackPressed;

  /// When true, renders the compact centered progress style (Screen 07).
  /// When false, renders the full-width bar below the pill header (Screen 06).
  final bool compactCenteredBar;

  @override
  Widget build(BuildContext context) {
    if (compactCenteredBar) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.space8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            _CircularBackButton(onPressed: onBackPressed),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  'STEP $stepNumber OF $totalSteps',
                  style: AppTextStyles.labelChip.copyWith(
                    color: AppColors.textSecondary,
                    letterSpacing: 0.7,
                  ),
                ),
                const SizedBox(height: 6),
                _ProgressTrack(width: 112, progress: progress),
              ],
            ),
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.surfaceVariant,
                shape: BoxShape.circle,
              ),
              child: Text(
                percentLabel,
                style: AppTextStyles.labelChip.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            _CircularBackButton(onPressed: onBackPressed),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: AppRadius.pillBorderRadius,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.monitor_heart_rounded,
                    size: 15,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpacing.space4),
                  Text(
                    'Step $stepNumber of $totalSteps',
                    style: AppTextStyles.labelChip.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              percentLabel,
              style: AppTextStyles.labelChip.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space12),
        _ProgressTrack(progress: progress),
      ],
    );
  }
}

class _CircularBackButton extends StatelessWidget {
  const _CircularBackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceVariant,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: const SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            Icons.arrow_back_rounded,
            size: 20,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _ProgressTrack extends StatelessWidget {
  const _ProgressTrack({required this.progress, this.width});

  final double progress;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 6,
      child: ClipRRect(
        borderRadius: AppRadius.pillBorderRadius,
        child: LinearProgressIndicator(
          value: progress.clamp(0.0, 1.0),
          backgroundColor: AppColors.surfaceVariant,
          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
        ),
      ),
    );
  }
}

/// Small rounded context pill placed above screen headers.
class SetupContextBadge extends StatelessWidget {
  const SetupContextBadge({
    required this.icon,
    required this.label,
    super.key,
    this.backgroundColor = AppColors.primaryContainer,
    this.foregroundColor = AppColors.primaryDark,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 5,
        ),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: AppRadius.pillBorderRadius,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 14, color: foregroundColor),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTextStyles.labelChip.copyWith(color: foregroundColor),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom Back + Primary/AI CTA action bar shared across `user_setup` steps.
class SetupBottomActionBar extends StatelessWidget {
  const SetupBottomActionBar({
    required this.onBackPressed,
    required this.primaryLabel,
    required this.onPrimaryPressed,
    super.key,
    this.useAiAccent = false,
    this.showSparkle = false,
  });

  final VoidCallback onBackPressed;
  final String primaryLabel;
  final VoidCallback onPrimaryPressed;
  final bool useAiAccent;
  final bool showSparkle;

  @override
  Widget build(BuildContext context) {
    final Color primaryBg =
        useAiAccent ? AppColors.accentAI : AppColors.primary;
    final List<BoxShadow> primaryShadow =
        useAiAccent ? AppShadows.level3AI : AppShadows.level1;

    return Row(
      children: <Widget>[
        SizedBox(
          height: AppConstants.primaryButtonHeight,
          child: Material(
            color: AppColors.surfaceVariant,
            borderRadius: AppRadius.buttonBorderRadius,
            child: InkWell(
              onTap: onBackPressed,
              borderRadius: AppRadius.buttonBorderRadius,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space24,
                ),
                child: Center(
                  child: Text(
                    'Back',
                    style: AppTextStyles.labelButton.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.space12),
        Expanded(
          child: Container(
            height: AppConstants.primaryButtonHeight,
            decoration: BoxDecoration(
              color: primaryBg,
              borderRadius: AppRadius.buttonBorderRadius,
              boxShadow: primaryShadow,
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: AppRadius.buttonBorderRadius,
              child: InkWell(
                onTap: onPrimaryPressed,
                borderRadius: AppRadius.buttonBorderRadius,
                splashColor: AppColors.onPrimary.withValues(alpha: 0.14),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          primaryLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelButton.copyWith(
                            color: AppColors.onPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (showSparkle) ...<Widget>[
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.auto_awesome_rounded,
                          size: 18,
                          color: Color(0xFFFDE047),
                        ),
                      ],
                      const SizedBox(width: AppSpacing.space8),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 20,
                        color: AppColors.onPrimary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
