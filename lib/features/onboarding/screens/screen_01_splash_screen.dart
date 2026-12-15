import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/supabase/supabase_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/repositories/auth_repository.dart';
import '../data/onboarding_mock_data.dart';
import '../widgets/splash_glowing_icon.dart';
import '../widgets/splash_status_capsules.dart';

/// Screen 01: Branded Splash & AI Core Initialization Screen.
///
/// Uses callbacks ([onGetStarted], [onSignIn], and [onAuthenticatedSession])
/// for navigation integration without coupling directly to centralized routes.
class Screen01SplashScreen extends StatefulWidget {
  const Screen01SplashScreen({
    super.key,
    this.onGetStarted,
    this.onSignIn,
    this.onAuthenticatedSession,
  });

  /// Triggered when the user taps "Get Started • Enter SEHATI".
  final VoidCallback? onGetStarted;

  /// Triggered when the user taps "Sign In".
  final VoidCallback? onSignIn;

  /// Triggered when an existing Supabase session is detected on launch.
  /// The boolean indicates whether onboarding setup (`user_goals`) is complete.
  final ValueChanged<bool>? onAuthenticatedSession;

  @override
  State<Screen01SplashScreen> createState() => _Screen01SplashScreenState();
}

class _Screen01SplashScreenState extends State<Screen01SplashScreen> {
  Timer? _calibrationTimer;
  int _stepIndex = 0;
  String? _actionStatusOverride;
  bool _isLaunching = false;

  @override
  void initState() {
    super.initState();
    _calibrationTimer = Timer.periodic(
      const Duration(milliseconds: 2200),
      (_) {
        if (!mounted) return;
        setState(() {
          _stepIndex =
              (_stepIndex + 1) % OnboardingMockData.splashInitSteps.length;
        });
      },
    );
    _checkExistingSession();
  }

  Future<void> _checkExistingSession() async {
    if (!SupabaseService.isInitialized ||
        AuthRepository.currentSession == null ||
        widget.onAuthenticatedSession == null) {
      return;
    }

    if (mounted) {
      setState(() {
        _isLaunching = true;
        _actionStatusOverride = 'Restoring your SEHATI session...';
      });
    }

    final bool setupDone = await AuthRepository.hasCompletedSetup();
    if (!mounted) return;
    widget.onAuthenticatedSession!(setupDone);
  }

  @override
  void dispose() {
    _calibrationTimer?.cancel();
    super.dispose();
  }

  void _cycleCalibrationStep() {
    setState(() {
      _stepIndex =
          (_stepIndex + 1) % OnboardingMockData.splashInitSteps.length;
    });
  }

