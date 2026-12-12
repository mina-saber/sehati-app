import 'package:flutter/material.dart';

/// Asset paths belonging exclusively to the `profile` feature.
abstract final class ProfileAssets {
  static const String profileAvatar = 'assets/images/profile/profile_avatar.jpg';
  static const String settingsAvatar =
      'assets/images/profile/settings_avatar.jpg';
}

/// Measurement unit system supported in SEHATI profile & settings.
enum MeasurementUnitSystem { metric, imperial }

/// Daily macronutrient target cell shown in the Biological Blueprint grid.
class MacroAllowanceItem {
  const MacroAllowanceItem({
    required this.label,
    required this.value,
    required this.unitOrShare,
    required this.labelColor,
  });

  final String label;
  final String value;
  final String unitOrShare;
  final Color labelColor;
}

/// Model representing the user's profile & biological blueprint (Screen 22).
class ProfileOverviewData {
  const ProfileOverviewData({
    required this.fullName,
    required this.email,
    required this.membershipBadge,
    required this.streakDays,
    required this.avatarAssetPath,
    this.avatarUrl,
    required this.primaryObjective,
    required this.progressPercent,
    required this.currentWeightKg,
    required this.targetWeightKg,
    required this.dailyCalories,
    required this.proteinGrams,
    required this.proteinPercent,
    required this.carbsGrams,
    required this.carbsPercent,
    required this.fatsGrams,
    required this.fatsPercent,
    required this.ageYears,
    required this.heightCm,
    required this.activityTier,
    required this.dietaryTags,
    required this.allergenTags,
    required this.unitSystem,
    required this.connectedEcosystem,
    required this.ecosystemSynced,
    required this.privacyLevel,
    required this.appVersionLabel,
  });

  final String fullName;
  final String email;
  final String membershipBadge;
  final int streakDays;
  final String avatarAssetPath;
  final String? avatarUrl;
  final String primaryObjective;
  final int progressPercent;
  final double currentWeightKg;
  final double targetWeightKg;
  final int dailyCalories;
  final int proteinGrams;
  final int proteinPercent;
  final int carbsGrams;
  final int carbsPercent;
  final int fatsGrams;
  final int fatsPercent;
  final int ageYears;
  final int heightCm;
  final String activityTier;
  final List<String> dietaryTags;
  final List<String> allergenTags;
  final MeasurementUnitSystem unitSystem;
  final String connectedEcosystem;
  final bool ecosystemSynced;
  final String privacyLevel;
  final String appVersionLabel;

  ProfileOverviewData copyWith({
    String? fullName,
    String? email,
    String? membershipBadge,
    int? streakDays,
    String? avatarAssetPath,
    String? avatarUrl,
    String? primaryObjective,
    int? progressPercent,
    double? currentWeightKg,
    double? targetWeightKg,
    int? dailyCalories,
    int? proteinGrams,
    int? proteinPercent,
    int? carbsGrams,
    int? carbsPercent,
    int? fatsGrams,
    int? fatsPercent,
    int? ageYears,
    int? heightCm,
    String? activityTier,
    List<String>? dietaryTags,
    List<String>? allergenTags,
    MeasurementUnitSystem? unitSystem,
    String? connectedEcosystem,
    bool? ecosystemSynced,
    String? privacyLevel,
    String? appVersionLabel,
  }) {
    return ProfileOverviewData(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      membershipBadge: membershipBadge ?? this.membershipBadge,
      streakDays: streakDays ?? this.streakDays,
      avatarAssetPath: avatarAssetPath ?? this.avatarAssetPath,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      primaryObjective: primaryObjective ?? this.primaryObjective,
      progressPercent: progressPercent ?? this.progressPercent,
      currentWeightKg: currentWeightKg ?? this.currentWeightKg,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      dailyCalories: dailyCalories ?? this.dailyCalories,
      proteinGrams: proteinGrams ?? this.proteinGrams,
      proteinPercent: proteinPercent ?? this.proteinPercent,
      carbsGrams: carbsGrams ?? this.carbsGrams,
      carbsPercent: carbsPercent ?? this.carbsPercent,
      fatsGrams: fatsGrams ?? this.fatsGrams,
      fatsPercent: fatsPercent ?? this.fatsPercent,
      ageYears: ageYears ?? this.ageYears,
      heightCm: heightCm ?? this.heightCm,
      activityTier: activityTier ?? this.activityTier,
      dietaryTags: dietaryTags ?? this.dietaryTags,
      allergenTags: allergenTags ?? this.allergenTags,
      unitSystem: unitSystem ?? this.unitSystem,
      connectedEcosystem: connectedEcosystem ?? this.connectedEcosystem,
      ecosystemSynced: ecosystemSynced ?? this.ecosystemSynced,
      privacyLevel: privacyLevel ?? this.privacyLevel,
      appVersionLabel: appVersionLabel ?? this.appVersionLabel,
    );
  }
}

