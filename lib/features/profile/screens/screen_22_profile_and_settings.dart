import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/supabase/supabase_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/disposables_scope.dart';
import '../../../shared/repositories/auth_repository.dart';
import '../../../shared/repositories/user_profile_repository.dart';
import '../../../shared/services/phone_step_tracker_service.dart';
import '../data/profile_mock_data.dart';
import '../widgets/biological_blueprint_card.dart';
import '../widgets/health_export_sheet.dart';
import '../widgets/profile_bottom_nav.dart';
import '../widgets/profile_hero_card.dart';
import '../widgets/profile_preferences_and_actions.dart';
import '../widgets/profile_toast.dart';
import '../widgets/profile_top_bar.dart';
import '../widgets/settings_components.dart';
import 'screen_23_settings.dart';

/// Screen 22 — Profile & Biological Blueprint Overview (`profile` feature).
///
/// Built strictly with local mock data and UI-only state management.
/// Cross-feature navigation uses optional callbacks for Integration Owner wiring.
class Screen22ProfileAndSettings extends StatefulWidget {
  const Screen22ProfileAndSettings({
    super.key,
    this.showBottomNav = true,
    this.onHomeTap,
    this.onDiaryTap,
    this.onScanAiTap,
    this.onGoalsTap,
    this.onNotificationsTap,
    this.onNotificationPreferencesTap,
    this.onSignOut,
  });

  final bool showBottomNav;
  final VoidCallback? onHomeTap;
  final VoidCallback? onDiaryTap;
  final VoidCallback? onScanAiTap;
  final VoidCallback? onGoalsTap;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onNotificationPreferencesTap;
  final VoidCallback? onSignOut;

  @override
  State<Screen22ProfileAndSettings> createState() =>
      _Screen22ProfileAndSettingsState();
}

