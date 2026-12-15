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
    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return SettingsSheetContainer(
          title: 'Connected Ecosystem',
          subtitle: 'Manage local sync status with wearable health hubs',
          leadingIcon: Icons.sync_rounded,
          leadingBackground: AppColors.primaryContainer,
          leadingColor: AppColors.primaryDark,
          child: Column(
            children: <Widget>[
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.favorite_rounded,
                  color: AppColors.error,
                ),
                title: Text(
                  'Apple Health & Google Fit',
                  style: AppTextStyles.titleSmall,
                ),
                subtitle: Text(
                  _profile.ecosystemSynced
                      ? 'Syncing steps, active energy & sleep'
                      : 'Sync currently paused',
                  style: AppTextStyles.bodySmall,
                ),
                trailing: Switch(
                  value: _profile.ecosystemSynced,
                  activeThumbColor: AppColors.primary,
                  onChanged: (bool value) {
                    setState(() {
                      _profile = _profile.copyWith(ecosystemSynced: value);
                    });
                    Navigator.of(sheetContext).pop();
                    showProfileToast(
                      context,
                      value
                          ? 'Health ecosystem sync active'
                          : 'Health ecosystem sync paused',
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.space12),
              CustomButton(
                text: 'Sync Now',
                onPressed: () {
                  setState(() {
                    _profile = _profile.copyWith(ecosystemSynced: true);
                  });
                  Navigator.of(sheetContext).pop();
                  showProfileToast(
                    context,
                    'Synced with Apple Health & Google Fit',
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openPrivacyVaultDialog() async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Data Privacy & Vault'),
          content: const Text(
            'Your biometric metrics, calorie targets, and meal logs are '
            'protected using 256-bit AES encryption inside your SEHATI '
            'private health vault.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Done'),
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
          title: 'Sign Out of SEHATI?',
          subtitle: 'Your daily macro targets and logs remain saved locally.',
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
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete Biometric Data?'),
          content: const Text(
            'Are you sure you want to permanently request deletion of all '
            'biometric records and nutrition history?',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                showProfileToast(
                  context,
                  'Account deletion request initiated.',
                );
              },
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: const Text('Delete'),
            ),
          ],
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
