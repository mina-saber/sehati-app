import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';
import '../theme/app_text_styles.dart';

/// Visual variants for [CustomButton].
enum CustomButtonVariant {
  /// Primary brand action (`#059669` Emerald).
  primary,

  /// AI smart action (`#6366F1` Indigo with Level 3 ambient shadow).
  ai,

  /// Outlined surface action (`#FFFFFF` with 1px `#E2E8F0` border).
  secondary,

  /// Borderless ghost/text action.
  ghost,
}

/// Shared reusable button widget aligned with SEHATI design tokens.
class CustomButton extends StatelessWidget {
  const CustomButton({
    required this.text,
    required this.onPressed,
    super.key,
    this.variant = CustomButtonVariant.primary,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
    this.isFullWidth = true,
    this.height = AppConstants.primaryButtonHeight,
    this.borderRadius = AppRadius.button,
  });

  final String text;
  final VoidCallback? onPressed;
  final CustomButtonVariant variant;
  final Widget? leadingIcon;
  final Widget? trailingIcon;
  final bool isLoading;
  final bool isFullWidth;
  final double height;
  final double borderRadius;

  bool get _isDisabled => onPressed == null || isLoading;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(borderRadius);
    final Color foreground = _foregroundColor();
    final Color background = _backgroundColor();

    final Widget content = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(foreground),
            ),
          )
        : Row(
            mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (leadingIcon != null) ...<Widget>[
                IconTheme(
                  data: IconThemeData(color: foreground, size: 20),
                  child: leadingIcon!,
                ),
                const SizedBox(width: AppSpacing.space8),
              ],
              Flexible(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelButton.copyWith(color: foreground),
                ),
              ),
              if (trailingIcon != null) ...<Widget>[
                const SizedBox(width: AppSpacing.space8),
                IconTheme(
                  data: IconThemeData(color: foreground, size: 20),
                  child: trailingIcon!,
                ),
              ],
            ],
          );

    return AnimatedContainer(
      duration: AppConstants.shortAnimation,
      width: isFullWidth ? double.infinity : null,
      height: height,
      decoration: BoxDecoration(
        color: background,
        borderRadius: radius,
        border: _borderSide(),
        boxShadow: _shadows(),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: _isDisabled ? null : onPressed,
          borderRadius: radius,
          splashColor: foreground.withValues(alpha: 0.12),
          highlightColor: foreground.withValues(alpha: 0.06),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space20),
            child: Center(widthFactor: isFullWidth ? null : 1.0, child: content),
          ),
        ),
      ),
    );
  }

  Color _backgroundColor() {
    if (_isDisabled) {
      return variant == CustomButtonVariant.ghost
          ? Colors.transparent
          : AppColors.surfaceVariant;
    }
    return switch (variant) {
      CustomButtonVariant.primary => AppColors.primary,
      CustomButtonVariant.ai => AppColors.accentAI,
      CustomButtonVariant.secondary => AppColors.surface,
      CustomButtonVariant.ghost => Colors.transparent,
    };
  }

  Color _foregroundColor() {
    if (_isDisabled) {
      return AppColors.textMuted;
    }
    return switch (variant) {
      CustomButtonVariant.primary => AppColors.onPrimary,
      CustomButtonVariant.ai => AppColors.onPrimary,
      CustomButtonVariant.secondary => AppColors.textPrimary,
      CustomButtonVariant.ghost => AppColors.primary,
    };
  }

  Border? _borderSide() {
    if (variant == CustomButtonVariant.secondary) {
      return Border.all(color: AppColors.border, width: 1.0);
    }
    return null;
  }

  List<BoxShadow> _shadows() {
    if (_isDisabled) return AppShadows.level0;
    return switch (variant) {
      CustomButtonVariant.ai => AppShadows.level3AI,
      CustomButtonVariant.primary => AppShadows.level1,
      CustomButtonVariant.secondary => AppShadows.level0,
      CustomButtonVariant.ghost => AppShadows.level0,
    };
  }
}