class _Screen22ProfileAndSettingsState
    extends State<Screen22ProfileAndSettings> {
  final ImagePicker _imagePicker = ImagePicker();
  ProfileOverviewData _profile = ProfileMockData.initialProfileOverview;
  late bool _isInitialLoading;
  bool _isUploadingAvatar = false;

  @override
  void initState() {
    super.initState();
    _isInitialLoading =
        SupabaseService.isInitialized && AuthRepository.currentUser != null;
    _loadLiveProfile();
  }

  Future<void> _loadLiveProfile() async {
    if (!SupabaseService.isInitialized || AuthRepository.currentUser == null) {
      if (_isInitialLoading && mounted) {
        setState(() => _isInitialLoading = false);
      }
      return;
    }
    try {
      final ProfileOverviewData loaded =
          await UserProfileRepository.fetchProfileOverview();
      if (!mounted) return;
      setState(() {
        _profile = loaded;
        _isInitialLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isInitialLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: ProfileTopBar(
        subtitle: context.tr('Profile', 'حسابي'),
        onNotificationsTap: () {
          if (widget.onNotificationsTap != null) {
            widget.onNotificationsTap!();
          } else {
            showProfileToast(
              context,
              context.tr('Notifications', 'الإشعارات'),
            );
          }
        },
        onAvatarTap: _openAvatarPickerSheet,
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: _isInitialLoading
            ? const Center(child: CircularProgressIndicator())
            : Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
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
                  ProfileHeroCard(
                    profile: _profile,
                    onAvatarEditTap: _openAvatarPickerSheet,
                  ),
                  const SizedBox(height: AppSpacing.space24),
                  BiologicalBlueprintCard(
                    profile: _profile,
                    onEditTargetTap: _openEditBlueprintSheet,
                  ),
                  const SizedBox(height: AppSpacing.space24),
                  ProfilePreferencesCard(
                    profile: _profile,
                    onUnitSystemChanged: _handleUnitChange,
                    onEcosystemTap: _openEcosystemSheet,
                    onPrivacyVaultTap: _openPrivacyVaultDialog,
                    onNotificationPreferencesTap: _handleNotificationPrefsTap,
                  ),
                  const SizedBox(height: AppSpacing.space24),
                  ProfileAccountActionsCard(
                    appVersionLabel: _profile.appVersionLabel,
                    onExportDataTap: _openExportDataSheet,
                    onSignOutTap: _openSignOutConfirmDialog,
                    onDeleteAccountTap: _openDeleteAccountDialog,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: widget.showBottomNav
          ? ProfileBottomNavBar(
              fourthTabLabel: 'Goals',
              fourthTabIcon: Icons.insights_rounded,
              scanAiIcon: Icons.photo_camera_rounded,
              onHomeTap: widget.onHomeTap ??
                  () => showProfileToast(context, 'Navigating to Home Dashboard'),
              onDiaryTap: widget.onDiaryTap ??
                  () => showProfileToast(context, 'Navigating to Food Diary'),
              onScanAiTap: widget.onScanAiTap ??
                  () => showProfileToast(context, 'Launching AI Food Scanner'),
              onGoalsTap: widget.onGoalsTap ??
                  () => showProfileToast(context, 'Navigating to Goals & Analytics'),
              onProfileTap: () => showProfileToast(context, 'Already on Profile'),
            )
          : null,
    );
  }

  Future<void> _handleUnitChange(MeasurementUnitSystem nextSystem) async {
    setState(() {
      _profile = _profile.copyWith(unitSystem: nextSystem);
    });
    if (SupabaseService.isInitialized && AuthRepository.currentUser != null) {
      try {
        await UserProfileRepository.updateUnitSystem(nextSystem);
      } catch (error) {
        if (!mounted) return;
        showProfileToast(context, AuthRepository.friendlyErrorMessage(error));
        return;
      }
    }
    if (!mounted) return;
    final String msg = nextSystem == MeasurementUnitSystem.metric
        ? context.tr(
            'Units switched to Metric (kg, cm, ml)',
            'تم التبديل للنظام المتري (كجم، سم، مل)',
          )
        : context.tr(
            'Units switched to Imperial (lbs, in, oz)',
            'تم التبديل للنظام الإمبراطوري (رطل، بوصة)',
          );
    showProfileToast(context, msg);
  }

  void _handleNotificationPrefsTap() {
    if (widget.onNotificationPreferencesTap != null) {
      widget.onNotificationPreferencesTap!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Screen23Settings(
          onHomeTap: widget.onHomeTap,
          onDiaryTap: widget.onDiaryTap,
          onScanAiTap: widget.onScanAiTap,
          onAnalyticsTap: widget.onGoalsTap,
          onNotificationsTap: widget.onNotificationsTap,
          onSignOut: widget.onSignOut,
        ),
      ),
    );
  }

  Future<void> _pickAndUploadAvatar(
    ImageSource source,
    BuildContext sheetContext,
  ) async {
    if (_isUploadingAvatar) return;
    try {
      final XFile? file = await _imagePicker.pickImage(
        source: source,
        maxWidth: 800,
        imageQuality: 85,
      );
      if (file == null) return;
      final Uint8List bytes = await file.readAsBytes();
      if (bytes.isEmpty) return;

      if (sheetContext.mounted) Navigator.of(sheetContext).pop();
      if (mounted) setState(() => _isUploadingAvatar = true);

      if (SupabaseService.isInitialized && AuthRepository.currentUser != null) {
        final String newUrl =
            await UserProfileRepository.uploadAndSaveProfileAvatar(bytes);
        if (!mounted) return;
        setState(() {
          _profile = _profile.copyWith(avatarUrl: newUrl);
        });
      }
      if (!mounted) return;
      showProfileToast(
        context,
        context.tr(
          'Profile photo updated successfully!',
          'تم تحديث صورة البروفايل بنجاح!',
        ),
      );
    } catch (error) {
      if (!mounted) return;
      showProfileToast(
        context,
        AuthRepository.friendlyErrorMessage(error),
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isUploadingAvatar = false);
    }
  }

  Future<void> _openAvatarPickerSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return SettingsSheetContainer(
          title: sheetContext.tr('Update Profile Photo', 'تغيير صورة البروفايل'),
          subtitle: sheetContext.tr(
            'Upload a photo from your device or choose a preset avatar',
            'اختر صورة من جهازك أو التقط صورة جديدة أو اختر صورة جاهزة',
          ),
          leadingIcon: Icons.photo_camera_rounded,
          leadingBackground: AppColors.primaryContainer,
          leadingColor: AppColors.primaryDark,
          child: Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickAndUploadAvatar(
                        ImageSource.gallery,
                        sheetContext,
                      ),
                      icon: const Icon(Icons.photo_library_outlined, size: 18),
                      label: Text(
                        sheetContext.tr('Gallery', 'من المعرض'),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickAndUploadAvatar(
                        ImageSource.camera,
                        sheetContext,
                      ),
                      icon: const Icon(Icons.camera_alt_outlined, size: 18),
                      label: Text(
                        sheetContext.tr('Camera', 'التقاط صورة'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _AvatarPresetTile(
                      assetPath: ProfileAssets.profileAvatar,
                      label: 'Wellness Studio',
                      isSelected:
                          _profile.avatarAssetPath == ProfileAssets.profileAvatar,
                      onTap: () {
                        setState(() {
                          _profile = _profile.copyWith(
                            avatarAssetPath: ProfileAssets.profileAvatar,
                          );
                        });
                        Navigator.of(sheetContext).pop();
                        showProfileToast(
                          context,
                          context.tr(
                            'Profile photo updated successfully',
                            'تم تحديث صورة البروفايل بنجاح',
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space12),
                  Expanded(
                    child: _AvatarPresetTile(
                      assetPath: ProfileAssets.settingsAvatar,
                      label: 'Morning Light',
                      isSelected: _profile.avatarAssetPath ==
                          ProfileAssets.settingsAvatar,
                      onTap: () {
                        setState(() {
                          _profile = _profile.copyWith(
                            avatarAssetPath: ProfileAssets.settingsAvatar,
                          );
                        });
                        Navigator.of(sheetContext).pop();
                        showProfileToast(
                          context,
                          context.tr(
                            'Profile photo updated successfully',
                            'تم تحديث صورة البروفايل بنجاح',
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space16),
              CustomButton(
                text: sheetContext.tr('Close', 'إغلاق'),
                variant: CustomButtonVariant.secondary,
                onPressed: () => Navigator.of(sheetContext).pop(),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openEditBlueprintSheet() async {
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final TextEditingController currentWeightCtrl = TextEditingController(
      text: _profile.currentWeightKg.toStringAsFixed(1),
    );
    final TextEditingController targetWeightCtrl = TextEditingController(
      text: _profile.targetWeightKg.toStringAsFixed(1),
    );
    final TextEditingController caloriesCtrl = TextEditingController(
      text: _profile.dailyCalories.toString(),
    );
    final TextEditingController proteinCtrl = TextEditingController(
      text: _profile.proteinGrams.toString(),
    );
    String selectedObjective =
        ProfileMockData.objectiveOptions.contains(_profile.primaryObjective)
            ? _profile.primaryObjective
            : ProfileMockData.objectiveOptions.first;
    String selectedActivity =
        ProfileMockData.activityTierOptions.contains(_profile.activityTier)
            ? _profile.activityTier
            : ProfileMockData.activityTierOptions.first;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return DisposablesScope(
          disposables: <ChangeNotifier>[
            currentWeightCtrl,
            targetWeightCtrl,
            caloriesCtrl,
            proteinCtrl,
          ],
          child: StatefulBuilder(
            builder: (BuildContext ctx, StateSetter setSheetState) {
            return SettingsSheetContainer(
              title: 'Edit Biological Targets',
              subtitle: 'Customize your weight goal & daily macro allowances',
              leadingIcon: Icons.monitor_heart_rounded,
              leadingBackground: AppColors.primaryContainer,
              leadingColor: AppColors.primaryDark,
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      'Primary Objective',
                      style: AppTextStyles.labelButton,
                    ),
                    const SizedBox(height: AppSpacing.space8),
                    DropdownButtonFormField<String>(
                      initialValue: selectedObjective,
                      decoration: const InputDecoration(),
                      items: ProfileMockData.objectiveOptions
                          .map(
                            (String item) => DropdownMenuItem<String>(
                              value: item,
                              child: Text(item),
                            ),
                          )
                          .toList(),
                      onChanged: (String? val) {
                        if (val != null) {
                          setSheetState(() => selectedObjective = val);
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.space12),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: CustomTextField(
                            label: 'Current Weight (kg)',
                            controller: currentWeightCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            validator: (String? value) {
                              final double? parsed =
                                  double.tryParse(value?.trim() ?? '');
                              if (parsed == null || parsed < 30 || parsed > 250) {
                                return '30 - 250 kg';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: AppSpacing.space12),
                        Expanded(
                          child: CustomTextField(
                            label: 'Target Weight (kg)',
                            controller: targetWeightCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            validator: (String? value) {
                              final double? parsed =
                                  double.tryParse(value?.trim() ?? '');
                              if (parsed == null || parsed < 30 || parsed > 250) {
                                return '30 - 250 kg';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space12),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: CustomTextField(
                            label: 'Daily Calories',
                            controller: caloriesCtrl,
                            keyboardType: TextInputType.number,
                            validator: (String? value) {
                              final int? parsed =
                                  int.tryParse(value?.trim() ?? '');
                              if (parsed == null ||
                                  parsed < 1000 ||
                                  parsed > 5000) {
                                return '1000 - 5000 kcal';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: AppSpacing.space12),
                        Expanded(
                          child: CustomTextField(
                            label: 'Protein Target (g)',
                            controller: proteinCtrl,
                            keyboardType: TextInputType.number,
                            validator: (String? value) {
                              final int? parsed =
                                  int.tryParse(value?.trim() ?? '');
                              if (parsed == null || parsed < 30 || parsed > 350) {
                                return '30 - 350 g';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space12),
                    Text(
                      'Activity Tier',
                      style: AppTextStyles.labelButton,
                    ),
                    const SizedBox(height: AppSpacing.space8),
                    DropdownButtonFormField<String>(
                      initialValue: selectedActivity,
                      decoration: const InputDecoration(),
                      items: ProfileMockData.activityTierOptions
                          .map(
                            (String item) => DropdownMenuItem<String>(
                              value: item,
                              child: Text(item),
                            ),
                          )
                          .toList(),
                      onChanged: (String? val) {
                        if (val != null) {
                          setSheetState(() => selectedActivity = val);
                        }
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
                            text: 'Save Target',
                            onPressed: () async {
                              if (!(formKey.currentState?.validate() ?? false)) {
                                return;
                              }
                              final double nextCurrent = double.parse(
                                currentWeightCtrl.text.trim(),
                              );
                              final double nextTarget = double.parse(
                                targetWeightCtrl.text.trim(),
                              );
                              final int nextCalories = int.parse(
                                caloriesCtrl.text.trim(),
                              );
                              final int nextProtein = int.parse(
                                proteinCtrl.text.trim(),
                              );

                              final int proteinPct = ((nextProtein * 4 * 100) /
                                      nextCalories)
                                  .round()
                                  .clamp(10, 60);
                              final int fatsPct = _profile.fatsPercent;
                              final int carbsPct =
                                  (100 - proteinPct - fatsPct).clamp(10, 70);
                              final int nextCarbs =
                                  ((nextCalories * carbsPct / 100) / 4).round();
                              final int nextFats =
                                  ((nextCalories * fatsPct / 100) / 9).round();

                              setState(() {
                                _profile = _profile.copyWith(
                                  primaryObjective: selectedObjective,
                                  currentWeightKg: nextCurrent,
                                  targetWeightKg: nextTarget,
                                  dailyCalories: nextCalories,
                                  proteinGrams: nextProtein,
                                  proteinPercent: proteinPct,
                                  carbsGrams: nextCarbs,
                                  carbsPercent: carbsPct,
                                  fatsGrams: nextFats,
                                  activityTier: selectedActivity,
                                );
                              });
                              Navigator.of(sheetContext).pop();
                              if (SupabaseService.isInitialized &&
                                  AuthRepository.currentUser != null) {
                                try {
                                  await UserProfileRepository
                                      .updateBiologicalTargets(
                                    primaryObjective: selectedObjective,
                                    currentWeightKg: nextCurrent,
                                    targetWeightKg: nextTarget,
                                    dailyCalories: nextCalories,
                                    proteinGrams: nextProtein,
                                    carbsGrams: nextCarbs,
                                    fatsGrams: nextFats,
                                    activityTier: selectedActivity,
                                  );
                                  if (!mounted) return;
                                  showProfileToast(
                                    context,
                                    context.tr(
                                      'Biological targets updated successfully',
                                      'تم حفظ الأهداف الحيوية بنجاح',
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
                                    'Biological targets updated successfully',
                                    'تم حفظ الأهداف الحيوية بنجاح',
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
            );
          },
        ),
        );
      },
    );
  }

  Future<void> _openEcosystemSheet() async {
    PhoneStepStatus stepStatus = await PhoneStepTrackerService.getStatus();
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext innerContext, StateSetter setSheetState) {
            return SettingsSheetContainer(
              title: innerContext.tr('Phone Activity Sensor', 'حساس نشاط الهاتف'),
              subtitle: innerContext.tr(
                'Hardware step counter & activity recognition on this device',
                'عداد الخطوات المدمج في الجهاز ومزامنة النشاط البدني',
              ),
              leadingIcon: Icons.directions_walk_rounded,
              leadingBackground: AppColors.primaryContainer,
              leadingColor: AppColors.primaryDark,
              child: Column(
                children: <Widget>[
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      stepStatus.permissionGranted
                          ? Icons.sensors_rounded
                          : Icons.sensors_off_rounded,
                      color: stepStatus.permissionGranted
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                    title: Text(
                      innerContext.tr(
                        'Device Step Counter',
                        'مستشعر خطوات الهاتف',
                      ),
                      style: AppTextStyles.titleSmall,
                    ),
                    subtitle: Text(
                      stepStatus.available
                          ? (stepStatus.permissionGranted
                              ? innerContext.tr(
                                  'Today: ${stepStatus.todaySteps} steps synced',
                                  'اليوم: ${stepStatus.todaySteps} خطوة مسجلة',
                                )
                              : innerContext.tr(
                                  'Tap Sync Now to grant Activity permission',
                                  'اضغط مزامنة لمنح صلاحية تتبع النشاط',
                                ))
                          : innerContext.tr(
                              'Step sensor not available on this device',
                              'مستشعر الخطوات غير متاح على هذا الجهاز',
                            ),
                      style: AppTextStyles.bodySmall,
                    ),
                    trailing: Switch(
                      value: _profile.ecosystemSynced && stepStatus.permissionGranted,
                      activeThumbColor: AppColors.primary,
                      onChanged: (bool value) {
                        setState(() {
                          _profile = _profile.copyWith(ecosystemSynced: value);
                        });
                        Navigator.of(sheetContext).pop();
                        showProfileToast(
                          context,
                          value
                              ? context.tr(
                                  'Phone activity sensor enabled',
                                  'تم تفعيل حساس نشاط الهاتف',
                                )
                              : context.tr(
                                  'Phone activity sensor paused',
                                  'تم إيقاف حساس نشاط الهاتف مؤقتاً',
                                ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space12),
                  CustomButton(
                    text: innerContext.tr('Sync Device Steps Now', 'مزامنة خطوات الهاتف الآن'),
                    onPressed: () async {
                      final PhoneStepStatus synced =
                          await PhoneStepTrackerService.requestPermissionAndSync();
                      if (!sheetContext.mounted || !mounted) return;
                      setState(() {
                        _profile = _profile.copyWith(
                          ecosystemSynced: synced.permissionGranted,
                        );
                      });
                      setSheetState(() => stepStatus = synced);
                      Navigator.of(sheetContext).pop();
                      showProfileToast(
                        context,
                        synced.permissionGranted
                            ? context.tr(
                                'Synced ${synced.todaySteps} steps from phone sensor',
                                'تمت مزامنة ${synced.todaySteps} خطوة من الهاتف',
                              )
                            : context.tr(
                                'Enable Activity permission in system settings',
                                'يرجى تفعيل صلاحية النشاط من إعدادات الجهاز',
                              ),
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

  Future<void> _openPrivacyVaultDialog() async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(dialogContext.tr('Data Privacy & Security', 'خصوصية البيانات والأمان')),
          content: Text(
            dialogContext.tr(
              'Your account is isolated in Supabase via Row-Level Security (RLS) so only your authenticated session can read or modify your nutrition, weight, and activity records. You can export your full history anytime in PDF or CSV.',
              'بياناتك محمية في Supabase عبر سياسات أمان الصفوف (RLS) بحيث لا يطلع على سجلات تغذيتك ووزنك سوى حسابك فقط، ويمكنك تصدير بياناتك في أي وقت بصيغة PDF أو CSV.',
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _openExportDataSheet();
              },
              child: Text(dialogContext.tr('Export Data', 'تصدير البيانات')),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(dialogContext.tr('Done', 'تم')),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openExportDataSheet() => HealthExportSheet.show(context);

  Future<void> _openSignOutConfirmDialog() async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return SettingsSheetContainer(
          title: sheetContext.tr('Sign Out of SEHATI?', 'تسجيل الخروج من SEHATI؟'),
          subtitle: sheetContext.tr(
            'Your logged meals and goals remain safely saved in your SEHATI cloud account.',
            'ستبقى وجباتك وأهدافك محفوظة بأمان في حسابك السحابي.',
          ),
          leadingIcon: Icons.logout_rounded,
          leadingBackground: AppColors.surfaceVariant,
          leadingColor: AppColors.textPrimary,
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
                        'Signing out... Redirecting to Sign In',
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

  Future<void> _openDeleteAccountDialog() async {
    bool isDeleting = false;
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (BuildContext innerContext, StateSetter setDialogState) {
            return AlertDialog(
              title: Text(innerContext.tr('Delete Account & Data?', 'حذف الحساب والبيانات؟')),
              content: Text(
                innerContext.tr(
                  'This will permanently delete your SEHATI account, nutrition logs, weights, and activity records from the cloud. This action cannot be undone.',
                  'سيؤدي هذا إلى حذف حسابك وكل سجلات التغذية والوزن والنشاط نهائياً ولا يمكن التراجع عنه.',
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: isDeleting ? null : () => Navigator.of(dialogContext).pop(),
                  child: Text(innerContext.tr('Cancel', 'إلغاء')),
                ),
                TextButton(
                  onPressed: isDeleting
                      ? null
                      : () async {
                          setDialogState(() => isDeleting = true);
                          try {
                            await AuthRepository.deleteCurrentUserAccount();
                            if (!dialogContext.mounted || !mounted) return;
                            Navigator.of(dialogContext).pop();
                            Navigator.of(context).pushNamedAndRemoveUntil(
                              '/',
                              (Route<dynamic> _) => false,
                            );
                          } catch (error) {
                            setDialogState(() => isDeleting = false);
                            if (!mounted) return;
                            showProfileToast(
                              context,
                              context.tr(
                                'Could not complete deletion: $error',
                                'تعذر إتمام الحذف: $error',
                              ),
                            );
                          }
                        },
                  style: TextButton.styleFrom(foregroundColor: AppColors.error),
                  child: Text(
                    isDeleting
                        ? innerContext.tr('Deleting...', 'جاري الحذف...')
                        : innerContext.tr('Delete Permanently', 'حذف نهائياً'),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _AvatarPresetTile extends StatelessWidget {
  const _AvatarPresetTile({
    required this.assetPath,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String assetPath;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.cardBorderRadius,
      child: Container(
        padding: AppSpacing.cardPadding,
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.08)
              : AppColors.surfaceVariant,
          borderRadius: AppRadius.cardBorderRadius,
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: <Widget>[
            ClipOval(
              child: Image.asset(
                assetPath,
                width: 64,
                height: 64,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.person_rounded,
                  size: 40,
                  color: AppColors.textMuted,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.space8),
            Text(
              label,
              style: AppTextStyles.labelChip.copyWith(
                color: isSelected ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
