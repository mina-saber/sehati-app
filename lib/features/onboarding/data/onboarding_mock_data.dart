import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Represents a single calibration step displayed on the splash screen.
class SplashInitStep {
  const SplashInitStep({
    required this.message,
    required this.progress,
  });

  final String message;
  final double progress;
}

/// Represents a single bar in the onboarding weekly adherence chart.
class WeeklyAdherenceBar {
  const WeeklyAdherenceBar({
    required this.dayLabel,
    required this.heightFactor,
    this.isHighlighted = false,
  });

  final String dayLabel;
  final double heightFactor;
  final bool isHighlighted;
}

/// Data model for each slide in the onboarding carousel.
class OnboardingSlideData {
  const OnboardingSlideData({
    required this.id,
    required this.imagePath,
    required this.badgeIcon,
    required this.badgeLabel,
    required this.badgeBackgroundColor,
    required this.badgeForegroundColor,
    required this.title,
    required this.description,
  });

  final int id;
  final String imagePath;
  final IconData badgeIcon;
  final String badgeLabel;
  final Color badgeBackgroundColor;
  final Color badgeForegroundColor;
  final String title;
  final String description;
}

/// Centralized local mock data for Screen 01 (Splash) and Screen 02 (Onboarding).
abstract final class OnboardingMockData {
  // ---------------------------------------------------------------------------
  // Screen 01: Splash Screen Copy & Calibration States
  // ---------------------------------------------------------------------------
  static const String coreStatusLabel = 'NEURAL HEALTH CORE ACTIVE';
  static const String engineVersionBadge = 'v2.4';
  static const String brandWordmark = 'SEHATI';
  static const String splashTagline = 'Smart Nutrition & AI-Powered Living';
  static const String splashSubtitle =
      'Clinical bio-markers, instant vision macro tracking, and empathetic metabolic guidance.';

  static const String syncReadyBannerText =
      'Ready: Sync completed with Apple Health & Vision';
  static const String syncReadyPercent = '100%';
  static const String primaryCtaLabel = 'Get Started • Enter SEHATI';
  static const String existingMemberPrompt = 'Existing Member?';
  static const String signInLabel = 'Sign In';
  static const String appVersionMeta = 'v1.0.0 • AI Core Engine 2.4';
  static const String complianceMeta = 'HIPAA & GDPR Encrypted';

  static const List<SplashInitStep> splashInitSteps = <SplashInitStep>[
    SplashInitStep(
      message: 'Calibrating metabolic model...',
      progress: 0.25,
    ),
    SplashInitStep(
      message: 'Validating vision macro dataset...',
      progress: 0.50,
    ),
    SplashInitStep(
      message: 'Synchronizing nutrient bio-rings...',
      progress: 0.75,
    ),
    SplashInitStep(
      message: 'SEHATI Intelligence is ready',
      progress: 1.0,
    ),
  ];

  // ---------------------------------------------------------------------------
  // Screen 02: Onboarding Carousel Slides & Overlay Mock Data
  // ---------------------------------------------------------------------------
  static const List<OnboardingSlideData> slides = <OnboardingSlideData>[
    OnboardingSlideData(
      id: 0,
      imagePath: 'assets/images/onboarding/slide_1_food_recognition.jpg',
      badgeIcon: Icons.photo_camera_outlined,
      badgeLabel: 'Instant Vision Logging',
      badgeBackgroundColor: AppColors.primaryContainer,
      badgeForegroundColor: AppColors.primaryDark,
      title: 'Understand Your Food',
      description:
          'Snap a quick photo. Our clinical-grade AI instantly identifies ingredients, portions, calories, and exact macronutrient splits without tedious manual typing.',
    ),
    OnboardingSlideData(
      id: 1,
      imagePath: 'assets/images/onboarding/slide_2_personalized_nutrition.jpg',
      badgeIcon: Icons.psychology_outlined,
      badgeLabel: 'Bio-Adaptive Profiling',
      badgeBackgroundColor: AppColors.secondaryContainer,
      badgeForegroundColor: AppColors.secondary,
      title: 'Personalized Nutrition',
      description:
          'No one-size-fits-all diets. Receive precision energy budgets dynamically adjusted to your metabolic rate, lifestyle activity, and sustainable target pace.',
    ),
    OnboardingSlideData(
      id: 2,
      imagePath: 'assets/images/onboarding/slide_3_progress_tracking.jpg',
      badgeIcon: Icons.insights_outlined,
      badgeLabel: 'Empowering Metrics',
      badgeBackgroundColor: AppColors.accentAIContainer,
      badgeForegroundColor: AppColors.accentAI,
      title: 'Track Your Progress',
      description:
          'Observe genuine metabolic transformation through clear macro trends, weekly milestones, and guilt-free behavioral encouragement.',
    ),
  ];

  // Slide 1 Overlay Mock Data
  static const String slide1TopChip = 'Smart AI Scanner';
  static const String slide1DetectedMeal = 'Avocado Quinoa Bowl';
  static const String slide1DetectedStats = '450 kcal • Est. 320g';
  static const String slide1Protein = '38g';
  static const String slide1Carbs = '42g';
  static const String slide1Fats = '14g';

  // Slide 2 Overlay Mock Data
  static const String slide2TopChip = 'Metabolic Calibration';
  static const String slide2BmrBadge = 'BMR • 1,640 kcal';
  static const String slide2DeficitLabel = 'Daily Energy Deficit';
  static const String slide2TargetValue = 'Target: 1,850 kcal/day';
  static const double slide2Progress = 0.75;
  static const String slide2BasalBurn = 'Basal Burn: 1,640';
  static const String slide2Tdee = 'TDEE: 2,150 kcal';

  // Slide 3 Overlay Mock Data
  static const String slide3TopChip = '7-Day Consistency';
  static const String slide3AdherenceBadge = '94% Adherence';
  static const String slide3ChartTitle = 'Weekly Caloric Adherence';
  static const String slide3CycleDelta = '-1.4 kg this cycle';

  static const List<WeeklyAdherenceBar> weeklyAdherenceBars =
      <WeeklyAdherenceBar>[
    WeeklyAdherenceBar(dayLabel: 'M', heightFactor: 0.65),
    WeeklyAdherenceBar(dayLabel: 'T', heightFactor: 0.82),
    WeeklyAdherenceBar(dayLabel: 'W', heightFactor: 0.56),
    WeeklyAdherenceBar(dayLabel: 'T', heightFactor: 0.90),
    WeeklyAdherenceBar(dayLabel: 'F', heightFactor: 1.00, isHighlighted: true),
    WeeklyAdherenceBar(dayLabel: 'S', heightFactor: 0.74),
    WeeklyAdherenceBar(dayLabel: 'S', heightFactor: 0.82),
  ];
}
