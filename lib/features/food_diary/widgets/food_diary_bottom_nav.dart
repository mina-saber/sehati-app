import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';

/// Bottom navigation bar matching the `screen_13_food_diary` layout.
///
/// Cross-feature navigation is delegated through callbacks so the central
/// router can connect routes without modifying `app_routes.dart` here.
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
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.94),
        border: const Border(
          top: BorderSide(color: AppColors.border, width: 1.0),
        ),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0A0F172A),
            blurRadius: 12.0,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: <Widget>[
              _NavItem(
                icon: Icons.home_outlined,
                label: 'Home',
                isActive: false,
                onTap: onHomeTap,
              ),
              _NavItem(
                icon: Icons.menu_book_rounded,
                label: 'Diary',
                isActive: true,
                onTap: onDiaryTap,
              ),
              _ScanAiNavItem(onTap: onScanAiTap),
              _NavItem(
                icon: Icons.insights_rounded,
                label: 'Goals',
                isActive: false,
                onTap: onGoalsTap,
              ),
              _NavItem(
                icon: Icons.account_circle_outlined,
                label: 'Profile',
                isActive: false,
                onTap: onProfileTap,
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
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = isActive ? AppColors.primary : AppColors.textSecondary;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.buttonBorderRadius,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 56, minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space8,
            vertical: AppSpacing.space4,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, size: 24, color: color),
              const SizedBox(height: 2),
              Text(
                label,
                style: AppTextStyles.labelChip.copyWith(
                  color: color,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScanAiNavItem extends StatelessWidget {
  const _ScanAiNavItem({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 64,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: <Widget>[
            Positioned(
              top: -18,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                      color: AppColors.accentAI,
                      shape: BoxShape.circle,
                      boxShadow: AppShadows.level3AI,
                    ),
                    child: const Icon(
                      Icons.photo_camera_outlined,
                      color: AppColors.onPrimary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Scan AI',
                    style: AppTextStyles.labelChip.copyWith(
                      color: AppColors.accentAI,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
