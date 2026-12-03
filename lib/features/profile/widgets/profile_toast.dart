import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Shows a floating pill toast matching the SEHATI Profile & Settings designs.
void showProfileToast(BuildContext context, String message) {
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.textPrimary,
      elevation: 6,
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space24,
        vertical: AppSpacing.space16,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space16,
        vertical: AppSpacing.space12,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.pillBorderRadius,
      ),
      duration: const Duration(milliseconds: 2200),
      content: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.check_circle_rounded,
            size: 18,
            color: AppColors.primaryContainer,
          ),
          const SizedBox(width: AppSpacing.space8),
          Expanded(
            child: Text(
              message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelChip.copyWith(
                color: AppColors.surface,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
