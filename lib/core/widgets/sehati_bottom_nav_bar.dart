import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../localization/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';
import '../theme/app_text_styles.dart';

/// Unified 5-tab bottom navigation bar shared across SEHATI screens.
///
/// Tabs:
/// - 0: Home
/// - 1: Diary
/// - 2: Scan AI (elevated center indigo action)
/// - 3: Goals
/// - 4: Profile
class SehatiBottomNavBar extends StatelessWidget {
  const SehatiBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
    this.fourthTabLabel = 'Goals',
    this.fourthTabIcon = Icons.insights_rounded,
    this.scanAiIcon = Icons.center_focus_strong_rounded,
  });

  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final String fourthTabLabel;
  final IconData fourthTabIcon;
  final IconData scanAiIcon;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.96),
        border: Border(
          top: BorderSide(color: colors.outline, width: 1.0),
        ),
        boxShadow: Theme.of(context).brightness == Brightness.dark
            ? AppShadows.level0
            : AppShadows.level2,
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
                  activeIcon: Icons.home_rounded,
                  label: context.tr('Home', 'الرئيسية'),
                  isActive: currentIndex == 0,
                  onTap: () => onTabSelected(0),
                ),
              ),
              Expanded(
                child: _NavTabItem(
                  icon: Icons.menu_book_outlined,
                  activeIcon: Icons.menu_book_rounded,
                  label: context.tr('Diary', 'اليوميات'),
                  isActive: currentIndex == 1,
                  onTap: () => onTabSelected(1),
                ),
              ),
              Expanded(
                child: _CenterScanAiItem(
                  icon: scanAiIcon,
                  isActive: currentIndex == 2,
                  onTap: () => onTabSelected(2),
                ),
              ),
              Expanded(
                child: _NavTabItem(
                  icon: fourthTabIcon,
                  activeIcon: fourthTabIcon,
                  label: fourthTabLabel == 'Analytics'
                      ? context.tr('Analytics', 'التحليلات')
                      : fourthTabLabel == 'Goals'
                          ? context.tr('Goals', 'الأهداف')
                          : fourthTabLabel,
                  isActive: currentIndex == 3,
                  onTap: () => onTabSelected(3),
                ),
              ),
              Expanded(
                child: _NavTabItem(
                  icon: Icons.person_outline_rounded,
                  activeIcon: Icons.person_rounded,
                  label: context.tr('Profile', 'حسابي'),
                  isActive: currentIndex == 4,
                  onTap: () => onTabSelected(4),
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
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = isActive
        ? AppColors.primary
        : Theme.of(context).colorScheme.onSurfaceVariant;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.cardBorderRadius,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(isActive ? activeIcon : icon, size: 23, color: color),
          const SizedBox(height: 3),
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

class _CenterScanAiItem extends StatelessWidget {
  const _CenterScanAiItem({
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Transform.translate(
        offset: const Offset(0, -10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: <Color>[Color(0xFF4648D4), AppColors.accentAI],
                  begin: Alignment.bottomLeft,
                  end: Alignment.topRight,
                ),
                shape: BoxShape.circle,
                boxShadow: AppShadows.level3AI,
              ),
              child: Icon(
                icon,
                color: AppColors.onPrimary,
                size: 22,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              context.tr('Scan AI', 'فحص AI'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.accentAI,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                letterSpacing: 0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
