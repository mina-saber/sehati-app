import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../data/onboarding_mock_data.dart';
import '../widgets/onboarding_page_indicators.dart';
import '../widgets/onboarding_slide_visual.dart';

/// Screen 02: Interactive 3-Slide Onboarding Carousel.
///
/// Uses callbacks ([onGetStarted], [onSkip], and [onSignIn]) for navigation
/// wiring while managing carousel state and swipe interactions locally.
class Screen02Onboarding extends StatefulWidget {
  const Screen02Onboarding({
    super.key,
    this.onGetStarted,
    this.onSkip,
    this.onSignIn,
  });

  /// Triggered when the user completes the carousel and taps "Get Started".
  final VoidCallback? onGetStarted;

  /// Triggered when the user taps "Skip" at the top right.
  final VoidCallback? onSkip;

  /// Triggered when the user taps "Sign In" at the bottom.
  final VoidCallback? onSignIn;

  @override
  State<Screen02Onboarding> createState() => _Screen02OnboardingState();
}

class _Screen02OnboardingState extends State<Screen02Onboarding> {
  late final PageController _pageController;
  int _currentPage = 0;

  List<OnboardingSlideData> get _slides => OnboardingMockData.slides;
  bool get _isLastPage => _currentPage == _slides.length - 1;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _animateToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: AppConstants.mediumAnimation,
      curve: Curves.easeOutCubic,
    );
  }

  void _handleContinueOrFinish() {
    if (!_isLastPage) {
      _animateToPage(_currentPage + 1);
      return;
    }

    if (widget.onGetStarted != null) {
      widget.onGetStarted!.call();
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Navigating to Screen 04: Sign Up'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  void _handleSkip() {
    final VoidCallback? callback = widget.onSkip ?? widget.onGetStarted;
    if (callback != null) {
      callback.call();
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Skipped onboarding -> Screen 04: Sign Up'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  void _handleSignIn() {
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

  String _slideBadge(BuildContext context, OnboardingSlideData s) {
    if (!context.isArabic) return s.badgeLabel;
    return switch (s.id) {
      0 => 'تسجيل فوري بالكاميرا',
      1 => 'ملف تغذية ذكي متكيف',
      _ => 'مؤشرات متابعة دقيقة',
    };
  }

  String _slideTitle(BuildContext context, OnboardingSlideData s) {
    if (!context.isArabic) return s.title;
    return switch (s.id) {
      0 => 'افهم طعامك بذكاء',
      1 => 'تغذية مخصصة لهدفك',
      _ => 'تابع تقدمك باستمرار',
    };
  }

  String _slideDescription(BuildContext context, OnboardingSlideData s) {
    if (!context.isArabic) return s.description;
    return switch (s.id) {
      0 =>
        'التقط صورة للوجبة، وسيتعرف الذكاء الاصطناعي فوراً على المكونات والحصص والسعرات الحرارية والماكروز بدون كتابة يدوية مملة.',
      1 =>
        'وداعاً للأنظمة العشوائية. احصل على ميزانية سعرات يومية محسوبة ديناميكياً حسب معدل حرقك ونشاطك وهدفك الصحي.',
      _ =>
        'راقب تطور صحتك ووزنك من خلال رسوم واضحة للماكروز والالتزام الأسبوعي وتوقعات الوزن الذكية.',
    };
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenMargin,
          ),
          child: Column(
            children: <Widget>[
              // Top Brand & Skip Row
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.space12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: const Icon(
                            Icons.spa,
                            size: 20,
                            color: AppColors.onPrimary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.space8),
                        Text(
                          AppConstants.appName,
                          style: AppTextStyles.headlineMedium.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const LanguageToggleChip(),
                        const SizedBox(width: AppSpacing.space4),
                        TextButton(
                          onPressed: _handleSkip,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.textSecondary,
                          ),
                          child: Text(
                            context.tr('Skip', 'تخطي'),
                            style: AppTextStyles.labelButton.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Swipeable 3-Slide Carousel
              Expanded(
                child: LayoutBuilder(
                  builder: (
                    BuildContext context,
                    BoxConstraints constraints,
                  ) {
                    final double visualHeight =
                        (constraints.maxHeight * 0.52).clamp(220.0, 296.0);

                    return PageView.builder(
                      controller: _pageController,
                      itemCount: _slides.length,
                      onPageChanged: (int index) {
                        setState(() => _currentPage = index);
                      },
                      itemBuilder: (BuildContext context, int index) {
                        final OnboardingSlideData slide = _slides[index];
                        return SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            children: <Widget>[
                              OnboardingSlideVisual(
                                slide: slide,
                                height: visualHeight,
                              ),
                              const SizedBox(height: AppSpacing.space24),
                              // Feature Badge Chip
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.space12,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: slide.badgeBackgroundColor,
                                  borderRadius: AppRadius.pillBorderRadius,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Icon(
                                      slide.badgeIcon,
                                      size: 14,
                                      color: slide.badgeForegroundColor,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      _slideBadge(context, slide),
                                      style: AppTextStyles.labelChip.copyWith(
                                        color: slide.badgeForegroundColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSpacing.space12),
                              Text(
                                _slideTitle(context, slide),
                                textAlign: TextAlign.center,
                                style: AppTextStyles.displayMedium.copyWith(
                                  color: colors.onSurface,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.space8),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.space4,
                                ),
                                child: Text(
                                  _slideDescription(context, slide),
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: colors.onSurfaceVariant,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              // Page Indicators
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.space16,
                ),
                child: OnboardingPageIndicators(
                  totalPages: _slides.length,
                  currentPage: _currentPage,
                  onDotTapped: _animateToPage,
                ),
              ),
              // Action CTA & Sign In Link
              CustomButton(
                text: _isLastPage
                    ? context.tr('Get Started', 'ابدأ الآن')
                    : context.tr('Continue', 'متابعة'),
                trailingIcon: Icon(
                  _isLastPage
                      ? Icons.rocket_launch_rounded
                      : Icons.arrow_forward_rounded,
                ),
                onPressed: _handleContinueOrFinish,
              ),
              const SizedBox(height: AppSpacing.space8),
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.space12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      context.tr('Already have an account?', 'لديك حساب بالفعل؟'),
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    TextButton(
                      onPressed: _handleSignIn,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space8,
                          vertical: AppSpacing.space4,
                        ),
                      ),
                      child: Text(
                        'Sign In',
                        style: AppTextStyles.labelButton.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
