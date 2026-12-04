import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/auth_mock_data.dart';

/// Top bar for Screen 05 (`Forgot Password`) with back button and SEHATI ID pill.
class ForgotPasswordTopBar extends StatelessWidget {
  const ForgotPasswordTopBar({
    required this.onBackPressed,
    super.key,
  });

  final VoidCallback onBackPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.space8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Material(
            color: AppColors.surfaceVariant,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: onBackPressed,
              customBorder: const CircleBorder(),
              child: const SizedBox(
                width: 40.0,
                height: 40.0,
                child: Icon(
                  Icons.arrow_back_rounded,
                  size: 20.0,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space12,
              vertical: 6.0,
            ),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: AppRadius.pillBorderRadius,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(
                  Icons.security_rounded,
                  size: 14.0,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6.0),
                Text(
                  AuthMockData.sehatiIdBadge,
                  style: AppTextStyles.labelChip.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 40.0, height: 40.0),
        ],
      ),
    );
  }
}

/// Concentric security graphic and title block for Screen 05.
class ForgotPasswordHero extends StatelessWidget {
  const ForgotPasswordHero({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        SizedBox(
          width: 100.0,
          height: 100.0,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              Container(
                width: 96.0,
                height: 96.0,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant.withValues(alpha: 0.75),
                  shape: BoxShape.circle,
                  boxShadow: AppShadows.level1,
                ),
                child: Center(
                  child: Container(
                    width: 64.0,
                    height: 64.0,
                    decoration: const BoxDecoration(
                      color: AppColors.secondaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.lock_reset_rounded,
                      size: 32.0,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 0.0,
                bottom: 0.0,
                child: Container(
                  width: 32.0,
                  height: 32.0,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    boxShadow: AppShadows.level1,
                  ),
                  child: const Icon(
                    Icons.key_rounded,
                    size: 18.0,
                    color: AppColors.onPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space16),
        const Text(
          'Reset Password',
          textAlign: TextAlign.center,
          style: AppTextStyles.displayMedium,
        ),
        const SizedBox(height: AppSpacing.space4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300.0),
          child: Text(
            "Enter your registered email address and we'll send a secure password reset link to regain account access.",
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

/// Confirmation card shown after sending a password reset link.
class ResetLinkSentCard extends StatelessWidget {
  const ResetLinkSentCard({
    required this.secondsRemaining,
    required this.onResendTap,
    required this.onDismissTap,
    super.key,
  });

  final int secondsRemaining;
  final VoidCallback? onResendTap;
  final VoidCallback onDismissTap;

  String _formatCooldown(int seconds) {
    final String padded = seconds.toString().padLeft(2, '0');
    return '0:$padded';
  }

  @override
  Widget build(BuildContext context) {
    final bool canResend = secondsRemaining <= 0;

    return SehatiCard(
      padding: AppSpacing.cardPadding,
      borderRadius: AppRadius.card,
      elevation: SehatiElevationLevel.level2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 34.0,
                height: 34.0,
                decoration: const BoxDecoration(
                  color: AppColors.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.mark_email_read_rounded,
                  size: 18.0,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(width: AppSpacing.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Reset Link Sent!',
                      style: AppTextStyles.headlineMedium.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      'Dispatched just now',
                      style: AppTextStyles.labelChip.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space8),
          Text(
            'Check your inbox for instructions to reset your password within ${AuthMockData.resetLinkValidityMinutes} minutes.',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.space12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              TextButton.icon(
                onPressed: canResend ? onResendTap : null,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.refresh_rounded, size: 15.0),
                label: Text(
                  canResend
                      ? 'Resend Link'
                      : 'Resend Link (${_formatCooldown(secondsRemaining)})',
                  style: AppTextStyles.labelChip.copyWith(
                    color: canResend ? AppColors.primary : AppColors.textMuted,
                  ),
                ),
              ),
              TextButton(
                onPressed: onDismissTap,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Dismiss',
                  style: AppTextStyles.labelChip.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
