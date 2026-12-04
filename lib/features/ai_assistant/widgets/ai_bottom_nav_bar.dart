import 'package:flutter/material.dart';

import '../../../core/widgets/sehati_bottom_nav_bar.dart';

/// Navigation bar for Screen 20 backed by the unified [SehatiBottomNavBar].
class AiBottomNavBar extends StatelessWidget {
  const AiBottomNavBar({
    super.key,
    this.activeIndex = 2,
    this.onTabSelected,
  });

  final int activeIndex;
  final ValueChanged<int>? onTabSelected;

  @override
  Widget build(BuildContext context) {
    return SehatiBottomNavBar(
      currentIndex: activeIndex,
      onTabSelected: (int index) => onTabSelected?.call(index),
    );
  }
}
