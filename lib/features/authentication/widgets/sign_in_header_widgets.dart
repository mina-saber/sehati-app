import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/auth_mock_data.dart';

/// Brand header spot with SEHATI emblem, sparkle badge, and welcome copy.
class SignInBrandHeader extends StatelessWidget {
  const SignInBrandHeader({
    super.key,
    this.title = 'Welcome Back',
    this.subtitle = 'Sign in to continue your healthy journey',
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        SizedBox(
          width: 62.0,
          height: 62.0,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: <Widget>[
              Container(
                width: 60.0,
                height: 60.0,
                decoration: BoxDecoration(
                  borderRadius: AppRadius.cardBorderRadius,
                  boxShadow: AppShadows.level1,
                ),
                child: ClipRRect(
                  borderRadius: AppRadius.cardBorderRadius,
                  child: Image.asset(
                    AppConstants.sehatiLogoPath,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                right: 0.0,
                bottom: 0.0,
                child: Container(
                  width: 22.0,
                  height: 22.0,
                  decoration: const BoxDecoration(
                    color: AppColors.secondaryContainer,
                    shape: BoxShape.circle,
                    boxShadow: AppShadows.level1,
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    size: 12.0,
                    color: AppColors.secondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space12),
        Text(
          AuthMockData.brandTitle,
          style: AppTextStyles.headlineLarge.copyWith(
            color: AppColors.primary,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 2.0),
        Text(
          AuthMockData.brandSubtitle,
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.secondary,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.9,
          ),
        ),
        const SizedBox(height: AppSpacing.space8),
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTextStyles.headlineLarge,
        ),
        const SizedBox(height: 4.0),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280.0),
          child: Text(
            subtitle,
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

/// Quick Demo Profile banner with one-tap Autofill trigger.
class QuickDemoProfileBanner extends StatelessWidget {
  const QuickDemoProfileBanner({
    required this.user,
    required this.onAutofillTap,
    super.key,
  });

  final AuthDemoUser user;
  final VoidCallback onAutofillTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space12,
        vertical: AppSpacing.space8,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant.withValues(alpha: 0.75),
        borderRadius: AppRadius.thumbnailBorderRadius,
        border: Border.all(color: AppColors.border, width: 1.0),
        boxShadow: AppShadows.level1,
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 34.0,
            height: 34.0,
            decoration: const BoxDecoration(
              color: AppColors.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              size: 18.0,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(width: AppSpacing.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  'Quick Demo Profile',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelChip.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  '${user.firstName} (Goal: ${user.goalLabel})',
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
          Material(
            color: AppColors.surface,
            borderRadius: AppRadius.pillBorderRadius,
            child: InkWell(
              onTap: onAutofillTap,
              borderRadius: AppRadius.pillBorderRadius,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space12,
                  vertical: 6.0,
                ),
                decoration: BoxDecoration(
                  borderRadius: AppRadius.pillBorderRadius,
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      'Autofill',
                      style: AppTextStyles.labelChip.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 4.0),
                    const Icon(
                      Icons.auto_fix_high_rounded,
                      size: 14.0,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
