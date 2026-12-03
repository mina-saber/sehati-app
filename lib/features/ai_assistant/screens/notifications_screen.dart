import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_button.dart';
import '../data/ai_assistant_mock_data.dart';
import '../data/ai_assistant_models.dart';
import '../widgets/notification_reminder_card.dart';
import '../widgets/preference_schedule_card.dart';
import '../widgets/streak_momentum_card.dart';

/// Screen 21: Smart Notifications, Reminders, and Preference Schedule.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    this.title = 'Notifications',
    this.onBackPressed,
    this.onProfileTap,
    this.onLogDinnerTap,
    this.onViewReportTap,
    this.onHydrationAdded,
  });

  final String title;
  final VoidCallback? onBackPressed;
  final VoidCallback? onProfileTap;
  final VoidCallback? onLogDinnerTap;
  final VoidCallback? onViewReportTap;
  final ValueChanged<double>? onHydrationAdded;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late List<NotificationItem> _notifications;
  late List<NotificationPreference> _preferences;
  bool _isQuietHoursAuto = true;
  String _quietHoursWindow = '10:00 PM – 7:30 AM (Silent)';

  @override
  void initState() {
    super.initState();
    _notifications = AiAssistantMockData.initialNotifications();
    _preferences = AiAssistantMockData.initialPreferences();
  }

  int get _pendingCount => _notifications
      .where((NotificationItem n) => n.isToday && n.isUnread)
      .length;

  bool get _hasAnyActivePreference =>
      _preferences.any((NotificationPreference p) => p.isEnabled);

  void _markAllRead() {
    setState(() {
      _notifications = _notifications
          .map((NotificationItem item) => item.copyWith(isUnread: false))
          .toList();
    });
  }

  void _resetDemoReminders() {
    setState(() {
      _notifications = AiAssistantMockData.initialNotifications();
      _preferences = AiAssistantMockData.initialPreferences();
      _isQuietHoursAuto = true;
      _quietHoursWindow = '10:00 PM – 7:30 AM (Silent)';
    });
  }

  void _handleLogDinner(String id) {
    setState(() {
      _notifications = _notifications.map((NotificationItem item) {
        if (item.id == id) {
          return item.copyWith(
            isUnread: false,
            isSnoozed: false,
            isActionCompleted: true,
          );
        }
        return item;
      }).toList();
    });

    widget.onLogDinnerTap?.call();

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Dinner logging opened — keep your 12-day streak!'),
          backgroundColor: AppColors.primaryDark,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _handleSnoozeDinner(String id) {
    setState(() {
      _notifications = _notifications.map((NotificationItem item) {
        if (item.id == id) {
          return item.copyWith(
            isUnread: false,
            isSnoozed: !item.isSnoozed,
          );
        }
        return item;
      }).toList();
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Dinner reminder snoozed for 15 minutes.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _handleQuickAddWater(String id) {
    double updatedLiters = 2.05;
    setState(() {
      _notifications = _notifications.map((NotificationItem item) {
        if (item.id == id) {
          final double current = item.waterCurrentLiters ?? 1.8;
          final double goal = item.waterGoalLiters ?? 2.4;
          updatedLiters = (current + 0.25).clamp(0.0, goal);
          return item.copyWith(
            isUnread: false,
            isActionCompleted: true,
            waterCurrentLiters: updatedLiters,
          );
        }
        return item;
      }).toList();
    });

    widget.onHydrationAdded?.call(updatedLiters);
  }

  void _handleViewReport() {
    if (widget.onViewReportTap != null) {
      widget.onViewReportTap!();
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenMargin,
              0,
              AppSpacing.screenMargin,
              AppSpacing.space24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.accentAIContainer,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: const Icon(
                        Icons.insights_rounded,
                        color: AppColors.accentAI,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space12),
                    const Expanded(
                      child: Text(
                        'Weekly Metabolic Projection',
                        style: AppTextStyles.headlineMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.space16),
                Text(
                  'You lost 0.5 kg ahead of your target pace this week. Daily metabolic expenditure averaged +120 kcal/day higher than last week, bringing your predicted goal date to Nov 18.',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.space20),
                CustomButton(
                  text: 'Done',
                  variant: CustomButtonVariant.ai,
                  onPressed: () => Navigator.of(sheetContext).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleTogglePreference(String id, bool enabled) {
    setState(() {
      _preferences = _preferences.map((NotificationPreference pref) {
        if (pref.id == id) {
          return pref.copyWith(isEnabled: enabled);
        }
        return pref;
      }).toList();
    });
  }

  void _showEditMealScheduleSheet(NotificationPreference pref) {
    String selectedPreset = pref.subtitle;
    const List<String> presets = <String>[
      'Breakfast 8:00 AM • Lunch 1:00 PM • Dinner 7:30 PM',
      'Breakfast 9:00 AM • Lunch 2:00 PM • Dinner 8:00 PM',
      'Breakfast 7:30 AM • Lunch 12:30 PM • Dinner 6:45 PM',
    ];

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenMargin,
                  0,
                  AppSpacing.screenMargin,
                  AppSpacing.space24,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'Meal Reminder Schedule',
                      style: AppTextStyles.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.space8),
                    Text(
                      'Choose when SEHATI nudges you to log meals:',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space12),
                    ...presets.map(
                      (String option) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          selectedPreset == option
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_off_rounded,
                          color: selectedPreset == option
                              ? AppColors.primary
                              : AppColors.textMuted,
                        ),
                        title: Text(
                          option,
                          style: AppTextStyles.bodyMediumStrong,
                        ),
                        onTap: () =>
                            setModalState(() => selectedPreset = option),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space16),
                    CustomButton(
                      text: 'Save Schedule',
                      onPressed: () {
                        setState(() {
                          _preferences = _preferences.map((
                            NotificationPreference item,
                          ) {
                            if (item.id == pref.id) {
                              return item.copyWith(subtitle: selectedPreset);
                            }
                            return item;
                          }).toList();
                        });
                        Navigator.of(sheetContext).pop();
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showQuietHoursSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenMargin,
              0,
              AppSpacing.screenMargin,
              AppSpacing.space24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Quiet Hours',
                  style: AppTextStyles.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.space8),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Automatic Quiet Hours',
                    style: AppTextStyles.titleSmall,
                  ),
                  subtitle: Text(
                    _quietHoursWindow,
                    style: AppTextStyles.bodySmall,
                  ),
                  value: _isQuietHoursAuto,
                  activeTrackColor: AppColors.primary,
                  onChanged: (bool value) {
                    setState(() => _isQuietHoursAuto = value);
                    Navigator.of(sheetContext).pop();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<NotificationItem> todayItems =
        _notifications.where((NotificationItem n) => n.isToday).toList();
    final List<NotificationItem> earlierItems =
        _notifications.where((NotificationItem n) => !n.isToday).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: widget.title,
        backgroundColor: AppColors.surface,
        showBottomBorder: true,
        leading: IconButton(
          onPressed:
              widget.onBackPressed ?? () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          tooltip: 'Back',
        ),
        actions: <Widget>[
          PopupMenuButton<String>(
            icon: const Icon(
              Icons.more_vert_rounded,
              color: AppColors.textSecondary,
            ),
            onSelected: (String value) {
              if (value == 'mark_read') {
                _markAllRead();
              } else if (value == 'reset') {
                _resetDemoReminders();
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'mark_read',
                child: Text('Mark all as read'),
              ),
              const PopupMenuItem<String>(
                value: 'reset',
                child: Text('Reset demo reminders'),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.space8),
            child: InkWell(
              onTap: widget.onProfileTap,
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
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenMargin,
          AppSpacing.space12,
          AppSpacing.screenMargin,
          AppSpacing.space32,
        ),
        children: <Widget>[
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.space8,
            runSpacing: AppSpacing.space8,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accentAIContainer.withValues(alpha: 0.7),
                  borderRadius: AppRadius.pillBorderRadius,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _hasAnyActivePreference
                            ? AppColors.primary
                            : AppColors.textMuted,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space8),
                    Text(
                      _hasAnyActivePreference
                          ? 'Smart Reminders Active'
                          : 'Reminders Paused',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: _pendingCount == 0 ? null : _markAllRead,
                icon: Icon(
                  _pendingCount == 0
                      ? Icons.done_rounded
                      : Icons.done_all_rounded,
                  size: 16,
                  color: _pendingCount == 0
                      ? AppColors.textMuted
                      : AppColors.primary,
                ),
                label: Text(
                  _pendingCount == 0 ? 'All caught up!' : 'Mark all read',
                  style: AppTextStyles.labelChip.copyWith(
                    color: _pendingCount == 0
                        ? AppColors.textMuted
                        : AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space12),
          const StreakMomentumCard(
            streakDays: 12,
            days: AiAssistantMockData.weeklyStreakDays,
          ),
          const SizedBox(height: AppSpacing.space24),
          Row(
            children: <Widget>[
              Expanded(
                child: Wrap(
                  spacing: AppSpacing.space8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      "Today's Reminders",
                      style: AppTextStyles.headlineMedium.copyWith(fontSize: 18),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer.withValues(alpha: 0.75),
                        borderRadius: AppRadius.pillBorderRadius,
                      ),
                      child: Text(
                        'Oct 24',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              Text(
                '$_pendingCount pending',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space12),
          ...todayItems.map(
            (NotificationItem item) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.space16),
              child: NotificationReminderCard(
                item: item,
                onLogDinner: () => _handleLogDinner(item.id),
                onSnoozeDinner: () => _handleSnoozeDinner(item.id),
                onQuickAddWater: () => _handleQuickAddWater(item.id),
                onViewReport: _handleViewReport,
              ),
            ),
          ),
          if (earlierItems.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.space4),
            Row(
              children: <Widget>[
                Text(
                  'YESTERDAY',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(width: AppSpacing.space12),
                const Expanded(
                  child: Divider(height: 1, color: AppColors.border),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.space12),
            ...earlierItems.map(
              (NotificationItem item) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.space24),
                child: NotificationReminderCard(
                  item: item,
                  onViewReport: _handleViewReport,
                ),
              ),
            ),
          ],
          Row(
            children: <Widget>[
              Expanded(
                child: Wrap(
                  spacing: AppSpacing.space8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      'Preference Schedule',
                      style: AppTextStyles.headlineMedium.copyWith(fontSize: 18),
                    ),
                    const Icon(
                      Icons.tune_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              Text(
                'Customized for you',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space12),
          PreferenceScheduleCard(
            preferences: _preferences,
            onTogglePreference: _handleTogglePreference,
            onActionTap: _showEditMealScheduleSheet,
          ),
          const SizedBox(height: AppSpacing.space16),
          QuietHoursBanner(
            isQuietHoursAuto: _isQuietHoursAuto,
            scheduleText: _quietHoursWindow,
            onTap: _showQuietHoursSheet,
          ),
        ],
      ),
    );
  }
}
