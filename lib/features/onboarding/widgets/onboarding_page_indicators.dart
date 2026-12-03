import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';

/// Interactive dot/pill page indicator row for the onboarding carousel.
class OnboardingPageIndicators extends StatelessWidget {
  const OnboardingPageIndicators({
    required this.totalPages,
    required this.currentPage,
    required this.onDotTapped,
    super.key,
  });

  final int totalPages;
  final int currentPage;
  final ValueChanged<int> onDotTapped;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List<Widget>.generate(totalPages, (int index) {
        final bool isActive = index == currentPage;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onDotTapped(index),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 4,
              vertical: AppSpacing.space4,
            ),
            child: AnimatedContainer(
              duration: AppConstants.mediumAnimation,
              curve: Curves.easeOutCubic,
              width: isActive ? 24 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.primary
                    : AppColors.border,
                borderRadius: AppRadius.pillBorderRadius,
              ),
            ),
          ),
        );
      }),
    );
  }
}