  void _handleGetStarted() {
    setState(() {
      _isLaunching = true;
      _actionStatusOverride = 'Launching Personalized Onboarding...';
    });
    if (widget.onGetStarted != null) {
      widget.onGetStarted!.call();
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Navigating to Screen 02: Onboarding'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  void _handleSignIn() {
    setState(() {
      _isLaunching = false;
      _actionStatusOverride = 'Switching to Member Sign In...';
    });
    if (widget.onSignIn != null) {
      widget.onSignIn!.call();
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Navigating to Screen 03: Sign In'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final SplashInitStep currentStep =
        OnboardingMockData.splashInitSteps[_stepIndex];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenMargin,
            AppSpacing.space8,
            AppSpacing.screenMargin,
            AppSpacing.space20,
          ),
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              boxShadow: AppShadows.level2,
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  Color(0xFF006948),
                  Color(0xFF00855D),
                  Color(0xFF70BAAB),
                  Color(0xFFDAE2FD),
                ],
                stops: <double>[0.0, 0.36, 0.74, 1.0],
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: Stack(
                children: <Widget>[
                  // Ambient bio-vitality aura rings
                  const Positioned(
                    top: -90,
                    right: -85,
                    child: _AmbientAuraCircle(
                      size: 280,
                      color: Color(0x3386F2E4),
                    ),
                  ),
                  const Positioned(
                    top: 190,
                    left: -80,
                    child: _AmbientAuraCircle(
                      size: 220,
                      color: Color(0x266063EE),
                    ),
                  ),
                  const Positioned(
                    bottom: -75,
                    right: -20,
                    child: _AmbientAuraCircle(
                      size: 240,
                      color: Color(0x3385F8C4),
                    ),
                  ),
                  LayoutBuilder(
                    builder: (
                      BuildContext context,
                      BoxConstraints constraints,
                    ) {
                      return SingleChildScrollView(
                        padding: const EdgeInsets.all(AppSpacing.space24),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight:
                                constraints.maxHeight - (AppSpacing.space24 * 2),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              const SplashTopStatusRow(),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.space16,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    SplashGlowingIcon(
                                      onTap: _cycleCalibrationStep,
                                    ),
                                    const SizedBox(height: AppSpacing.space16),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          OnboardingMockData.brandWordmark,
                                          style: AppTextStyles.displayLarge
                                              .copyWith(
                                            color: AppColors.onPrimary,
                                            letterSpacing: 1.8,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Container(
                                          width: 8,
                                          height: 8,
                                          margin: const EdgeInsets.only(top: 8),
                                          decoration: const BoxDecoration(
                                            color: Color(0xFF89F5E7),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.space8),
                                    const Align(
                                      alignment: AlignmentDirectional.centerEnd,
                                      child: LanguageToggleChip(),
                                    ),
                                    const SizedBox(height: AppSpacing.space8),
                                    Text(
                                      context.tr(
                                        OnboardingMockData.splashTagline,
                                        'رفيقك الذكي للتغذية وإدارة الوزن',
                                      ),
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.titleSmall.copyWith(
                                        color: const Color(0xFFF5FFF7),
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.space4 + 2),
                                    ConstrainedBox(
                                      constraints:
                                          const BoxConstraints(maxWidth: 300),
                                      child: Text(
                                        context.tr(
                                          OnboardingMockData.splashSubtitle,
                                          'تحليل الوجبات بالذكاء الاصطناعي، متابعة السعرات، وخطط مخصصة لهدفك.',
                                        ),
                                        textAlign: TextAlign.center,
                                        style: AppTextStyles.bodySmall.copyWith(
                                          color: const Color(0xFFF5FFF7)
                                              .withValues(alpha: 0.86),
                                          height: 1.45,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.space16),
                                    SplashInitializerPill(step: currentStep),
                                  ],
                                ),
                              ),
                              _SplashBottomActions(
                                statusText: _actionStatusOverride ??
                                    OnboardingMockData.syncReadyBannerText,
                                showProgressSpinner: _isLaunching,
                                showPercent: _actionStatusOverride == null,
                                onGetStarted: _handleGetStarted,
                                onSignIn: _handleSignIn,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AmbientAuraCircle extends StatelessWidget {
  const _AmbientAuraCircle({
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: <Color>[
              color,
              color.withValues(alpha: 0.0),
            ],
          ),
        ),
      ),
    );
  }
}

class _SplashBottomActions extends StatelessWidget {
  const _SplashBottomActions({
    required this.statusText,
    required this.showProgressSpinner,
    required this.showPercent,
    required this.onGetStarted,
    required this.onSignIn,
  });

  final String statusText;
  final bool showProgressSpinner;
  final bool showPercent;
  final VoidCallback onGetStarted;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // Sync Ready Banner
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space12,
            vertical: AppSpacing.space8 + 2,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Row(
            children: <Widget>[
              if (showProgressSpinner)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(Color(0xFF89F5E7)),
                  ),
                )
              else
                const Icon(
                  Icons.verified_outlined,
                  size: 18,
                  color: Color(0xFF89F5E7),
                ),
              const SizedBox(width: AppSpacing.space8),
              Expanded(
                child: Text(
                  statusText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelChip.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
              ),
              if (showPercent) ...<Widget>[
                const SizedBox(width: AppSpacing.space8),
                Text(
                  OnboardingMockData.syncReadyPercent,
                  style: AppTextStyles.tabular(
                    AppTextStyles.labelChip.copyWith(
                      color: const Color(0xFF89F5E7),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space12),
        // Primary White CTA Button
        SizedBox(
          height: AppConstants.primaryButtonHeight,
          child: ElevatedButton(
            onPressed: onGetStarted,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.surface,
              foregroundColor: const Color(0xFF006948),
              elevation: 4,
              shadowColor: const Color(0xFF0F172A).withValues(alpha: 0.20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Flexible(
                  child: Text(
                    context.tr(
                      OnboardingMockData.primaryCtaLabel,
                      'ابدأ الآن',
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelButton.copyWith(
                      color: const Color(0xFF006948),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.space8),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 20,
                  color: Color(0xFF006948),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space8),
        // Existing Member -> Sign In
        Center(
          child: TextButton(
            onPressed: onSignIn,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space12,
                vertical: AppSpacing.space4,
              ),
            ),
            child: RichText(
              text: TextSpan(
                style: AppTextStyles.labelChip.copyWith(
                  color: const Color(0xFFF5FFF7),
                  fontWeight: FontWeight.w500,
                ),
                children: <InlineSpan>[
                  TextSpan(
                    text: context.tr(
                      '${OnboardingMockData.existingMemberPrompt} ',
                      'لديك حساب بالفعل؟ ',
                    ),
                  ),
                  TextSpan(
                    text: context.tr(
                      OnboardingMockData.signInLabel,
                      'تسجيل الدخول',
                    ),
                    style: AppTextStyles.labelChip.copyWith(
                      color: AppColors.onPrimary,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline,
                      decorationColor: const Color(0xFF89F5E7),
                      decorationThickness: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space4),
        // Footer Metadata Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Flexible(
              child: Text(
                OnboardingMockData.appVersionMeta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodySmall.copyWith(
                  color: const Color(0xFFF5FFF7).withValues(alpha: 0.78),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.space8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(
                  Icons.lock_rounded,
                  size: 13,
                  color: Color(0xFF89F5E7),
                ),
                const SizedBox(width: 4),
                Text(
                  OnboardingMockData.complianceMeta,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: const Color(0xFFF5FFF7).withValues(alpha: 0.78),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
