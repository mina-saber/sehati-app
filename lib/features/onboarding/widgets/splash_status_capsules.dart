import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/onboarding_mock_data.dart';

/// Top status bar inside the Splash hero container showing core status & version.
class SplashTopStatusRow extends StatefulWidget {
  const SplashTopStatusRow({super.key});

  @override
  State<SplashTopStatusRow> createState() => _SplashTopStatusRowState();
}

class _SplashTopStatusRowState extends State<SplashTopStatusRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _dotController;

  @override
  void initState() {
    super.initState();
    _dotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _dotController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space12,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: AppRadius.pillBorderRadius,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SizedBox(
                  width: 10,
                  height: 10,
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      AnimatedBuilder(
                        animation: _dotController,
                        builder: (BuildContext context, Widget? child) {
                          final double scale = 1.0 + _dotController.value * 0.9;
                          final double alpha =
                              (1.0 - _dotController.value).clamp(0.0, 1.0);
                          return Transform.scale(
                            scale: scale,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: const Color(0xFF89F5E7)
                                    .withValues(alpha: alpha * 0.7),
                                shape: BoxShape.circle,
                              ),
                            ),
                          );
                        },
                      ),
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: Color(0xFF89F5E7),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.space8),
                Flexible(
                  child: Text(
                    OnboardingMockData.coreStatusLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: const Color(0xFFF5FFF7),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.7,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.space8),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space8 + 2,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: AppRadius.pillBorderRadius,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.auto_awesome,
                size: 15,
                color: Color(0xFFE1E0FF),
              ),
              const SizedBox(width: 4),
              Text(
                OnboardingMockData.engineVersionBadge,
                style: AppTextStyles.labelChip.copyWith(
                  color: const Color(0xFFF5FFF7),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Animated circular calibration pill shown below the Splash tagline.
class SplashInitializerPill extends StatelessWidget {
  const SplashInitializerPill({
    required this.step,
    super.key,
  });

  final SplashInitStep step;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space16,
        vertical: AppSpacing.space8,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: AppRadius.pillBorderRadius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            width: 18,
            height: 18,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.0, end: step.progress),
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutCubic,
              builder: (BuildContext context, double value, Widget? child) {
                return CircularProgressIndicator(
                  value: value,
                  strokeWidth: 2.4,
                  strokeCap: StrokeCap.round,
                  backgroundColor: Colors.white.withValues(alpha: 0.28),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF89F5E7),
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: AppSpacing.space8 + 2),
          Flexible(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              child: Text(
                step.message,
                key: ValueKey<String>(step.message),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.labelChip.copyWith(
                  color: AppColors.onPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
