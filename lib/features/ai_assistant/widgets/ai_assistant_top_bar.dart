import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Top brand bar for the AI Nutrition Assistant screen.
class AiAssistantTopBar extends StatelessWidget {
  const AiAssistantTopBar({
    super.key,
    this.unreadNotificationCount = 2,
    this.onNotificationsTap,
    this.onProfileTap,
  });

  final int unreadNotificationCount;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onProfileTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenMargin,
        vertical: AppSpacing.space12,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          bottom: BorderSide(color: colors.outline, width: 0.6),
        ),
      ),
      child: Row(
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.xs),
            child: Image.asset(
              AppConstants.sehatiLogoPath,
              width: 32,
              height: 32,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: AppSpacing.space8),
          Text(
            AppConstants.appName,
            style: AppTextStyles.titleMedium.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
          const Spacer(),
          Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              IconButton(
                onPressed: onNotificationsTap,
                icon: Icon(
                  Icons.notifications_none_rounded,
                  color: colors.onSurfaceVariant,
                  size: 23,
                ),
                tooltip: context.tr('Notifications', 'الإشعارات'),
                visualDensity: VisualDensity.compact,
              ),
              if (unreadNotificationCount > 0)
                Positioned(
                  right: 9,
                  top: 8,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.surface, width: 1.2),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: AppSpacing.space4),
          InkWell(
            onTap: onProfileTap,
            borderRadius: AppRadius.pillBorderRadius,
            child: Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_outline_rounded,
                color: AppColors.onPrimary,
                size: 19,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