/// Interactive notification toggle item displayed in Screen 23 Settings.
class NotificationToggleItem {
  const NotificationToggleItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.enabled,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final bool enabled;

  NotificationToggleItem copyWith({bool? enabled}) {
    return NotificationToggleItem(
      id: id,
      title: title,
      subtitle: subtitle,
      icon: icon,
      iconBackground: iconBackground,
      iconColor: iconColor,
      enabled: enabled ?? this.enabled,
    );
  }
}

/// Selectable option for bottom-sheet preference pickers in Screen 23.
class PreferenceSheetOption {
  const PreferenceSheetOption({
    required this.label,
    required this.title,
    this.subtitle,
    this.icon,
  });

  final String label;
  final String title;
  final String? subtitle;
  final IconData? icon;
}

/// Account profile summary shown at the top of Screen 23 Settings.
class SettingsUserProfile {
  const SettingsUserProfile({
    required this.fullName,
    required this.email,
    required this.memberId,
    required this.tierBadge,
    required this.personalSummary,
    required this.dietarySummary,
    required this.targetWeightLabel,
    required this.securityBadge,
    required this.avatarAssetPath,
    this.avatarUrl,
  });

  final String fullName;
  final String email;
  final String memberId;
  final String tierBadge;
  final String personalSummary;
  final String dietarySummary;
  final String targetWeightLabel;
  final String securityBadge;
  final String avatarAssetPath;
  final String? avatarUrl;

