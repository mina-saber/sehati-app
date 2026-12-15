import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../localization/app_localizations.dart';
import '../theme/app_text_styles.dart';

/// Shared flat app bar aligned with SEHATI's clean clinical aesthetic.
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.subtitle,
    this.showBackButton = true,
    this.onBackPressed,
    this.leading,
    this.actions,
    this.centerTitle = false,
    this.backgroundColor,
    this.showBottomBorder = false,
  });

  final String? title;
  final Widget? titleWidget;
  final String? subtitle;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final Widget? leading;
  final List<Widget>? actions;
  final bool centerTitle;
  final Color? backgroundColor;
  final bool showBottomBorder;

  @override
  Size get preferredSize => const Size.fromHeight(AppConstants.appBarHeight);

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool canPop = Navigator.of(context).canPop();
    final Widget? effectiveLeading = leading ??
        (showBackButton && canPop
            ? IconButton(
                onPressed: onBackPressed ?? () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                tooltip: context.tr('Back', 'رجوع'),
              )
            : null);

    final Widget? effectiveTitle = titleWidget ??
        (title != null
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: centerTitle
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.headlineMedium.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty)
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                ],
              )
            : null);

    return AppBar(
      backgroundColor: backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: centerTitle,
      automaticallyImplyLeading: false,
      leading: effectiveLeading,
      titleSpacing: effectiveLeading == null ? AppSpacing.screenMargin : 0,
      title: effectiveTitle,
      actions: actions != null
          ? <Widget>[
              ...actions!,
              const SizedBox(width: AppSpacing.space8),
            ]
          : null,
      bottom: showBottomBorder
          ? PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Divider(height: 1, color: colors.outline),
            )
          : null,
    );
  }
}
