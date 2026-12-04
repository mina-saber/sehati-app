import 'package:flutter/material.dart';

import '../../../core/widgets/sehati_bottom_nav_bar.dart';

/// Bottom navigation bar for Screen 13 backed by the unified [SehatiBottomNavBar].
class FoodDiaryBottomNav extends StatelessWidget {
  const FoodDiaryBottomNav({
    super.key,
    this.onHomeTap,
    this.onDiaryTap,
    this.onScanAiTap,
    this.onGoalsTap,
    this.onProfileTap,
  });

  final VoidCallback? onHomeTap;
  final VoidCallback? onDiaryTap;
  final VoidCallback? onScanAiTap;
  final VoidCallback? onGoalsTap;
  final VoidCallback? onProfileTap;

  @override
  Widget build(BuildContext context) {
    return SehatiBottomNavBar(
      currentIndex: 1,
      onTabSelected: (int index) {
        switch (index) {
          case 0:
            onHomeTap?.call();
          case 1:
            onDiaryTap?.call();
          case 2:
            onScanAiTap?.call();
          case 3:
            onGoalsTap?.call();
          case 4:
            onProfileTap?.call();
        }
      },
    );
  }
}
