import 'package:flutter/material.dart';

import '../../../core/widgets/sehati_bottom_nav_bar.dart';

/// Bottom navigation for Screen 18 backed by the unified [SehatiBottomNavBar].
class PtBottomNav extends StatelessWidget {
  const PtBottomNav({super.key, this.currentIndex = 3, this.onTap});

  final int currentIndex;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    return SehatiBottomNavBar(
      currentIndex: currentIndex,
      onTabSelected: (int index) => onTap?.call(index),
    );
  }
}
