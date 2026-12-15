import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Shared top app bar for Profile & Settings screens featuring the SEHATI logo,
/// brand title/subtitle, notification trigger, and quick profile pill.
class ProfileTopBar extends StatelessWidget implements PreferredSizeWidget {
  const ProfileTopBar({
    super.key,
    this.subtitle,
    this.uppercaseBrand = false,
    this.onNotificationsTap,
    this.onAvatarTap,
    this.showBackButton = false,
    this.onBackPressed,
  });

  final String? subtitle;
  final bool uppercaseBrand;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onAvatarTap;
  final bool showBackButton;
  final VoidCallback? onBackPressed;

  @override
  Size get preferredSize => const Size.fromHeight(64.0);

  @override
  Widget build(BuildContext context) {
    final bool canPop = Navigator.of(context).canPop();
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.94),
        border: Border(
          bottom: BorderSide(color: colors.outline, width: 0.6),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 64,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenMargin,
            ),
            child: Row(
              children: <Widget>[
                if (showBackButton && canPop) ...<Widget>[
                  IconButton(
                    onPressed:
                        onBackPressed ?? () => Navigator.of(context).maybePop(),
                    icon: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 18,
                      color: colors.onSurface,
                    ),
                    tooltip: 'Back',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space4),
                ],
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                  child: Image.asset(
                    AppConstants.sehatiLogoPath,
                    width: 32,
                    height: 32,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                      ),
                      child: const Icon(
                        Icons.eco_rounded,
                        color: AppColors.onPrimary,
                        size: 18,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.space8),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        AppConstants.appName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: uppercaseBrand
                            ? AppTextStyles.labelChip.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                              )
                            : AppTextStyles.titleLarge.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                                height: 1.15,
                              ),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty)
                        Text(
                          subtitle == 'Profile'
                              ? context.tr('Profile', 'الملف الشخصي')
                              : subtitle == 'Smart Nutrition & AI'
                                  ? context.tr('Smart Nutrition & AI', 'التغذية الذكية والذكاء الاصطناعي')
                                  : subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.textMuted,
                            letterSpacing: 0.1,
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onNotificationsTap,
                  tooltip: 'Notifications',
                  icon: const Icon(
                    Icons.notifications_none_rounded,
                    size: 22,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: AppSpacing.space4),
                Material(
                  color: AppColors.primary,
                  shape: const CircleBorder(),
                  elevation: 2,
                  shadowColor: AppColors.primary.withValues(alpha: 0.28),
                  child: InkWell(
                    onTap: onAvatarTap,
                    customBorder: const CircleBorder(),
                    child: const SizedBox(
                      width: 34,
                      height: 34,
                      child: Icon(
                        Icons.person_rounded,
                        size: 18,
                        color: AppColors.onPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
