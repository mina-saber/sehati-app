import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/auth_mock_data.dart';

/// 4-segment visual password strength meter matching Screen 04.
class PasswordStrengthMeter extends StatelessWidget {
  const PasswordStrengthMeter({
    required this.strength,
    super.key,
  });

  final PasswordStrengthResult strength;

  Color _activeColor() {
    return switch (strength.level) {
      PasswordStrengthLevel.empty => AppColors.surfaceVariant,
      PasswordStrengthLevel.weak => AppColors.error,
      PasswordStrengthLevel.fair => AppColors.warning,
      PasswordStrengthLevel.good => AppColors.secondary,
      PasswordStrengthLevel.strong => AppColors.primary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final Color barColor = _activeColor();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              'Password Strength',
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: AppSpacing.space8),
            Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (strength.level != PasswordStrengthLevel.empty) ...<Widget>[
                    Icon(
                      Icons.verified_user_rounded,
                      size: 12.0,
                      color: barColor,
                    ),
                    const SizedBox(width: 4.0),
                  ],
                  Flexible(
                    child: Text(
                      strength.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: strength.level == PasswordStrengthLevel.empty
                            ? AppColors.textMuted
                            : barColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6.0),
        Row(
          children: <Widget>[
            for (int index = 0; index < 4; index++) ...<Widget>[
              Expanded(
                child: AnimatedContainer(
                  duration: AppConstants.shortAnimation,
                  height: 6.0,
                  decoration: BoxDecoration(
                    color: index < strength.filledBars
                        ? barColor
                        : AppColors.surfaceVariant,
                    borderRadius: AppRadius.pillBorderRadius,
                  ),
                ),
              ),
              if (index < 3) const SizedBox(width: 6.0),
            ],
          ],
        ),
      ],
    );
  }
}

/// Celebration modal shown briefly after account creation on Screen 04.
class SignUpSuccessDialog extends StatelessWidget {
  const SignUpSuccessDialog({
    required this.firstName,
    super.key,
  });

  final String firstName;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenMargin,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 56.0,
              height: 56.0,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.celebration_rounded,
                size: 28.0,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.space12),
            const Text(
              'Account Initialized!',
              textAlign: TextAlign.center,
              style: AppTextStyles.headlineMedium,
            ),
            const SizedBox(height: 6.0),
            Text(
              'Welcome to SEHATI, $firstName. Preparing your personalized nutrition & metabolic profile setup...',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
                height: 1.45,
              ),
            ),
            const SizedBox(height: AppSpacing.space16),
            ClipRRect(
              borderRadius: AppRadius.pillBorderRadius,
              child: const LinearProgressIndicator(minHeight: 6.0),
            ),
            const SizedBox(height: AppSpacing.space16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const SizedBox(
                  width: 14.0,
                  height: 14.0,
                  child: CircularProgressIndicator(strokeWidth: 2.0),
                ),
                const SizedBox(width: AppSpacing.space8),
                Flexible(
                  child: Text(
                    'Transitioning to Profile Setup (Screen 06)...',
                    style: AppTextStyles.labelChip.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
