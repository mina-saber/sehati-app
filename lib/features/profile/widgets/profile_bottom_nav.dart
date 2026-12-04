import 'package:flutter/material.dart';

import '../../../core/widgets/sehati_bottom_nav_bar.dart';

/// Bottom navigation bar for Profile & Settings backed by [SehatiBottomNavBar].
class ProfileBottomNavBar extends StatelessWidget {
  const ProfileBottomNavBar({
    super.key,
    this.fourthTabLabel = 'Goals',
    this.fourthTabIcon = Icons.insights_rounded,
    this.scanAiIcon = Icons.photo_camera_rounded,
    this.onHomeTap,
    this.onDiaryTap,
    this.onScanAiTap,
    this.onGoalsTap,
    this.onProfileTap,
  });

  final String fourthTabLabel;
  final IconData fourthTabIcon;
  final IconData scanAiIcon;
  final VoidCallback? onHomeTap;
  final VoidCallback? onDiaryTap;
  final VoidCallback? onScanAiTap;
  final VoidCallback? onGoalsTap;
  final VoidCallback? onProfileTap;

  @override
  Widget build(BuildContext context) {
    return SehatiBottomNavBar(
      currentIndex: 4,
      fourthTabLabel: fourthTabLabel,
      fourthTabIcon: fourthTabIcon,
      scanAiIcon: scanAiIcon,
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
