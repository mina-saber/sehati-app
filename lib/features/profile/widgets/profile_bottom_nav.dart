import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';

/// Bottom navigation bar shared by Screen 22 (Profile) and Screen 23 (Settings).
///
/// Emits callbacks rather than performing global route pushes so the Integration
/// Owner can connect cross-feature tabs centrally.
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
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.94),
        border: const Border(
          top: BorderSide(color: AppColors.border, width: 0.8),
        ),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0D0F172A),
            blurRadius: 12,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: <Widget>[
              Expanded(
                child: _NavTabItem(
                  icon: Icons.home_outlined,
                  label: 'Home',
                  isActive: false,
                  onTap: onHomeTap,
                ),
              ),
              Expanded(
                child: _NavTabItem(
                  icon: Icons.menu_book_outlined,
                  label: 'Diary',
                  isActive: false,
                  onTap: onDiaryTap,
                ),
              ),
              Expanded(
                child: _CenterScanAiTab(
                  icon: scanAiIcon,
                  onTap: onScanAiTap,
                ),
              ),
              Expanded(
                child: _NavTabItem(
                  icon: fourthTabIcon,
                  label: fourthTabLabel,
                  isActive: false,
                  onTap: onGoalsTap,
                ),
              ),
              Expanded(
                child: _NavTabItem(
                  icon: Icons.account_circle_outlined,
                  label: 'Profile',
                  isActive: true,
                  onTap: onProfileTap,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavTabItem extends StatelessWidget {
  const _NavTabItem({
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
      borderRadius: AppRadius.cardBorderRadius,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(icon, size: 24, color: color),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelSmall.copyWith(
              color: color,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _CenterScanAiTab extends StatelessWidget {
  const _CenterScanAiTab({
    required this.icon,
    this.onTap,
  });

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.pillBorderRadius,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Transform.translate(
            offset: const Offset(0, -10),
            child: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: AppColors.accentAI,
                shape: BoxShape.circle,
                boxShadow: AppShadows.level3AI,
              ),
              child: Icon(
                icon,
                color: AppColors.onPrimary,
                size: 24,
              ),
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -6),
            child: Text(
              'Scan AI',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.accentAI,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
