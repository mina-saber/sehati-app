import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/ai_assistant_models.dart';

/// Grouped notification preference toggles card for Screen 21.
class PreferenceScheduleCard extends StatelessWidget {
  const PreferenceScheduleCard({
    required this.preferences,
    required this.onTogglePreference,
    super.key,
    this.onActionTap,
  });

  final List<NotificationPreference> preferences;
  final void Function(String id, bool enabled) onTogglePreference;
  final ValueChanged<NotificationPreference>? onActionTap;

  @override
  Widget build(BuildContext context) {
    return SehatiCard(
      elevation: SehatiElevationLevel.level1,
      padding: const EdgeInsets.all(AppSpacing.space16),
      child: Column(
        children: List<Widget>.generate(preferences.length, (int index) {
          final NotificationPreference pref = preferences[index];
          final bool isLast = index == preferences.length - 1;
          return Column(
            children: <Widget>[
              _PreferenceRow(
                preference: pref,
                onChanged: (bool value) => onTogglePreference(pref.id, value),
                onActionTap:
                    pref.actionLabel != null && onActionTap != null
                        ? () => onActionTap!(pref)
                        : null,
              ),
              if (!isLast) ...<Widget>[
                const SizedBox(height: AppSpacing.space12),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: AppSpacing.space12),
              ],
            ],
          );
        }),
      ),
    );
  }
}

class _PreferenceRow extends StatelessWidget {
  const _PreferenceRow({
    required this.preference,
    required this.onChanged,
    this.onActionTap,
  });

  final NotificationPreference preference;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onActionTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 40,
          height: 40,
          margin: const EdgeInsets.only(top: 2),
          decoration: BoxDecoration(
            color: preference.iconBackgroundColor,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(
            preference.icon,
            color: preference.iconColor,
            size: 21,
          ),
        ),
        const SizedBox(width: AppSpacing.space12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                preference.title,
                style: AppTextStyles.titleSmall.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                preference.subtitle,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: preference.tagBackgroundColor ??
                          AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      preference.tagLabel,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: preference.tagTextColor ??
                            AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (preference.actionLabel != null) ...<Widget>[
                    Text(
                      '•',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                    GestureDetector(
                      onTap: onActionTap,
                      child: Text(
                        preference.actionLabel!,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.space8),
        Switch.adaptive(
          value: preference.isEnabled,
          onChanged: onChanged,
          activeTrackColor: AppColors.primary,
          activeThumbColor: AppColors.onPrimary,
        ),
      ],
    );
  }
}

/// Quiet hours status banner shown at the bottom of the Notifications screen.
class QuietHoursBanner extends StatelessWidget {
  const QuietHoursBanner({
    required this.isQuietHoursAuto,
    required this.scheduleText,
    super.key,
    this.onTap,
  });

  final bool isQuietHoursAuto;
  final String scheduleText;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.space16),
        decoration: BoxDecoration(
          color: AppColors.accentAIContainer.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: AppColors.accentAI.withValues(alpha: 0.14),
          ),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                boxShadow: AppShadows.level1,
              ),
              child: const Icon(
                Icons.bedtime_outlined,
                color: AppColors.textPrimary,
                size: 19,
              ),
            ),
            const SizedBox(width: AppSpacing.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    isQuietHoursAuto
                        ? 'Quiet Hours Active'
                        : 'Quiet Hours Paused',
                    style: AppTextStyles.titleSmall.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    scheduleText,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.xs),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                isQuietHoursAuto ? 'Auto' : 'Off',
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
