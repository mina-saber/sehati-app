import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/supabase/supabase_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/sehati_card.dart';
import '../../../shared/repositories/auth_repository.dart';
import '../../../shared/repositories/user_profile_repository.dart';
import '../data/profile_mock_data.dart';
import '../widgets/profile_bottom_nav.dart';
import '../widgets/profile_toast.dart';
import '../widgets/profile_top_bar.dart';
import '../widgets/settings_components.dart';
import '../widgets/settings_hero_card.dart';

/// Screen 23 — Comprehensive App & Account Settings (`profile` feature).
///
/// Uses strictly local mock data and UI-only state management.
/// Cross-feature navigation relies on optional callbacks for Integration Owner.
class Screen23Settings extends StatefulWidget {
  const Screen23Settings({
    super.key,
    this.onHomeTap,
    this.onDiaryTap,
    this.onScanAiTap,
    this.onAnalyticsTap,
    this.onNotificationsTap,
    this.onSignOut,
    this.onAccountDeleted,
  });

  final VoidCallback? onHomeTap;
  final VoidCallback? onDiaryTap;
  final VoidCallback? onScanAiTap;
  final VoidCallback? onAnalyticsTap;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onSignOut;
  final VoidCallback? onAccountDeleted;

  @override
  State<Screen23Settings> createState() => _Screen23SettingsState();
}

class _Screen23SettingsState extends State<Screen23Settings> {
  SettingsUserProfile _user = ProfileMockData.initialSettingsUser;
  final List<NotificationToggleItem> _notifications =
      ProfileMockData.initialNotificationToggles();

  String _selectedLanguage = 'English (US)';
  String _selectedAppearance = 'Light Mode';
  String _selectedUnits = 'Metric (kg, kcal)';
  String _selectedWeekDay = 'Saturday (MENA)';

  bool _aiTrainingConsent = true;
  bool _visionLogStorage = true;

  @override
  void initState() {
    super.initState();
    _loadLiveSettingsProfile();
  }

  Future<void> _loadLiveSettingsProfile() async {
    if (!SupabaseService.isInitialized || AuthRepository.currentUser == null) {
      return;
    }
    final SettingsUserProfile loaded =
        await UserProfileRepository.fetchSettingsProfile();
    if (!mounted) return;
    setState(() {
      _user = loaded;
    });
  }

