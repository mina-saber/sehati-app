import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/food_diary_models.dart';

/// Barcode scanner & product lookup tab view for Screen 12.
class AddFoodBarcodeTab extends StatefulWidget {
  const AddFoodBarcodeTab({
    required this.scannedProduct,
    required this.flashlightOn,
    required this.onToggleFlashlight,
    required this.onSimulateNextScan,
    required this.onUseScannedProduct,
    this.onLookupBarcode,
    this.onRequestMissingProduct,
    this.isLookingUp = false,
    this.notFoundBarcode,
    super.key,
  });

  final BarcodeProductItem scannedProduct;
  final bool flashlightOn;
  final VoidCallback onToggleFlashlight;
  final VoidCallback onSimulateNextScan;
  final VoidCallback onUseScannedProduct;
  final ValueChanged<String>? onLookupBarcode;
  final VoidCallback? onRequestMissingProduct;
  final bool isLookingUp;
  final String? notFoundBarcode;

  @override
  State<AddFoodBarcodeTab> createState() => _AddFoodBarcodeTabState();
}

class _AddFoodBarcodeTabState extends State<AddFoodBarcodeTab> {
  final TextEditingController _barcodeController = TextEditingController();

  @override
  void dispose() {
    _barcodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final BarcodeProductItem scannedProduct = widget.scannedProduct;
    final FoodCatalogItem item = scannedProduct.item;
    final bool flashlightOn = widget.flashlightOn;

    return Column(
      children: <Widget>[
        Container(
          constraints: const BoxConstraints(minHeight: 248),
          width: double.infinity,
          padding: AppSpacing.cardPadding,
          decoration: BoxDecoration(
            color: AppColors.textPrimary,
            borderRadius: AppRadius.cardBorderRadius,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.space12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface.withValues(alpha: 0.14),
                        borderRadius: AppRadius.pillBorderRadius,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.error,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Camera Active',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.labelChip.copyWith(
                                color: AppColors.onPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      IconButton(
                        onPressed: widget.onSimulateNextScan,
                        tooltip: 'Simulate another barcode',
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.surface.withValues(
                            alpha: 0.14,
                          ),
                          foregroundColor: AppColors.onPrimary,
                        ),
                        icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                      ),
                      const SizedBox(width: AppSpacing.space4),
                      IconButton(
                        onPressed: widget.onToggleFlashlight,
                        tooltip: 'Flashlight toggle',
                        style: IconButton.styleFrom(
                          backgroundColor: flashlightOn
                              ? AppColors.primary
                              : AppColors.surface.withValues(alpha: 0.14),
                          foregroundColor: AppColors.onPrimary,
                        ),
                        icon: Icon(
                          flashlightOn
                              ? Icons.flash_on_rounded
                              : Icons.flash_off_rounded,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                children: <Widget>[
                  Container(
                    width: 196,
                    height: 112,
                    decoration: BoxDecoration(
                      borderRadius: AppRadius.thumbnailBorderRadius,
                      border: Border.all(
                        color: AppColors.secondaryContainer,
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Container(
                        width: double.infinity,
                        height: 2,
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: BoxDecoration(
                          color: AppColors.secondaryContainer,
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: AppColors.secondaryContainer.withValues(
                                alpha: 0.7,
                              ),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space8),
                  Text(
                    'Align barcode inside frame',
                    style: AppTextStyles.labelChip.copyWith(
                      color: AppColors.secondaryContainer,
                    ),
                  ),
                ],
              ),
              Text(
                'SEHATI BioVision Optical Engine',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.onPrimary.withValues(alpha: 0.75),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space16),
        if (widget.onLookupBarcode != null) ...<Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: _barcodeController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'Enter barcode (e.g. 033383002159)',
                    prefixIcon: const Icon(Icons.qr_code_rounded, size: 18),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: AppRadius.thumbnailBorderRadius,
                    ),
                  ),
                  onSubmitted: (String value) {
                    if (value.trim().isNotEmpty) {
                      widget.onLookupBarcode!(value.trim());
                    }
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              SizedBox(
                height: 46,
                child: FilledButton(
                  onPressed: widget.isLookingUp
                      ? null
                      : () {
                          final String code = _barcodeController.text.trim();
                          if (code.isNotEmpty) {
                            widget.onLookupBarcode!(code);
                          }
                        },
                  child: widget.isLookingUp
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.onPrimary,
                          ),
                        )
                      : const Text('Lookup'),
                ),
              ),
            ],
          ),
          if (widget.notFoundBarcode != null) ...<Widget>[
            const SizedBox(height: AppSpacing.space8),
            Container(
              padding: const EdgeInsets.all(AppSpacing.space12),
              decoration: BoxDecoration(
                color: AppColors.warningContainer.withValues(alpha: 0.45),
                borderRadius: AppRadius.thumbnailBorderRadius,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Barcode "${widget.notFoundBarcode}" not found in database.',
                      style: AppTextStyles.bodySmall,
                    ),
                  ),
                  if (widget.onRequestMissingProduct != null)
                    TextButton(
                      onPressed: widget.onRequestMissingProduct,
                      child: const Text('Request Add'),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.space12),
        ],
        SehatiCard(
          elevation: SehatiElevationLevel.level2,
          padding: AppSpacing.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Icon(
                        Icons.check_circle_rounded,
                        size: 20,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: AppSpacing.space8),
                      Text(
                        'Barcode Detected',
                        style: AppTextStyles.labelButton.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  Flexible(
                    child: Text(
                      'UPC: ${scannedProduct.upc}',
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.tabular(AppTextStyles.bodySmall),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space12),
              Row(
                children: <Widget>[
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: AppRadius.thumbnailBorderRadius,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      item.emoji,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          scannedProduct.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 6,
                          runSpacing: 2,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            Text(
                              '${item.calories} kcal',
                              style: AppTextStyles.tabular(
                                AppTextStyles.labelChip.copyWith(
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            const Text(
                              '•',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 10,
                              ),
                            ),
                            Text(
                              '${item.proteinGrams.round()}g Protein',
                              style: AppTextStyles.tabular(
                                AppTextStyles.labelChip.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space12),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: FilledButton.icon(
                  onPressed: widget.onUseScannedProduct,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryContainer,
                    foregroundColor: AppColors.primaryDark,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.buttonBorderRadius,
                    ),
                  ),
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: Text(
                    'Use This Scanned Item',
                    style: AppTextStyles.labelButton.copyWith(
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (widget.onRequestMissingProduct != null) ...<Widget>[
          const SizedBox(height: AppSpacing.space8),
          TextButton.icon(
            onPressed: widget.onRequestMissingProduct,
            icon: const Icon(Icons.add_box_outlined, size: 18),
            label: const Text("Missing a packaged product? Submit request to SEHATI"),
          ),
        ],
      ],
    );
  }
}
