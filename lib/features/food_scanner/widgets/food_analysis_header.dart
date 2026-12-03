import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Sticky top header matching Screen 11 (`Food Details & Log`).
class FoodAnalysisHeader extends StatelessWidget implements PreferredSizeWidget {
  const FoodAnalysisHeader({
    super.key,
    this.title = 'Food Details & Log',
    this.showSlashSeparator = false,
    this.onBackPressed,
    this.onProfileTap,
  });

  final String title;
  final bool showSlashSeparator;
  final VoidCallback? onBackPressed;
  final VoidCallback? onProfileTap;

  @override
  Size get preferredSize => const Size.fromHeight(64.0);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.94),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8.0,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 64.0,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenMargin,
            ),
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: 40.0,
                  height: 40.0,
                  child: IconButton(
                    onPressed:
                        onBackPressed ?? () => Navigator.of(context).maybePop(),
                    padding: EdgeInsets.zero,
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 20.0,
                      color: AppColors.textPrimary,
                    ),
                    tooltip: 'Back',
                  ),
                ),
                const SizedBox(width: AppSpacing.space4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                  child: Image.asset(
                    AppConstants.sehatiLogoPath,
                    width: 32.0,
                    height: 32.0,
                    fit: BoxFit.contain,
                    errorBuilder: (
                      BuildContext context,
                      Object error,
                      StackTrace? stackTrace,
                    ) {
                      return Container(
                        width: 32.0,
                        height: 32.0,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(AppRadius.xs),
                        ),
                        child: const Icon(
                          Icons.eco_rounded,
                          size: 18.0,
                          color: AppColors.onPrimary,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.space8),
                Text(
                  AppConstants.appName,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(width: AppSpacing.space8),
                Expanded(
                  child: showSlashSeparator
                      ? RichText(
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          text: TextSpan(
                            children: <InlineSpan>[
                              TextSpan(
                                text: '/ ',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              TextSpan(
                                text: title,
                                style: AppTextStyles.titleLarge,
                              ),
                            ],
                          ),
                        )
                      : Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleLarge,
                        ),
                ),
                const SizedBox(width: AppSpacing.space8),
                Material(
                  color: Colors.transparent,
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: onProfileTap,
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 36.0,
                      height: 36.0,
                      padding: const EdgeInsets.all(2.0),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.25),
                          width: 2.0,
                        ),
                      ),
                      child: const CircleAvatar(
                        backgroundColor: AppColors.primaryContainer,
                        child: Icon(
                          Icons.person_rounded,
                          size: 18.0,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
