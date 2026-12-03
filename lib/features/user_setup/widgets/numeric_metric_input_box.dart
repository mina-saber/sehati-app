import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';

/// Shared focus-aware numeric input container with inline validation styling.
class NumericMetricInputBox extends StatefulWidget {
  const NumericMetricInputBox({
    required this.controller,
    required this.leadingIcon,
    required this.trailing,
    required this.validator,
    required this.textStyle,
    super.key,
    this.hintText,
    this.leadingIconColor = AppColors.primary,
    this.allowDecimal = true,
    this.verticalPadding = 11,
    this.onChanged,
  });

  final TextEditingController controller;
  final IconData leadingIcon;
  final Color leadingIconColor;
  final Widget trailing;
  final FormFieldValidator<String> validator;
  final TextStyle textStyle;
  final String? hintText;
  final bool allowDecimal;
  final double verticalPadding;
  final ValueChanged<String>? onChanged;

  @override
  State<NumericMetricInputBox> createState() => _NumericMetricInputBoxState();
}

class _NumericMetricInputBoxState extends State<NumericMetricInputBox> {
  final FocusNode _focusNode = FocusNode();
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (mounted) {
      setState(() => _hasFocus = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChange)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      initialValue: widget.controller.text,
      validator: (_) => widget.validator(widget.controller.text),
      builder: (FormFieldState<String> fieldState) {
        final bool hasError = fieldState.hasError;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AnimatedContainer(
              duration: AppConstants.shortAnimation,
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.space16,
                vertical: widget.verticalPadding,
              ),
              decoration: BoxDecoration(
                color: _hasFocus
                    ? AppColors.surface
                    : AppColors.surfaceVariant.withValues(alpha: 0.7),
                borderRadius: AppRadius.thumbnailBorderRadius,
                border: Border.all(
                  color: hasError
                      ? AppColors.error
                      : (_hasFocus ? AppColors.primary : Colors.transparent),
                  width: hasError || _hasFocus ? 1.4 : 1.0,
                ),
                boxShadow: _hasFocus ? AppShadows.level1 : AppShadows.level0,
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    widget.leadingIcon,
                    size: 20,
                    color: widget.leadingIconColor,
                  ),
                  const SizedBox(width: AppSpacing.space12),
                  Expanded(
                    child: TextField(
                      controller: widget.controller,
                      focusNode: _focusNode,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: widget.allowDecimal,
                      ),
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.allow(
                          widget.allowDecimal
                              ? RegExp(r'^\d*\.?\d{0,1}')
                              : RegExp(r'^\d*'),
                        ),
                      ],
                      onChanged: (String value) {
                        fieldState.didChange(value);
                        widget.onChanged?.call(value);
                      },
                      style: widget.textStyle,
                      decoration: InputDecoration(
                        hintText: widget.hintText,
                        hintStyle: widget.textStyle.copyWith(
                          color: AppColors.textMuted,
                        ),
                        isDense: true,
                        filled: false,
                        contentPadding: EdgeInsets.zero,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        focusedErrorBorder: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space8),
                  widget.trailing,
                ],
              ),
            ),
            if (hasError) ...<Widget>[
              const SizedBox(height: 5),
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  fieldState.errorText!,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.error,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
