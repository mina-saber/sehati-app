import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/profile_mock_data.dart';

/// App Preferences card for Screen 22 (units switcher, connected ecosystem,
/// biometric privacy vault, and notification preferences router).
class ProfilePreferencesCard extends StatelessWidget {
  const ProfilePreferencesCard({
    required this.profile,
    required this.onUnitSystemChanged,
    required this.onEcosystemTap,
    required this.onPrivacyVaultTap,
    required this.onNotificationPreferencesTap,
    super.key,
  });

  final ProfileOverviewData profile;
  final ValueChanged<MeasurementUnitSystem> onUnitSystemChanged;
  final VoidCallback onEcosystemTap;
  final VoidCallback onPrivacyVaultTap;
  final VoidCallback onNotificationPreferencesTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool isMetric = profile.unitSystem == MeasurementUnitSystem.metric;

    return SehatiCard(
      padding: AppSpacing.heroCardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.tune_rounded,
                color: AppColors.primary,
                size: 22,
              ),
              const SizedBox(width: AppSpacing.space8),
              Text(
                context.tr('App Preferences', 'تفضيلات التطبيق'),
                style: AppTextStyles.titleLarge.copyWith(color: colors.onSurface),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space16),
          _PreferenceItemRow(
            icon: Icons.translate_rounded,
            title: context.tr('App Language', 'لغة التطبيق'),
            subtitle: context.isArabic ? 'العربية (RTL)' : 'English (US)',
            onTap: () => AppLocaleController.toggle(),
            trailing: const LanguageToggleChip(),
          ),
          const SizedBox(height: AppSpacing.space12),
          _PreferenceItemRow(
            icon: Icons.straighten_rounded,
            title: context.tr('Measurement Units', 'وحدات القياس'),
            subtitle: isMetric
                ? context.tr('Metric (kg, cm, ml)', 'متري (كجم، سم، مل)')
                : context.tr('Imperial (lbs, in, oz)', 'إمبراطوري (رطل، بوصة)'),
            trailing: _EmeraldSwitch(
              value: isMetric,
              onChanged: (bool next) => onUnitSystemChanged(
                next
                    ? MeasurementUnitSystem.metric
                    : MeasurementUnitSystem.imperial,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.space12),
          _PreferenceItemRow(
            icon: Icons.sync_rounded,
            title: context.tr('Connected Ecosystem', 'الأنظمة المرتبطة'),
            subtitle: profile.connectedEcosystem,
            onTap: onEcosystemTap,
            trailing: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer.withValues(alpha: 0.7),
                borderRadius: AppRadius.pillBorderRadius,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    profile.ecosystemSynced
                        ? context.tr('Synced', 'متزامن')
                        : context.tr('Paused', 'متوقف'),
                    style: AppTextStyles.labelChip.copyWith(
                      color: AppColors.primaryDark,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.space12),
          _PreferenceItemRow(
            icon: Icons.lock_outline_rounded,
            title: context.tr('Data Privacy & Vault', 'الخصوصية وخزنة البيانات'),
            subtitle: profile.privacyLevel,
            onTap: onPrivacyVaultTap,
            trailing: Icon(
              Icons.shield_outlined,
              size: 20,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.space12),
          _PreferenceItemRow(
            icon: Icons.notifications_active_outlined,
            title: context.tr('Notification Preferences', 'إعدادات الإشعارات واللغة'),
            subtitle: context.tr(
              'Reminders, AI nudges, meal alarms',
              'التذكيرات، تنبيهات الوجبات، والإعدادات',
            ),
            onTap: onNotificationPreferencesTap,
            trailing: Icon(
              Icons.chevron_right_rounded,
              size: 22,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Data & Account Actions card for Screen 22 (export, sign out, delete).
class ProfileAccountActionsCard extends StatelessWidget {
  const ProfileAccountActionsCard({
    required this.appVersionLabel,
    required this.onExportDataTap,
    required this.onSignOutTap,
    required this.onDeleteAccountTap,
    super.key,
  });

  final String appVersionLabel;
  final VoidCallback onExportDataTap;
  final VoidCallback onSignOutTap;
  final VoidCallback onDeleteAccountTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return SehatiCard(
      padding: AppSpacing.heroCardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.manage_accounts_outlined,
                color: AppColors.primary,
                size: 22,
              ),
              const SizedBox(width: AppSpacing.space8),
              Text(
                context.tr('Data & Account Actions', 'إدارة البيانات والحساب'),
                style: AppTextStyles.titleLarge.copyWith(color: colors.onSurface),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space16),
          Material(
            color: colors.surfaceContainerHighest.withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: InkWell(
              onTap: onExportDataTap,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.space12),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: colors.outline.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                      ),
                      child: Icon(
                        Icons.download_for_offline_outlined,
                        size: 18,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            context.tr('Export Personal Health Data', 'تصدير بياناتي الصحية'),
                            style: AppTextStyles.labelButton.copyWith(
                              color: colors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            context.tr(
                              'Includes nutrition logs, macros & biometrics',
                              'يشمل سجلات الوجبات والماكروز والقياسات',
                            ),
                            style: AppTextStyles.bodySmall.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primaryContainer.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'PDF / CSV',
                        style: AppTextStyles.labelChip.copyWith(
                          color: AppColors.primary,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.space12),
          Material(
            color: colors.surfaceContainerHighest.withValues(alpha: 0.75),
            borderRadius: AppRadius.cardBorderRadius,
            child: InkWell(
              onTap: onSignOutTap,
              borderRadius: AppRadius.cardBorderRadius,
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const Icon(
                      Icons.logout_rounded,
                      size: 20,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: AppSpacing.space8),
                    Text(
                      context.tr('Sign Out of SEHATI', 'تسجيل الخروج من SEHATI'),
                      style: AppTextStyles.labelButton.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.space12),
          Center(
            child: Column(
              children: <Widget>[
                TextButton(
                  onPressed: onDeleteAccountTap,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.error,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space12,
                      vertical: AppSpacing.space4,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    context.tr(
                      'Delete Account & Clear Biometric Data',
                      'حذف الحساب ومسح البيانات الحيوية',
                    ),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.error.withValues(alpha: 0.85),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.space4),
                Text(
                  appVersionLabel,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: colors.onSurfaceVariant,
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

class _PreferenceItemRow extends StatelessWidget {
  const _PreferenceItemRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final Widget rowContent = Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(
              icon,
              size: 20,
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: AppSpacing.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: AppTextStyles.titleSmall.copyWith(color: colors.onSurface),
                ),
                Text(
                  subtitle,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.space8),
          trailing,
        ],
      ),
    );

    if (onTap == null) {
      return rowContent;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: rowContent,
    );
  }
}

class _EmeraldSwitch extends StatelessWidget {
  const _EmeraldSwitch({
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: AppConstants.shortAnimation,
        width: 48,
        height: 28,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: value ? AppColors.primary : AppColors.border,
          borderRadius: AppRadius.pillBorderRadius,
        ),
        child: AnimatedAlign(
          duration: AppConstants.shortAnimation,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: value ? AppColors.surface : AppColors.textSecondary,
              shape: BoxShape.circle,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: AppColors.textPrimary.withValues(alpha: 0.14),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
