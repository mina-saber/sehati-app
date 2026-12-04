import 'package:flutter/material.dart';

import '../../../core/widgets/sehati_bottom_nav_bar.dart';

/// Bottom navigation bar for Screen 09 backed by the unified [SehatiBottomNavBar].
class DashboardBottomNav extends StatelessWidget {
  const DashboardBottomNav({
    required this.onHomeTap,
    required this.onDiaryTap,
    required this.onScanAiTap,
    required this.onGoalsTap,
    required this.onProfileTap,
    super.key,
  });

  final VoidCallback onHomeTap;
  final VoidCallback onDiaryTap;
  final VoidCallback onScanAiTap;
  final VoidCallback onGoalsTap;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    return SehatiBottomNavBar(
      currentIndex: 0,
      onTabSelected: (int index) {
        switch (index) {
          case 0:
            onHomeTap();
          case 1:
            onDiaryTap();
          case 2:
            onScanAiTap();
          case 3:
            onGoalsTap();
          case 4:
            onProfileTap();
        }
      },
    );
  }
}
