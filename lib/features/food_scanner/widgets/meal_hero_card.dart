import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';

/// Hero card featuring the scanned meal photo, editable title, and serving stepper.
class MealHeroCard extends StatelessWidget {
  const MealHeroCard({
    required this.imageAssetPath,
    this.capturedImageBytes,
    required this.visionModelVersion,
    required this.mealCategory,
    required this.mealTitle,
    required this.servingMultiplier,
    required this.estimatedGrams,
    required this.onEditTitle,
    required this.onDecrementServing,
    required this.onIncrementServing,
    required this.onSelectPreset,
    super.key,
  });

  final String imageAssetPath;
  final Uint8List? capturedImageBytes;
  final String visionModelVersion;
  final String mealCategory;
  final String mealTitle;
  final double servingMultiplier;
  final int estimatedGrams;
  final VoidCallback onEditTitle;
  final VoidCallback? onDecrementServing;
  final VoidCallback? onIncrementServing;
  final ValueChanged<double> onSelectPreset;

  String _formatMultiplier(double value) {
    final String fixed = value.toStringAsFixed(2);
    if (fixed.endsWith('0')) {
      return '${value.toStringAsFixed(1)}x';
    }
    return '${fixed}x';
  }

  @override
  Widget build(BuildContext context) {
    final bool isStandardPortion = (servingMultiplier - 1.0).abs() < 0.01;
    final String weightCaption = isStandardPortion
        ? 'Est. ${estimatedGrams}g standard plate'
        : 'Est. ${estimatedGrams}g portion weight';

    return SehatiCard(
      padding: AppSpacing.cardPadding,
      borderRadius: AppRadius.card,
      elevation: SehatiElevationLevel.level1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _MealImagePreview(
            imageAssetPath: imageAssetPath,
            capturedImageBytes: capturedImageBytes,
            visionModelVersion: visionModelVersion,
          ),
          const SizedBox(height: AppSpacing.space16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const Icon(
                          Icons.restaurant_menu_rounded,
                          size: 16.0,
                          color: AppColors.secondary,
                        ),
                        const SizedBox(width: 6.0),
                        Flexible(
                          child: Text(
                            mealCategory.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelChip.copyWith(
                              color: AppColors.secondary,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      mealTitle,
                      style: AppTextStyles.titleLarge.copyWith(height: 1.25),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              Material(
                color: AppColors.surfaceVariant,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: onEditTitle,
                  customBorder: const CircleBorder(),
                  child: const SizedBox(
                    width: 40.0,
                    height: 40.0,
                    child: Icon(
                      Icons.edit_outlined,
                      size: 20.0,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space16),
          Container(
            padding: AppSpacing.cardPadding,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: AppRadius.thumbnailBorderRadius,
              border: Border.all(color: AppColors.border, width: 1.0),
            ),
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Text(
                            'Serving Size',
                            style: AppTextStyles.labelButton,
                          ),
                          const SizedBox(height: 2.0),
                          Text(
                            weightCaption,
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(4.0),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppRadius.pillBorderRadius,
                        border: Border.all(color: AppColors.border, width: 1.0),
                        boxShadow: AppShadows.level1,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          _StepperIconButton(
                            icon: Icons.remove_rounded,
                            tooltip: 'Decrease serving',
                            onTap: onDecrementServing,
                          ),
                          ConstrainedBox(
                            constraints: const BoxConstraints(minWidth: 54.0),
                            child: Text(
                              _formatMultiplier(servingMultiplier),
                              textAlign: TextAlign.center,
                              style: AppTextStyles.tabular(
                                AppTextStyles.titleSmall,
                              ).copyWith(color: AppColors.primary),
                            ),
                          ),
                          _StepperIconButton(
                            icon: Icons.add_rounded,
                            tooltip: 'Increase serving',
                            onTap: onIncrementServing,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.space12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _PresetPortionChip(
                        label: '0.5x',
                        isSelected: (servingMultiplier - 0.5).abs() < 0.05,
                        onTap: () => onSelectPreset(0.5),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space8),
                    Expanded(
                      child: _PresetPortionChip(
                        label: '1.0x Standard',
                        isSelected: (servingMultiplier - 1.0).abs() < 0.05,
                        onTap: () => onSelectPreset(1.0),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space8),
                    Expanded(
                      child: _PresetPortionChip(
                        label: '1.5x Large',
                        isSelected: (servingMultiplier - 1.5).abs() < 0.05,
                        onTap: () => onSelectPreset(1.5),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MealImagePreview extends StatelessWidget {
  const _MealImagePreview({
    required this.imageAssetPath,
    this.capturedImageBytes,
    required this.visionModelVersion,
  });

  final String imageAssetPath;
  final Uint8List? capturedImageBytes;
  final String visionModelVersion;

  @override
  Widget build(BuildContext context) {
    Widget fallbackPreview() {
      return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              AppColors.primaryContainer,
              AppColors.secondaryContainer,
            ],
          ),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              Icons.lunch_dining_rounded,
              size: 48.0,
              color: AppColors.primaryDark,
            ),
            SizedBox(height: AppSpacing.space8),
            Text(
              'Scanned Meal Preview',
              style: AppTextStyles.labelChip,
            ),
          ],
        ),
      );
    }

    final bool isNetworkImage = imageAssetPath.startsWith('http://') ||
        imageAssetPath.startsWith('https://');
    final Widget imageWidget = capturedImageBytes != null
        ? Image.memory(
            capturedImageBytes!,
            fit: BoxFit.cover,
          )
        : isNetworkImage
            ? Image.network(
                imageAssetPath,
                fit: BoxFit.cover,
                loadingBuilder: (
                  BuildContext context,
                  Widget child,
                  ImageChunkEvent? loadingProgress,
                ) {
                  if (loadingProgress == null) return child;
                  return const Center(
                    child: CircularProgressIndicator(strokeWidth: 2.2),
                  );
                },
                errorBuilder: (
                  BuildContext context,
                  Object error,
                  StackTrace? stackTrace,
                ) =>
                    fallbackPreview(),
              )
            : Image.asset(
                imageAssetPath,
                fit: BoxFit.cover,
                errorBuilder: (
                  BuildContext context,
                  Object error,
                  StackTrace? stackTrace,
                ) =>
                    fallbackPreview(),
              );

    return ClipRRect(
      borderRadius: AppRadius.thumbnailBorderRadius,
      child: SizedBox(
        width: double.infinity,
        height: 216.0,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            imageWidget,
            Positioned(
              left: AppSpacing.space12,
              bottom: AppSpacing.space12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space12,
                  vertical: 6.0,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xD91E293B),
                  borderRadius: AppRadius.pillBorderRadius,
                  boxShadow: AppShadows.level2,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.center_focus_strong_rounded,
                      size: 16.0,
                      color: AppColors.primaryContainer,
                    ),
                    const SizedBox(width: 6.0),
                    Text(
                      visionModelVersion,
                      style: AppTextStyles.labelChip.copyWith(
                        color: AppColors.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepperIconButton extends StatelessWidget {
  const _StepperIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onTap != null;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 32.0,
            height: 32.0,
            child: Icon(
              icon,
              size: 18.0,
              color: enabled ? AppColors.textPrimary : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _PresetPortionChip extends StatelessWidget {
  const _PresetPortionChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppConstants.shortAnimation,
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary : AppColors.surfaceVariant,
        borderRadius: AppRadius.pillBorderRadius,
        boxShadow: isSelected ? AppShadows.level1 : AppShadows.level0,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.pillBorderRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.pillBorderRadius,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 7.0,
              horizontal: AppSpacing.space4,
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelChip.copyWith(
                color:
                    isSelected ? AppColors.onPrimary : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