  SettingsUserProfile copyWith({
    String? fullName,
    String? email,
    String? personalSummary,
    String? dietarySummary,
    String? targetWeightLabel,
    String? avatarUrl,
  }) {
    return SettingsUserProfile(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      memberId: memberId,
      tierBadge: tierBadge,
      personalSummary: personalSummary ?? this.personalSummary,
      dietarySummary: dietarySummary ?? this.dietarySummary,
      targetWeightLabel: targetWeightLabel ?? this.targetWeightLabel,
      securityBadge: securityBadge,
      avatarAssetPath: avatarAssetPath,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}

/// Centralized local mock data for Screen 22 and Screen 23.
abstract final class ProfileMockData {
  static const ProfileOverviewData initialProfileOverview = ProfileOverviewData(
    fullName: 'Sarah Jenkins',
    email: 'sarah.wellness@sehati.app',
    membershipBadge: 'SEHATI Pro Member',
    streakDays: 12,
    avatarAssetPath: ProfileAssets.profileAvatar,
    primaryObjective: 'Sustainable Weight Loss',
    progressPercent: 42,
    currentWeightKg: 64.5,
    targetWeightKg: 58.0,
    dailyCalories: 1750,
    proteinGrams: 110,
    proteinPercent: 25,
    carbsGrams: 195,
    carbsPercent: 45,
    fatsGrams: 58,
    fatsPercent: 30,
    ageYears: 28,
    heightCm: 168,
    activityTier: 'Light (1.38x TDEE)',
    dietaryTags: <String>['Balanced', 'Gluten-Free'],
    allergenTags: <String>['Nut Exclusion'],
    unitSystem: MeasurementUnitSystem.metric,
    connectedEcosystem: 'Apple Health & Google Fit',
    ecosystemSynced: true,
    privacyLevel: '256-bit AES Biometric Encrypted',
    appVersionLabel: 'SEHATI Core Engine v3.4.1 (Build 2024.11)',
  );

  static const List<String> activityTierOptions = <String>[
    'Sedentary (1.2x TDEE)',
    'Light (1.38x TDEE)',
    'Moderate (1.55x TDEE)',
    'Active (1.72x TDEE)',
  ];

  static const List<String> objectiveOptions = <String>[
    'Sustainable Weight Loss',
    'Lean Muscle Maintenance',
    'Metabolic Recomposition',
    'Balanced Wellness',
  ];

  static const SettingsUserProfile initialSettingsUser = SettingsUserProfile(
    fullName: 'Sarah Al-Mansoor',
    email: 'sarah.mansoor@example.com',
    memberId: '#SH-88421',
    tierBadge: 'SEHATI Pro • AI Active',
    personalSummary: 'Age 32 • Female • 168 cm • 63.4 kg',
    dietarySummary: 'Weight Loss • Halal • Keto-friendly',
    targetWeightLabel: '60.0 kg Target',
    securityBadge: 'Face ID',
    avatarAssetPath: ProfileAssets.settingsAvatar,
  );

  static List<NotificationToggleItem> initialNotificationToggles() {
    return const <NotificationToggleItem>[
      NotificationToggleItem(
        id: 'meal_reminders',
        title: 'Meal Log Reminders',
        subtitle: 'Breakfast 8:00 AM • Lunch 1:00 PM • Dinner 7:30 PM',
        icon: Icons.schedule_rounded,
        iconBackground: Color(0x1A059669),
        iconColor: Color(0xFF059669),
        enabled: true,
      ),
      NotificationToggleItem(
        id: 'hydration_nudges',
        title: 'Hydration Nudges',
        subtitle: 'Hourly 250ml prompt (Target: 2,500ml)',
        icon: Icons.water_drop_rounded,
        iconBackground: Color(0xFFCCFBF1),
        iconColor: Color(0xFF0D9488),
        enabled: true,
      ),
      NotificationToggleItem(
        id: 'daily_summary',
        title: 'Daily Nutrition Summary',
        subtitle: 'Evening metabolic review at 9:00 PM',
        icon: Icons.insights_rounded,
        iconBackground: Color(0xFFEEF2FF),
        iconColor: Color(0xFF6366F1),
        enabled: true,
      ),
      NotificationToggleItem(
        id: 'goal_milestones',
        title: 'Goal Milestones',
        subtitle: 'Weekly weight trend & streak achievements',
        icon: Icons.emoji_events_rounded,
        iconBackground: Color(0x1A059669),
        iconColor: Color(0xFF059669),
        enabled: true,
      ),
      NotificationToggleItem(
        id: 'ai_coach_alerts',
        title: 'AI Coach Proactive Alerts',
        subtitle: 'Real-time macro balance & swap advice',
        icon: Icons.psychology_rounded,
        iconBackground: Color(0xFFEEF2FF),
        iconColor: Color(0xFF6366F1),
        enabled: true,
      ),
    ];
  }

  static const List<PreferenceSheetOption> languageOptions =
      <PreferenceSheetOption>[
    PreferenceSheetOption(
      label: 'English (US)',
      title: 'English (US)',
      subtitle: 'Default system language',
    ),
    PreferenceSheetOption(
      label: 'العربية (Arabic)',
      title: 'العربية (Arabic)',
      subtitle: 'الواجهة بالكامل مع الاتجاه من اليمين لليسار',
    ),
    PreferenceSheetOption(
      label: 'Français',
      title: 'Français',
      subtitle: 'French localization',
    ),
  ];

  static const List<PreferenceSheetOption> appearanceOptions =
      <PreferenceSheetOption>[
    PreferenceSheetOption(
      label: 'Light Mode',
      title: 'Light',
      icon: Icons.light_mode_rounded,
    ),
    PreferenceSheetOption(
      label: 'Dark Mode',
      title: 'Dark',
      icon: Icons.dark_mode_rounded,
    ),
    PreferenceSheetOption(
      label: 'System Default',
      title: 'System',
      icon: Icons.settings_brightness_rounded,
    ),
  ];

  static const List<PreferenceSheetOption> unitOptions =
      <PreferenceSheetOption>[
    PreferenceSheetOption(
      label: 'Metric (kg, cm, kcal)',
      title: 'Metric System',
      subtitle: 'Kilograms (kg), Centimeters (cm), Milliliters (ml), kcal',
    ),
    PreferenceSheetOption(
      label: 'Imperial (lbs, in, fl oz)',
      title: 'Imperial System',
      subtitle: 'Pounds (lbs), Feet & Inches (ft/in), Fluid Ounces (oz)',
    ),
  ];

  static const List<PreferenceSheetOption> weekDayOptions =
      <PreferenceSheetOption>[
    PreferenceSheetOption(
      label: 'Saturday (MENA)',
      title: 'Saturday (MENA Standard)',
    ),
    PreferenceSheetOption(
      label: 'Sunday (US / Standard)',
      title: 'Sunday',
    ),
    PreferenceSheetOption(
      label: 'Monday (ISO / EU)',
      title: 'Monday',
    ),
  ];
}
