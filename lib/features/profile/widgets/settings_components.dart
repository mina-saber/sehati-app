import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/profile_mock_data.dart';

/// Section header with uppercase title and optional right-side status pill.
class SettingsSectionHeader extends StatelessWidget {
  const SettingsSectionHeader({
    required this.title,
    this.badgeText,
    this.badgeIcon,
    this.isBadgeHighlighted = false,
    super.key,
  });

  final String title;
  final String? badgeText;
  final IconData? badgeIcon;
  final bool isBadgeHighlighted;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final Color badgeBg = isBadgeHighlighted
        ? AppColors.primary.withValues(alpha: 0.14)
        : colors.surfaceContainerHighest;
    final Color badgeFg =
        isBadgeHighlighted ? AppColors.primary : colors.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.only(
        left: 4,
        right: 4,
        bottom: AppSpacing.space8,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            title.toUpperCase(),
            style: AppTextStyles.labelSmall.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.9,
            ),
          ),
          if (badgeText != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: AppRadius.pillBorderRadius,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (badgeIcon != null) ...<Widget>[
                    Icon(badgeIcon, size: 12, color: badgeFg),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    badgeText!,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: badgeFg,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Standard grouped settings row inside a [SehatiCard].
class SettingsActionTile extends StatelessWidget {
  const SettingsActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconBackground,
    this.iconColor,
    this.badgeText,
    this.badgeIcon,
    this.badgeBackground,
    this.badgeTextColor,
    this.trailingIcon = Icons.chevron_right_rounded,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? iconBackground;
  final Color? iconColor;
  final String? badgeText;
  final IconData? badgeIcon;
  final Color? badgeBackground;
  final Color? badgeTextColor;
  final IconData trailingIcon;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final Color effectiveIconBg = iconBackground ?? colors.surfaceContainerHighest;
    final Color effectiveIconColor = iconColor ?? colors.onSurface;
    final Color effectiveBadgeBg = badgeBackground ?? colors.surfaceContainerHighest;
    final Color effectiveBadgeText = badgeTextColor ?? colors.onSurface;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space16,
          vertical: 14,
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: effectiveIconBg,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(icon, size: 20, color: effectiveIconColor),
            ),
            const SizedBox(width: AppSpacing.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: AppTextStyles.labelButton.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (badgeText != null) ...<Widget>[
              const SizedBox(width: AppSpacing.space8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: effectiveBadgeBg,
                  borderRadius: AppRadius.pillBorderRadius,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (badgeIcon != null) ...<Widget>[
                      Icon(badgeIcon, size: 12, color: AppColors.primary),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      badgeText!,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: effectiveBadgeText,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(width: AppSpacing.space4),
            Icon(
              trailingIcon,
              size: 20,
              color: colors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

/// Interactive notification switch row used in Screen 23.
class SettingsSwitchTile extends StatelessWidget {
  const SettingsSwitchTile({
    required this.item,
    required this.onChanged,
    super.key,
  });

  final NotificationToggleItem item;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!item.enabled),
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: item.iconBackground,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(item.icon, size: 19, color: item.iconColor),
            ),
            const SizedBox(width: AppSpacing.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    item.title,
                    style: AppTextStyles.labelButton,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.subtitle,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.space8),
            GestureDetector(
              onTap: () => onChanged(!item.enabled),
              child: AnimatedContainer(
                duration: AppConstants.shortAnimation,
                width: 48,
                height: 28,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: item.enabled ? AppColors.primary : AppColors.border,
                  borderRadius: AppRadius.pillBorderRadius,
                ),
                child: AnimatedAlign(
                  duration: AppConstants.shortAnimation,
                  alignment: item.enabled
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: item.enabled
                          ? AppColors.onPrimary
                          : AppColors.textMuted,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Danger Zone & Session Actions block at the bottom of Screen 23.
class SettingsDangerZoneSection extends StatelessWidget {
  const SettingsDangerZoneSection({
    required this.onSignOutTap,
    required this.onDeleteAccountTap,
    super.key,
  });

  final VoidCallback onSignOutTap;
  final VoidCallback onDeleteAccountTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Column(
      children: <Widget>[
        Material(
          color: colors.surfaceContainerHighest,
          borderRadius: AppRadius.cardBorderRadius,
          child: InkWell(
            onTap: onSignOutTap,
            borderRadius: AppRadius.cardBorderRadius,
            child: Container(
              width: double.infinity,
              height: AppConstants.primaryButtonHeight,
              decoration: BoxDecoration(
                borderRadius: AppRadius.cardBorderRadius,
                border: Border.all(color: colors.outline),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(
                    Icons.logout_rounded,
                    size: 20,
                    color: colors.onSurface,
                  ),
                  const SizedBox(width: AppSpacing.space8),
                  Text(
                    context.tr('Sign Out of SEHATI', 'تسجيل الخروج من SEHATI'),
                    style: AppTextStyles.labelChip.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space12),
        Container(
          width: double.infinity,
          padding: AppSpacing.cardPadding,
          decoration: BoxDecoration(
            color: AppColors.errorContainer.withValues(alpha: 0.45),
            borderRadius: AppRadius.cardBorderRadius,
          ),
          child: Column(
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: const Icon(
                      Icons.warning_amber_rounded,
                      size: 20,
                      color: AppColors.error,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          context.tr(
                            'Delete Account & Purge Data',
                            'حذف الحساب ومسح البيانات نهائياً',
                          ),
                          style: AppTextStyles.labelButton.copyWith(
                            color: AppColors.error,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          context.tr(
                            'Permanently erase meal logs, metabolic insights, '
                            'and personal profile. Cannot be undone.',
                            'مسح سجلات الوجبات والتقارير والملف الشخصي بشكل دائم. لا يمكن التراجع.',
                          ),
                          style: AppTextStyles.bodySmall.copyWith(
                            color: colors.onSurfaceVariant,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space12),
              Material(
                color: AppColors.error,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: InkWell(
                  onTap: onDeleteAccountTap,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: SizedBox(
                    width: double.infinity,
                    height: 42,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        const Icon(
                          Icons.delete_forever_rounded,
                          size: 17,
                          color: AppColors.onPrimary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          context.tr(
                            'Permanently Delete Account',
                            'حذف الحساب نهائياً',
                          ),
                          style: AppTextStyles.labelChip.copyWith(
                            color: AppColors.onPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Reusable modal bottom sheet wrapper matching Screen 23's sheet design.
class SettingsSheetContainer extends StatelessWidget {
  const SettingsSheetContainer({
    required this.title,
    required this.child,
    this.titleColor,
    this.leadingIcon,
    this.leadingBackground,
    this.leadingColor,
    this.subtitle,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Color? titleColor;
  final IconData? leadingIcon;
  final Color? leadingBackground;
  final Color? leadingColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    final ColorScheme colors = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.space20,
          AppSpacing.space12,
          AppSpacing.space20,
          AppSpacing.space20 + bottomInset,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Center(
                child: Container(
                  width: 48,
                  height: 5,
                  margin: const EdgeInsets.only(bottom: AppSpacing.space16),
                  decoration: BoxDecoration(
                    color: colors.outline,
                    borderRadius: AppRadius.pillBorderRadius,
                  ),
                ),
              ),
              Row(
                children: <Widget>[
                  if (leadingIcon != null) ...<Widget>[
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: leadingBackground ?? colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Icon(
                        leadingIcon,
                        size: 22,
                        color: leadingColor ?? colors.onSurface,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          style: AppTextStyles.headlineMedium.copyWith(
                            color: titleColor ?? colors.onSurface,
                          ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: IconButton.styleFrom(
                      backgroundColor: colors.surfaceContainerHighest,
                      fixedSize: const Size(32, 32),
                      padding: EdgeInsets.zero,
                    ),
                    icon: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space16),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
