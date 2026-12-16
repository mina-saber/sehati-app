import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/supabase/supabase_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme_controller.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/disposables_scope.dart';
import '../../../core/widgets/sehati_card.dart';
import '../../../shared/repositories/auth_repository.dart';
import '../../../shared/repositories/user_profile_repository.dart';
import '../data/profile_mock_data.dart';
import '../widgets/health_export_sheet.dart';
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

  String _selectedUnits = 'Metric (kg, kcal)';
  String _selectedWeekDay = 'Saturday (MENA)';

  bool _aiTrainingConsent = true;
  bool _visionLogStorage = true;
  late bool _isInitialLoading;

  @override
  void initState() {
    super.initState();
    _isInitialLoading =
        SupabaseService.isInitialized && AuthRepository.currentUser != null;
    _loadLiveSettingsProfile();
  }

  Future<void> _loadLiveSettingsProfile() async {
    if (!SupabaseService.isInitialized || AuthRepository.currentUser == null) {
      if (_isInitialLoading && mounted) {
        setState(() => _isInitialLoading = false);
      }
      return;
    }
    try {
      final SettingsUserProfile loaded =
          await UserProfileRepository.fetchSettingsProfile();
      if (!mounted) return;
      setState(() {
        _user = loaded;
        _isInitialLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isInitialLoading = false);
    }
  }

  int get _activeNotificationCount =>
      _notifications.where((NotificationToggleItem item) => item.enabled).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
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
        child: _isInitialLoading
            ? const Center(child: CircularProgressIndicator())
            : Center(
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
                  SettingsSectionHeader(
                    title: context.tr('Account Settings', 'إعدادات الحساب'),
                    badgeText: context.tr('Synced 2m ago', 'مزامنة محدثة'),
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
                          title: context.tr('Personal Information', 'المعلومات الشخصية'),
                          subtitle: _user.personalSummary,
                          onTap: _openEditProfileSheet,
                        ),
                        SettingsActionTile(
                          icon: Icons.restaurant_menu_rounded,
                          iconBackground: AppColors.secondaryContainer,
                          iconColor: AppColors.secondary,
                          title: context.tr('Health & Dietary Profile', 'الملف الصحي والغذائي'),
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
                          title: context.tr('Password & Security', 'كلمة المرور والأمان'),
                          subtitle: context.tr(
                            'Supabase Auth • Password Reset',
                            'توثيق Supabase • تغيير كلمة المرور',
                          ),
                          badgeText: context.tr('Protected', 'محمي'),
                          badgeIcon: Icons.verified_user_rounded,
                          onTap: _openSecuritySheet,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space16),

                  // 3. APP PREFERENCES
                  SettingsSectionHeader(
                    title: context.tr('App Preferences', 'تفضيلات التطبيق'),
                    badgeText: context.tr('Customizable', 'قابل للتخصيص'),
                  ),
                  SehatiCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: <Widget>[
                        SettingsActionTile(
                          icon: Icons.language_rounded,
                          title: context.tr('Language', 'اللغة'),
                          subtitle: context.tr('Select display language', 'اختر لغة التطبيق'),
                          badgeText: AppLocaleController.currentLanguageLabel,
                          trailingIcon: Icons.expand_more_rounded,
                          onTap: () => _openOptionSheet(
                            title: context.tr('Select App Language', 'اختر لغة التطبيق'),
                            options: ProfileMockData.languageOptions,
                            currentValue: AppLocaleController.currentLanguageLabel,
                            onSelected: (String value) {
                              AppLocaleController.setLanguageLabel(value);
                              setState(() {});
                            },
                          ),
                        ),
                        SettingsActionTile(
                          icon: Icons.palette_outlined,
                          title: context.tr('Appearance', 'المظهر'),
                          subtitle: context.tr('Light, dark or system theme', 'الوضع الفاتح أو الداكن'),
                          badgeText: _localizedAppearanceLabel(
                            context,
                            AppThemeController.currentAppearanceLabel,
                          ),
                          trailingIcon: Icons.expand_more_rounded,
                          onTap: _openAppearanceSheet,
                        ),
                        SettingsActionTile(
                          icon: Icons.straighten_rounded,
                          title: context.tr('Measurement Units', 'وحدات القياس'),
                          subtitle: context.tr('Weight, volume, energy', 'الوزن والحجم والسعرات'),
                          badgeText: _selectedUnits,
                          trailingIcon: Icons.expand_more_rounded,
                          onTap: () => _openOptionSheet(
                            title: context.tr('Measurement Standards', 'وحدات القياس'),
                            options: ProfileMockData.unitOptions,
                            currentValue: _selectedUnits,
                            onSelected: (String value) {
                              setState(() => _selectedUnits = value);
                            },
                          ),
                        ),
                        SettingsActionTile(
                          icon: Icons.calendar_today_rounded,
                          title: context.tr('First Day of Week', 'أول يوم في الأسبوع'),
                          subtitle: context.tr('Regional calendar setup', 'إعداد التقويم الإقليمي'),
                          badgeText: _selectedWeekDay,
                          trailingIcon: Icons.expand_more_rounded,
                          onTap: () => _openOptionSheet(
                            title: context.tr('First Day of Week', 'أول يوم في الأسبوع'),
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
                    title: context.tr('Notifications & Reminders', 'الإشعارات والتذكيرات'),
                    badgeText: context.tr(
                      '$_activeNotificationCount Active',
                      '$_activeNotificationCount نشط',
                    ),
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
                                  ? context.tr('Reminder enabled', 'تم تفعيل التذكير')
                                  : context.tr('Reminder disabled', 'تم إيقاف التذكير'),
                            );
                          },
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space16),

                  // 5. PRIVACY & DATA GOVERNANCE
                  SettingsSectionHeader(
                    title: context.tr('Privacy & Data Governance', 'الخصوصية وإدارة البيانات'),
                    badgeText: context.tr('Encrypted', 'مشفر'),
                    badgeIcon: Icons.lock_rounded,
                    isBadgeHighlighted: true,
                  ),
                  SehatiCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: <Widget>[
                        SettingsActionTile(
                          icon: Icons.policy_outlined,
                          title: context.tr('Privacy Policy', 'سياسة الخصوصية'),
                          subtitle: context.tr(
                            'HIPAA & GDPR aligned standards',
                            'معايير متوافقة مع HIPAA وGDPR',
                          ),
                          onTap: () => _openLegalDialog(
                            title: context.tr('Privacy Policy', 'سياسة الخصوصية'),
                            body: context.tr(
                              'SEHATI adheres to HIPAA and GDPR principles '
                              'for encrypting personal nutrition and biometric '
                              'data. No third-party ad tracking is permitted.',
                              'يلتزم تطبيق SEHATI بمبادئ HIPAA وGDPR لتشفير بياناتك '
                              'الغذائية والحيوية، ولا يُسمح بأي تتبع إعلاني.',
                            ),
                          ),
                        ),
                        SettingsActionTile(
                          icon: Icons.gavel_rounded,
                          title: context.tr('Terms of Service', 'شروط الاستخدام'),
                          subtitle: context.tr(
                            'User rights and service agreement',
                            'حقوق المستخدم واتفاقية الخدمة',
                          ),
                          onTap: () => _openLegalDialog(
                            title: context.tr('Terms of Service', 'شروط الاستخدام'),
                            body: context.tr(
                              'SEHATI nutritional recommendations are '
                              'designed for wellness support and do not '
                              'replace licensed medical care.',
                              'التوصيات الغذائية في SEHATI مصممة لدعم العافية العامة '
                              'ولا تغني عن الاستشارة الطبية المتخصصة.',
                            ),
                          ),
                        ),
                        SettingsActionTile(
                          icon: Icons.tune_rounded,
                          title: context.tr('Manage Consent & AI Data', 'إدارة الموافقات وبيانات AI'),
                          subtitle: context.tr(
                            'Control training & vision log access',
                            'التحكم في سجلات الصور والتحليل',
                          ),
                          onTap: _openConsentSheet,
                        ),
                        SettingsActionTile(
                          icon: Icons.download_rounded,
                          title: context.tr('Export Nutrition Records', 'تصدير السجلات الغذائية'),
                          subtitle: context.tr(
                            'Clinical summary for doctor visit',
                            'ملخص جاهز لزيارة الطبيب أو المختص',
                          ),
                          badgeText: 'PDF & CSV',
                          badgeBackground: AppColors.primary.withValues(
                            alpha: 0.1,
                          ),
                          badgeTextColor: AppColors.primary,
                          onTap: () => HealthExportSheet.show(context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space16),

                  // 6. SUPPORT & COMMUNITY
                  SettingsSectionHeader(
                    title: context.tr('Support & Community', 'الدعم والمساعدة'),
                    badgeText: 'v2.4.1 (Build 380)',
                  ),
                  SehatiCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: <Widget>[
                        SettingsActionTile(
                          icon: Icons.help_center_outlined,
                          title: context.tr('Help Center & FAQs', 'مركز المساعدة والأسئلة الشائعة'),
                          subtitle: context.tr(
                            'Guides for food scanning and macros',
                            'شروحات تصوير الوجبات وحساب الماكروز',
                          ),
                          onTap: _openHelpCenterSheet,
                        ),
                        SettingsActionTile(
                          icon: Icons.support_agent_rounded,
                          iconBackground: AppColors.primary.withValues(
                            alpha: 0.1,
                          ),
                          iconColor: AppColors.primary,
                          title: context.tr('Nutritionist Support Desk', 'فريق دعم التغذية'),
                          subtitle: context.tr(
                            'Direct 1-on-1 certified dietitian',
                            'تواصل مباشر مع أخصائي تغذية',
                          ),
                          badgeText: context.tr('Avg ~10m', 'حوالي ١٠ د'),
                          badgeBackground: AppColors.secondaryContainer,
                          badgeTextColor: AppColors.secondary,
                          onTap: () => showProfileToast(
                            context,
                            context.tr(
                              'Connecting to SEHATI Clinical Desk',
                              'جاري الاتصال بفريق دعم SEHATI',
                            ),
                          ),
                        ),
                        SettingsActionTile(
                          icon: Icons.rate_review_outlined,
                          title: context.tr('Send Feedback & Feature Request', 'إرسال ملاحظات أو اقتراحات'),
                          subtitle: context.tr(
                            'Help improve food AI detection',
                            'ساعدنا في تحسين دقة التعرف على الطعام',
                          ),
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
        return DisposablesScope(
          disposables: <ChangeNotifier>[nameCtrl, emailCtrl, infoCtrl],
          child: SettingsSheetContainer(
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
                        onPressed: () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final String nextName = nameCtrl.text.trim();
                          final String nextEmail = emailCtrl.text.trim();
                          final String nextInfo = infoCtrl.text.trim();
                          setState(() {
                            _user = _user.copyWith(
                              fullName: nextName,
                              email: nextEmail,
                              personalSummary: nextInfo,
                            );
                          });
                          Navigator.of(sheetContext).pop();
                          if (SupabaseService.isInitialized &&
                              AuthRepository.currentUser != null) {
                            try {
                              await UserProfileRepository.updateIdentity(
                                fullName: nextName,
                                email: nextEmail,
                              );
                              if (!mounted) return;
                              showProfileToast(
                                context,
                                context.tr(
                                  'Personal profile saved successfully',
                                  'تم حفظ الملف الشخصي بنجاح',
                                ),
                              );
                            } catch (err) {
                              if (!mounted) return;
                              showProfileToast(
                                context,
                                AuthRepository.friendlyErrorMessage(err),
                                isError: true,
                              );
                            }
                          } else {
                            showProfileToast(
                              context,
                              context.tr(
                                'Personal profile updated',
                                'تم تحديث الملف الشخصي',
                              ),
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          ),
        );
      },
    );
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
        return DisposablesScope(
          disposables: <ChangeNotifier>[dietaryCtrl, targetCtrl],
          child: SettingsSheetContainer(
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
          ),
        );
      },
    );
  }

  Future<void> _openSecuritySheet() async {
    final String? email = AuthRepository.currentUser?.email;
    bool sendingReset = false;
    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext innerContext, StateSetter setSheetState) {
            return SettingsSheetContainer(
              title: innerContext.tr('Password & Security', 'كلمة المرور والأمان'),
              subtitle: innerContext.tr(
                'Manage your Supabase Auth credentials',
                'إدارة بيانات تسجيل الدخول وإعادة تعيين كلمة المرور',
              ),
              leadingIcon: Icons.security_rounded,
              leadingBackground: AppColors.accentAIContainer,
              leadingColor: AppColors.accentAI,
              child: Column(
                children: <Widget>[
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.verified_user_rounded,
                      color: AppColors.primary,
                    ),
                    title: Text(
                      innerContext.tr('Active Auth Session', 'جلسة دخول موثقة'),
                      style: AppTextStyles.titleSmall,
                    ),
                    subtitle: Text(
                      email ?? innerContext.tr('Signed in via Supabase', 'مسجل الدخول عبر Supabase'),
                      style: AppTextStyles.bodySmall,
                    ),
                    trailing: const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space12),
                  CustomButton(
                    text: sendingReset
                        ? innerContext.tr('Sending Reset Link...', 'جاري إرسال الرابط...')
                        : innerContext.tr('Send Password Reset Email', 'إرسال رابط تغيير كلمة المرور'),
                    isLoading: sendingReset,
                    onPressed: (sendingReset || email == null || email.isEmpty)
                        ? null
                        : () async {
                            setSheetState(() => sendingReset = true);
                            try {
                              await AuthRepository.sendPasswordReset(email);
                              if (!sheetContext.mounted || !mounted) return;
                              Navigator.of(sheetContext).pop();
                              showProfileToast(
                                context,
                                context.tr(
                                  'Password reset link sent to $email',
                                  'تم إرسال رابط تغيير كلمة المرور إلى $email',
                                ),
                              );
                            } catch (error) {
                              setSheetState(() => sendingReset = false);
                              if (!mounted) return;
                              showProfileToast(
                                context,
                                context.tr(
                                  'Failed to send reset email: $error',
                                  'تعذر إرسال رابط التغيير: $error',
                                ),
                              );
                            }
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

  String _localizedAppearanceLabel(BuildContext context, String label) {
    if (!context.isArabic) return label;
    if (label == 'Dark Mode') return 'الوضع الداكن';
    if (label == 'System Theme') return 'تلقائي النظام';
    return 'الوضع الفاتح';
  }

  Future<void> _openAppearanceSheet() async {
    final String currentAppearance = AppThemeController.currentAppearanceLabel;
    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        final ColorScheme colors = Theme.of(sheetContext).colorScheme;
        return SettingsSheetContainer(
          title: context.tr('Choose Theme', 'اختر المظهر'),
          child: Row(
            children: ProfileMockData.appearanceOptions.map((
              PreferenceSheetOption option,
            ) {
              final bool isSelected = option.label == currentAppearance;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: InkWell(
                    onTap: () {
                      AppThemeController.setAppearanceLabel(option.label);
                      setState(() {});
                      Navigator.of(sheetContext).pop();
                      showProfileToast(
                        context,
                        context.tr(
                          'Updated to ${option.label}',
                          'تم التغيير إلى ${_localizedAppearanceLabel(context, option.label)}',
                        ),
                      );
                    },
                    borderRadius: AppRadius.cardBorderRadius,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.space16,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary.withValues(alpha: 0.14)
                            : colors.surfaceContainerHighest,
                        borderRadius: AppRadius.cardBorderRadius,
                      ),
                      child: Column(
                        children: <Widget>[
                          Icon(
                            option.icon ?? Icons.light_mode_rounded,
                            size: 28,
                            color: isSelected
                                ? AppColors.primary
                                : colors.onSurface,
                          ),
                          const SizedBox(height: AppSpacing.space8),
                          Text(
                            _localizedAppearanceLabel(context, option.label),
                            style: AppTextStyles.labelChip.copyWith(
                              color: isSelected
                                  ? AppColors.primary
                                  : colors.onSurface,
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
    bool isSubmitting = false;
    String? inlineError;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return DisposablesScope(
          disposables: <ChangeNotifier>[feedbackCtrl],
          child: StatefulBuilder(
            builder: (BuildContext innerContext, StateSetter setSheetState) {
              return SettingsSheetContainer(
                title: innerContext.tr('Send Feedback', 'إرسال ملاحظات'),
                subtitle: innerContext.tr(
                  'Help improve SEHATI food AI detection',
                  'ساعدنا في تحسين دقة التعرف على الطعام',
                ),
                leadingIcon: Icons.rate_review_outlined,
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      CustomTextField(
                        label: innerContext.tr(
                          'Your Feedback or Suggestion',
                          'ملاحظتك أو اقتراحك',
                        ),
                        hintText: innerContext.tr(
                          'Tell us what feature or dish detection to add...',
                          'اكتب لنا أي ميزة أو أكلة تقترح إضافتها أو تحسينها...',
                        ),
                        controller: feedbackCtrl,
                        maxLines: 4,
                        minLines: 3,
                        validator: (String? value) {
                          if (value == null || value.trim().length < 5) {
                            return innerContext.tr(
                              'Please enter at least 5 characters',
                              'يرجى كتابة 5 أحرف على الأقل',
                            );
                          }
                          return null;
                        },
                      ),
                      if (inlineError != null) ...<Widget>[
                        const SizedBox(height: AppSpacing.space12),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.errorContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            inlineError!,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.error,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.space16),
                      CustomButton(
                        text: isSubmitting
                            ? innerContext.tr('Submitting...', 'جاري الإرسال...')
                            : innerContext.tr('Submit Feedback', 'إرسال الملاحظة'),
                        isLoading: isSubmitting,
                        onPressed: isSubmitting
                            ? null
                            : () async {
                                if (!(formKey.currentState?.validate() ?? false)) {
                                  return;
                                }
                                final client = SupabaseService.clientOrNull;
                                final user = client?.auth.currentUser;
                                if (client == null || user == null) {
                                  setSheetState(() {
                                    inlineError = innerContext.tr(
                                      'Please sign in first to submit feedback.',
                                      'يرجى تسجيل الدخول أولاً لإرسال الملاحظة.',
                                    );
                                  });
                                  return;
                                }
                                setSheetState(() {
                                  isSubmitting = true;
                                  inlineError = null;
                                });
                                try {
                                  final String text = feedbackCtrl.text.trim();
                                  try {
                                    await client.from('user_reports').insert(<String, dynamic>{
                                      'reporter_user_id': user.id,
                                      'report_type': 'ai_food_inaccuracy',
                                      'severity': 'low',
                                      'target_entity': 'app_feedback',
                                      'description': text,
                                      'status': 'pending',
                                    });
                                  } catch (firstErr) {
                                    final String msg = firstErr.toString().toLowerCase();
                                    if (msg.contains('check constraint') || msg.contains('23514')) {
                                      await client.from('user_reports').insert(<String, dynamic>{
                                        'reporter_user_id': user.id,
                                        'report_type': 'food_inaccuracy',
                                        'severity': 'medium',
                                        'target_entity': 'food_products',
                                        'description': '[App Feedback] $text',
                                        'status': 'pending',
                                      });
                                    } else {
                                      rethrow;
                                    }
                                  }
                                  if (!sheetContext.mounted || !mounted) return;
                                  Navigator.of(sheetContext).pop();
                                  showProfileToast(
                                    context,
                                    context.tr(
                                      'Thank you! Your feedback was sent to the admin team.',
                                      'شكراً لك! تم إرسال ملاحظتك لفريق الإدارة بنجاح.',
                                    ),
                                  );
                                } catch (e) {
                                  if (!sheetContext.mounted) return;
                                  setSheetState(() {
                                    isSubmitting = false;
                                    inlineError = innerContext.tr(
                                      'Failed to send feedback: $e',
                                      'تعذر إرسال الملاحظة: $e',
                                    );
                                  });
                                }
                              },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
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
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    if (widget.onAccountDeleted != null) {
                      widget.onAccountDeleted!();
                    } else {
                      await AuthRepository.deleteCurrentUserAccount();
                      if (!mounted) return;
                      Navigator.of(context).pushNamedAndRemoveUntil(
                        '/',
                        (Route<dynamic> _) => false,
                      );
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