  int get _activeNotificationCount =>
      _notifications.where((NotificationToggleItem item) => item.enabled).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: ProfileTopBar(
        subtitle: 'Smart Nutrition & AI',
        uppercaseBrand: true,
        showBackButton: true,
        onNotificationsTap: () {
          if (widget.onNotificationsTap != null) {
            widget.onNotificationsTap!();
          } else {
            showProfileToast(context, 'Notifications (Screen 21)');
          }
        },
        onAvatarTap: _openEditProfileSheet,
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenMargin,
                AppSpacing.space16,
                AppSpacing.screenMargin,
                AppSpacing.space32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // 1. TOP PROFILE HERO CARD
                  SettingsHeroCard(
                    user: _user,
                    onEditProfileTap: _openEditProfileSheet,
                  ),
                  const SizedBox(height: AppSpacing.space16),

                  // 2. ACCOUNT SETTINGS
                  const SettingsSectionHeader(
                    title: 'Account Settings',
                    badgeText: 'Synced 2m ago',
                    isBadgeHighlighted: true,
                  ),
                  SehatiCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: <Widget>[
                        SettingsActionTile(
                          icon: Icons.person_rounded,
                          iconBackground: AppColors.primary.withValues(
                            alpha: 0.1,
                          ),
                          iconColor: AppColors.primary,
                          title: 'Personal Information',
                          subtitle: _user.personalSummary,
                          onTap: _openEditProfileSheet,
                        ),
                        SettingsActionTile(
                          icon: Icons.restaurant_menu_rounded,
                          iconBackground: AppColors.secondaryContainer,
                          iconColor: AppColors.secondary,
                          title: 'Health & Dietary Profile',
                          subtitle: _user.dietarySummary,
                          badgeText: _user.targetWeightLabel,
                          badgeBackground: AppColors.primary.withValues(
                            alpha: 0.1,
                          ),
                          badgeTextColor: AppColors.primary,
                          onTap: _openDietaryProfileSheet,
                        ),
                        SettingsActionTile(
                          icon: Icons.security_rounded,
                          iconBackground: AppColors.accentAIContainer,
                          iconColor: AppColors.accentAI,
                          title: 'Password & Security',
                          subtitle: 'Biometrics • 2-Factor Authentication',
                          badgeText: _user.securityBadge,
                          badgeIcon: Icons.face_rounded,
                          onTap: _openSecuritySheet,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space16),

                  // 3. APP PREFERENCES
                  const SettingsSectionHeader(
                    title: 'App Preferences',
                    badgeText: 'Customizable',
                  ),
                  SehatiCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: <Widget>[
                        SettingsActionTile(
                          icon: Icons.language_rounded,
                          title: 'Language',
                          subtitle: 'Select display language',
                          badgeText: _selectedLanguage,
                          trailingIcon: Icons.expand_more_rounded,
                          onTap: () => _openOptionSheet(
                            title: 'Select App Language',
                            options: ProfileMockData.languageOptions,
                            currentValue: _selectedLanguage,
                            onSelected: (String value) {
                              setState(() => _selectedLanguage = value);
                            },
                          ),
                        ),
                        SettingsActionTile(
                          icon: Icons.palette_outlined,
                          title: 'Appearance',
                          subtitle: 'Light, dark or system theme',
                          badgeText: _selectedAppearance,
                          trailingIcon: Icons.expand_more_rounded,
                          onTap: _openAppearanceSheet,
                        ),
                        SettingsActionTile(
                          icon: Icons.straighten_rounded,
                          title: 'Measurement Units',
                          subtitle: 'Weight, volume, energy',
                          badgeText: _selectedUnits,
                          trailingIcon: Icons.expand_more_rounded,
                          onTap: () => _openOptionSheet(
                            title: 'Measurement Standards',
                            options: ProfileMockData.unitOptions,
                            currentValue: _selectedUnits,
                            onSelected: (String value) {
                              setState(() => _selectedUnits = value);
                            },
                          ),
                        ),
                        SettingsActionTile(
                          icon: Icons.calendar_today_rounded,
                          title: 'First Day of Week',
                          subtitle: 'Regional calendar setup',
                          badgeText: _selectedWeekDay,
                          trailingIcon: Icons.expand_more_rounded,
                          onTap: () => _openOptionSheet(
                            title: 'First Day of Week',
                            options: ProfileMockData.weekDayOptions,
                            currentValue: _selectedWeekDay,
                            onSelected: (String value) {
                              setState(() => _selectedWeekDay = value);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space16),

                  // 4. NOTIFICATIONS & REMINDERS
                  SettingsSectionHeader(
                    title: 'Notifications & Reminders',
                    badgeText: '$_activeNotificationCount Active',
                    isBadgeHighlighted: _activeNotificationCount > 0,
                  ),
                  SehatiCard(
                    padding: const EdgeInsets.all(AppSpacing.space8),
                    child: Column(
                      children: List<Widget>.generate(_notifications.length, (
                        int index,
                      ) {
                        final NotificationToggleItem item =
                            _notifications[index];
                        return SettingsSwitchTile(
                          item: item,
                          onChanged: (bool nextState) {
                            setState(() {
                              _notifications[index] = item.copyWith(
                                enabled: nextState,
                              );
                            });
                            showProfileToast(
                              context,
                              nextState
                                  ? 'Reminder enabled'
                                  : 'Reminder disabled',
                            );
                          },
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space16),

                  // 5. PRIVACY & DATA GOVERNANCE
                  const SettingsSectionHeader(
                    title: 'Privacy & Data Governance',
                    badgeText: 'Encrypted',
                    badgeIcon: Icons.lock_rounded,
                    isBadgeHighlighted: true,
                  ),
                  SehatiCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: <Widget>[
                        SettingsActionTile(
                          icon: Icons.policy_outlined,
                          title: 'Privacy Policy',
                          subtitle: 'HIPAA & GDPR aligned standards',
                          onTap: () => _openLegalDialog(
                            title: 'Privacy Policy',
                            body: 'SEHATI adheres to HIPAA and GDPR principles '
                                'for encrypting personal nutrition and biometric '
                                'data. No third-party ad tracking is permitted.',
                          ),
                        ),
                        SettingsActionTile(
                          icon: Icons.gavel_rounded,
                          title: 'Terms of Service',
                          subtitle: 'User rights and service agreement',
                          onTap: () => _openLegalDialog(
                            title: 'Terms of Service',
                            body: 'SEHATI nutritional recommendations are '
                                'designed for wellness support and do not '
                                'replace licensed medical care.',
                          ),
                        ),
                        SettingsActionTile(
                          icon: Icons.tune_rounded,
                          title: 'Manage Consent & AI Data',
                          subtitle: 'Control training & vision log access',
                          onTap: _openConsentSheet,
                        ),
                        SettingsActionTile(
                          icon: Icons.download_rounded,
                          title: 'Export Nutrition Records',
                          subtitle: 'Clinical summary for doctor visit',
                          badgeText: 'PDF & JSON',
                          badgeBackground: AppColors.primary.withValues(
                            alpha: 0.1,
                          ),
                          badgeTextColor: AppColors.primary,
                          onTap: () => showProfileToast(
                            context,
                            'Preparing Export Package (PDF + JSON)',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space16),

                  // 6. SUPPORT & COMMUNITY
                  const SettingsSectionHeader(
                    title: 'Support & Community',
                    badgeText: 'v2.4.1 (Build 380)',
                  ),
                  SehatiCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: <Widget>[
                        SettingsActionTile(
                          icon: Icons.help_center_outlined,
                          title: 'Help Center & FAQs',
                          subtitle: 'Guides for food scanning and macros',
                          onTap: _openHelpCenterSheet,
                        ),
                        SettingsActionTile(
                          icon: Icons.support_agent_rounded,
                          iconBackground: AppColors.primary.withValues(
                            alpha: 0.1,
                          ),
                          iconColor: AppColors.primary,
                          title: 'Nutritionist Support Desk',
                          subtitle: 'Direct 1-on-1 certified dietitian',
                          badgeText: 'Avg ~10m',
                          badgeBackground: AppColors.secondaryContainer,
                          badgeTextColor: AppColors.secondary,
                          onTap: () => showProfileToast(
                            context,
                            'Connecting to SEHATI Clinical Desk',
                          ),
                        ),
                        SettingsActionTile(
                          icon: Icons.rate_review_outlined,
                          title: 'Send Feedback & Feature Request',
                          subtitle: 'Help improve food AI detection',
                          onTap: _openFeedbackSheet,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space20),

                  // 7. DANGER ZONE & SESSION ACTIONS
                  SettingsDangerZoneSection(
                    onSignOutTap: _openSignOutSheet,
                    onDeleteAccountTap: _openDeleteAccountSheet,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: ProfileBottomNavBar(
        fourthTabLabel: 'Analytics',
        fourthTabIcon: Icons.analytics_outlined,
        scanAiIcon: Icons.document_scanner_rounded,
        onHomeTap: widget.onHomeTap ??
            () => showProfileToast(context, 'Navigating to Home Dashboard'),
        onDiaryTap: widget.onDiaryTap ??
            () => showProfileToast(context, 'Navigating to Food Diary'),
        onScanAiTap: widget.onScanAiTap ??
            () => showProfileToast(context, 'Launching AI Food Scanner'),
        onGoalsTap: widget.onAnalyticsTap ??
            () => showProfileToast(context, 'Navigating to Analytics'),
        onProfileTap: () => showProfileToast(context, 'Already on Settings'),
      ),
    );
  }

  Future<void> _openEditProfileSheet() async {
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final TextEditingController nameCtrl = TextEditingController(
      text: _user.fullName,
    );
    final TextEditingController emailCtrl = TextEditingController(
      text: _user.email,
    );
    final TextEditingController infoCtrl = TextEditingController(
      text: _user.personalSummary,
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return SettingsSheetContainer(
          title: 'Edit Personal Information',
          subtitle: 'Member ${_user.memberId}',
          leadingIcon: Icons.person_rounded,
          leadingBackground: AppColors.primaryContainer,
          leadingColor: AppColors.primaryDark,
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                CustomTextField(
                  label: 'Full Name',
                  controller: nameCtrl,
                  validator: (String? value) {
                    if (value == null || value.trim().length < 2) {
                      return 'Please enter your full name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.space12),
                CustomTextField(
                  label: 'Email Address',
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  validator: (String? value) {
                    final String trimmed = value?.trim() ?? '';
                    if (!trimmed.contains('@') || !trimmed.contains('.')) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.space12),
                CustomTextField(
                  label: 'Biometric Summary',
                  controller: infoCtrl,
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Biometric summary cannot be empty';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.space20),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: CustomButton(
                        text: 'Cancel',
                        variant: CustomButtonVariant.secondary,
                        onPressed: () => Navigator.of(sheetContext).pop(),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space12),
                    Expanded(
                      child: CustomButton(
                        text: 'Save Changes',
                        onPressed: () {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          setState(() {
                            _user = _user.copyWith(
                              fullName: nameCtrl.text.trim(),
                              email: emailCtrl.text.trim(),
                              personalSummary: infoCtrl.text.trim(),
                            );
                          });
                          Navigator.of(sheetContext).pop();
                          if (SupabaseService.isInitialized &&
                              AuthRepository.currentUser != null) {
                            UserProfileRepository.updateIdentity(
                              fullName: nameCtrl.text.trim(),
                              email: emailCtrl.text.trim(),
                            ).catchError((Object err) {
                              if (mounted) {
                                showProfileToast(
                                  context,
                                  AuthRepository.friendlyErrorMessage(err),
                                );
                              }
                            });
                          }
                          showProfileToast(
                            context,
                            'Personal profile updated',
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    nameCtrl.dispose();
    emailCtrl.dispose();
    infoCtrl.dispose();
  }

  Future<void> _openDietaryProfileSheet() async {
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final TextEditingController dietaryCtrl = TextEditingController(
      text: _user.dietarySummary,
    );
    final TextEditingController targetCtrl = TextEditingController(
      text: _user.targetWeightLabel,
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return SettingsSheetContainer(
          title: 'Health & Dietary Profile',
          subtitle: 'Adjust nutritional focus and target milestone',
          leadingIcon: Icons.restaurant_menu_rounded,
          leadingBackground: AppColors.secondaryContainer,
          leadingColor: AppColors.secondary,
          child: Form(
            key: formKey,
            child: Column(
              children: <Widget>[
                CustomTextField(
                  label: 'Dietary Preferences',
                  controller: dietaryCtrl,
                  validator: (String? value) =>
                      (value == null || value.trim().isEmpty)
                          ? 'Enter dietary style'
                          : null,
                ),
                const SizedBox(height: AppSpacing.space12),
                CustomTextField(
                  label: 'Target Label',
                  controller: targetCtrl,
                  validator: (String? value) =>
                      (value == null || value.trim().isEmpty)
                          ? 'Enter target label'
                          : null,
                ),
                const SizedBox(height: AppSpacing.space20),
                CustomButton(
                  text: 'Save Dietary Profile',
                  onPressed: () {
                    if (!(formKey.currentState?.validate() ?? false)) return;
                    setState(() {
                      _user = _user.copyWith(
                        dietarySummary: dietaryCtrl.text.trim(),
                        targetWeightLabel: targetCtrl.text.trim(),
                      );
                    });
                    Navigator.of(sheetContext).pop();
                    showProfileToast(context, 'Dietary profile updated');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );

    dietaryCtrl.dispose();
    targetCtrl.dispose();
  }

  Future<void> _openSecuritySheet() async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return SettingsSheetContainer(
          title: 'Password & Security',
          subtitle: 'Biometrics and 2-Factor Authentication status',
          leadingIcon: Icons.security_rounded,
          leadingBackground: AppColors.accentAIContainer,
          leadingColor: AppColors.accentAI,
          child: Column(
            children: <Widget>[
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.face_rounded,
                  color: AppColors.primary,
                ),
                title: Text(
                  'Face ID / Biometric Unlock',
                  style: AppTextStyles.titleSmall,
                ),
                subtitle: Text(
                  'Enabled for SEHATI Health Vault access',
                  style: AppTextStyles.bodySmall,
                ),
                trailing: const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.primary,
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.verified_user_outlined,
                  color: AppColors.accentAI,
                ),
                title: Text(
                  'Two-Factor Authentication',
                  style: AppTextStyles.titleSmall,
                ),
                subtitle: Text(
                  'Active via verified authenticator',
                  style: AppTextStyles.bodySmall,
                ),
                trailing: const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.space12),
              CustomButton(
                text: 'Done',
                onPressed: () => Navigator.of(sheetContext).pop(),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openOptionSheet({
    required String title,
    required List<PreferenceSheetOption> options,
    required String currentValue,
    required ValueChanged<String> onSelected,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return SettingsSheetContainer(
          title: title,
          child: Column(
            children: options.map((PreferenceSheetOption option) {
              final bool isSelected = option.label == currentValue;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.space8),
                child: InkWell(
                  onTap: () {
                    onSelected(option.label);
                    Navigator.of(sheetContext).pop();
                    showProfileToast(context, 'Updated to ${option.label}');
                  },
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.space12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.1)
                          : AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                option.title,
                                style: AppTextStyles.titleSmall.copyWith(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.textPrimary,
                                ),
                              ),
                              if (option.subtitle != null) ...<Widget>[
                                const SizedBox(height: 2),
                                Text(
                                  option.subtitle!,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        Icon(
                          Icons.check_circle_rounded,
                          color: isSelected
                              ? AppColors.primary
                              : Colors.transparent,
                          size: 22,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Future<void> _openAppearanceSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return SettingsSheetContainer(
          title: 'Choose Theme',
          child: Row(
            children: ProfileMockData.appearanceOptions.map((
              PreferenceSheetOption option,
            ) {
              final bool isSelected = option.label == _selectedAppearance;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: InkWell(
                    onTap: () {
                      setState(() => _selectedAppearance = option.label);
                      Navigator.of(sheetContext).pop();
                      showProfileToast(context, 'Updated to ${option.label}');
                    },
                    borderRadius: AppRadius.cardBorderRadius,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.space16,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary.withValues(alpha: 0.1)
                            : AppColors.surfaceVariant,
                        borderRadius: AppRadius.cardBorderRadius,
                      ),
                      child: Column(
                        children: <Widget>[
                          Icon(
                            option.icon ?? Icons.light_mode_rounded,
                            size: 28,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textPrimary,
                          ),
                          const SizedBox(height: AppSpacing.space8),
                          Text(
                            option.title,
                            style: AppTextStyles.labelChip.copyWith(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Future<void> _openConsentSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setSheetState) {
            return SettingsSheetContainer(
              title: 'Manage Consent & AI Data',
              subtitle: 'Control training & vision log access',
              leadingIcon: Icons.tune_rounded,
              child: Column(
                children: <Widget>[
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _aiTrainingConsent,
                    activeThumbColor: AppColors.primary,
                    title: Text(
                      'Anonymized Food AI Improvement',
                      style: AppTextStyles.titleSmall,
                    ),
                    subtitle: Text(
                      'Help improve portion size estimation accuracy',
                      style: AppTextStyles.bodySmall,
                    ),
                    onChanged: (bool val) {
                      setSheetState(() => _aiTrainingConsent = val);
                      setState(() => _aiTrainingConsent = val);
                    },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _visionLogStorage,
                    activeThumbColor: AppColors.primary,
                    title: Text(
                      'Encrypted Meal Photo History',
                      style: AppTextStyles.titleSmall,
                    ),
                    subtitle: Text(
                      'Keep meal thumbnails inside private diary logs',
                      style: AppTextStyles.bodySmall,
                    ),
                    onChanged: (bool val) {
                      setSheetState(() => _visionLogStorage = val);
                      setState(() => _visionLogStorage = val);
                    },
                  ),
                  const SizedBox(height: AppSpacing.space12),
                  CustomButton(
                    text: 'Save Preferences',
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      showProfileToast(
                        context,
                        'AI privacy consent preferences saved',
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openHelpCenterSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return SettingsSheetContainer(
          title: 'Help Center & FAQs',
          subtitle: 'Quick answers for scanning & macro tracking',
          leadingIcon: Icons.help_center_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '• How does Scan AI estimate calories?',
                style: AppTextStyles.labelButton,
              ),
              const SizedBox(height: 4),
              Text(
                'Capture your plate in good lighting; SEHATI detects dishes '
                'and lets you refine serving weights before logging.',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.space12),
              Text(
                '• How do I switch between Metric and Imperial?',
                style: AppTextStyles.labelButton,
              ),
              const SizedBox(height: 4),
              Text(
                'Tap Measurement Units under App Preferences to switch anytime.',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.space16),
              CustomButton(
                text: 'Got It',
                onPressed: () => Navigator.of(sheetContext).pop(),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openFeedbackSheet() async {
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final TextEditingController feedbackCtrl = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return SettingsSheetContainer(
          title: 'Send Feedback',
          subtitle: 'Help improve SEHATI food AI detection',
          leadingIcon: Icons.rate_review_outlined,
          child: Form(
            key: formKey,
            child: Column(
              children: <Widget>[
                CustomTextField(
                  label: 'Your Feedback or Suggestion',
                  hintText: 'Tell us what feature or dish detection to add...',
                  controller: feedbackCtrl,
                  maxLines: 4,
                  minLines: 3,
                  validator: (String? value) {
                    if (value == null || value.trim().length < 5) {
                      return 'Please enter at least 5 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.space16),
                CustomButton(
                  text: 'Submit Feedback',
                  onPressed: () {
                    if (!(formKey.currentState?.validate() ?? false)) return;
                    Navigator.of(sheetContext).pop();
                    showProfileToast(
                      context,
                      'Thank you! Feedback received locally.',
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );

    feedbackCtrl.dispose();
  }

  Future<void> _openLegalDialog({
    required String title,
    required String body,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openSignOutSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return SettingsSheetContainer(
          title: 'Sign Out of SEHATI?',
          subtitle:
              'Your daily logged macros will be saved to your cloud profile.',
          leadingIcon: Icons.logout_rounded,
          child: Row(
            children: <Widget>[
              Expanded(
                child: CustomButton(
                  text: 'Cancel',
                  variant: CustomButtonVariant.secondary,
                  onPressed: () => Navigator.of(sheetContext).pop(),
                ),
              ),
              const SizedBox(width: AppSpacing.space12),
              Expanded(
                child: CustomButton(
                  text: 'Sign Out',
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    if (widget.onSignOut != null) {
                      widget.onSignOut!();
                    } else {
                      showProfileToast(
                        context,
                        'Signed out safely. Redirecting...',
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openDeleteAccountSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return SettingsSheetContainer(
          title: 'Permanent Account Purge',
          subtitle: 'Irreversible action',
          titleColor: AppColors.error,
          leadingIcon: Icons.delete_forever_rounded,
          leadingBackground: AppColors.error.withValues(alpha: 0.1),
          leadingColor: AppColors.error,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                padding: AppSpacing.cardPadding,
                decoration: BoxDecoration(
                  color: AppColors.errorContainer.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'This will permanently delete:',
                      style: AppTextStyles.labelButton.copyWith(
                        color: AppColors.error,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '• All logged meals, photos, and AI scanner history\n'
                      '• Metabolic health milestones and target projections\n'
                      '• Active SEHATI Pro membership subscription linkage',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.space16),
              Material(
                color: AppColors.error,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: InkWell(
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    if (widget.onAccountDeleted != null) {
                      widget.onAccountDeleted!();
                    } else {
                      showProfileToast(context, 'Account purge requested.');
                    }
                  },
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: SizedBox(
                    height: 48,
                    child: Center(
                      child: Text(
                        'Yes, Permanently Delete',
                        style: AppTextStyles.labelButton.copyWith(
                          color: AppColors.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.space8),
              CustomButton(
                text: 'Keep My Account',
                variant: CustomButtonVariant.secondary,
                onPressed: () => Navigator.of(sheetContext).pop(),
              ),
            ],
          ),
        );
      },
    );
  }
}
