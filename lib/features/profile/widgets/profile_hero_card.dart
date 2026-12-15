import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_avatar_image.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/profile_mock_data.dart';

/// Top hero identity card for Screen 22 (Profile).
class ProfileHeroCard extends StatelessWidget {
  const ProfileHeroCard({
    required this.profile,
    required this.onAvatarEditTap,
    super.key,
  });

  final ProfileOverviewData profile;
  final VoidCallback onAvatarEditTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return SehatiCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: AppRadius.cardBorderRadius,
        child: Stack(
          children: <Widget>[
            Positioned(
              top: -40,
              right: -40,
              child: Container(
                width: 132,
                height: 132,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.primaryContainer.withValues(alpha: 0.45),
                ),
              ),
            ),
            Positioned(
              bottom: -36,
              left: -36,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.tertiaryContainer.withValues(alpha: 0.65),
                ),
              ),
            ),
            Padding(
              padding: AppSpacing.heroCardPadding,
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  children: <Widget>[
                    Stack(
                      clipBehavior: Clip.none,
                      children: <Widget>[
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colors.surfaceContainerHighest,
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: AppColors.textPrimary.withValues(
                                  alpha: 0.12,
                                ),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: SehatiAvatarImage(
                              avatarUrl: profile.avatarUrl,
                              assetPath: profile.avatarAssetPath,
                              fallbackIconSize: 48,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Material(
                            color: AppColors.primary,
                            shape: const CircleBorder(),
                            elevation: 3,
                            child: InkWell(
                              onTap: onAvatarEditTap,
                              customBorder: const CircleBorder(),
                              child: const SizedBox(
                                width: 32,
                                height: 32,
                                child: Icon(
                                  Icons.photo_camera_rounded,
                                  size: 16,
                                  color: AppColors.onPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space12),
                    Text(
                      profile.fullName,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.headlineMedium.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      profile.email,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space16),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: AppSpacing.space8,
                      runSpacing: AppSpacing.space8,
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.space12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius: AppRadius.pillBorderRadius,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const Icon(
                                Icons.verified_rounded,
                                size: 16,
                                color: AppColors.primaryDark,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                profile.membershipBadge,
                                style: AppTextStyles.labelChip.copyWith(
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.space12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerHighest,
                            borderRadius: AppRadius.pillBorderRadius,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const Text('🔥', style: TextStyle(fontSize: 13)),
                              const SizedBox(width: 6),
                              Text(
                                context.tr(
                                  '${profile.streakDays}-Day Streak',
                                  'سلسلة ${profile.streakDays} يوم',
                                ),
                                style: AppTextStyles.labelChip.copyWith(
                                  color: colors.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
