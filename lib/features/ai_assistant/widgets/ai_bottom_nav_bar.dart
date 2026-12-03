import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';

/// Navigation bar matching SEHATI's 5-tab mobile shell with elevated Scan AI button.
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
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.border, width: 0.8),
        ),
        boxShadow: AppShadows.level1,
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: <Widget>[
              _NavItem(
                icon: Icons.home_outlined,
                label: 'Home',
                isActive: activeIndex == 0,
                onTap: () => onTabSelected?.call(0),
              ),
              _NavItem(
                icon: Icons.menu_book_outlined,
                label: 'Diary',
                isActive: activeIndex == 1,
                onTap: () => onTabSelected?.call(1),
              ),
              _CenterScanItem(
                isActive: activeIndex == 2,
                onTap: () => onTabSelected?.call(2),
              ),
              _NavItem(
                icon: Icons.show_chart_rounded,
                label: 'Goals',
                isActive: activeIndex == 3,
                onTap: () => onTabSelected?.call(3),
              ),
              _NavItem(
                icon: Icons.account_circle_outlined,
                label: 'Profile',
                isActive: activeIndex == 4,
                onTap: () => onTabSelected?.call(4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color =
        isActive ? AppColors.primary : AppColors.textSecondary;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelSmall.copyWith(
                color: color,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CenterScanItem extends StatelessWidget {
  const _CenterScanItem({
    required this.isActive,
    required this.onTap,
  });

  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Transform.translate(
          offset: const Offset(0, -10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.accentAI,
                  shape: BoxShape.circle,
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: AppColors.accentAI.withValues(alpha: 0.32),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.photo_camera_outlined,
                  color: AppColors.onPrimary,
                  size: 24,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Scan AI',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.labelSmall.copyWith(
                  color: isActive ? AppColors.accentAI : AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
