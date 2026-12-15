import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/food_diary_models.dart';

/// Live camera barcode scanner & product lookup tab view for Screen 12.
class AddFoodBarcodeTab extends StatefulWidget {
  const AddFoodBarcodeTab({
    required this.scannedProduct,
    required this.flashlightOn,
    required this.onToggleFlashlight,
    required this.onUseScannedProduct,
    this.onLookupBarcode,
    this.onRequestMissingProduct,
    this.isLookingUp = false,
    this.notFoundBarcode,
    this.mySubmissions = const <UserProductSubmissionSummary>[],
    super.key,
  });

  final BarcodeProductItem? scannedProduct;
  final bool flashlightOn;
  final VoidCallback onToggleFlashlight;
  final VoidCallback onUseScannedProduct;
  final ValueChanged<String>? onLookupBarcode;
  final VoidCallback? onRequestMissingProduct;
  final bool isLookingUp;
  final String? notFoundBarcode;
  final List<UserProductSubmissionSummary> mySubmissions;

  @override
  State<AddFoodBarcodeTab> createState() => _AddFoodBarcodeTabState();
}

class _AddFoodBarcodeTabState extends State<AddFoodBarcodeTab> {
  final TextEditingController _barcodeController = TextEditingController();
  late final MobileScannerController _scannerController;
  String? _lastDetectedCode;
  DateTime? _lastDetectedAt;

  @override
  void initState() {
    super.initState();
    _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
    );
  }

  @override
  void dispose() {
    _barcodeController.dispose();
    _scannerController.dispose();
    super.dispose();
  }

  void _handleLiveBarcode(BarcodeCapture capture) {
    if (widget.isLookingUp || widget.onLookupBarcode == null) return;
    for (final Barcode barcode in capture.barcodes) {
      final String code = (barcode.rawValue ?? '').trim();
      if (code.length < 4) continue;
      final DateTime now = DateTime.now();
      if (_lastDetectedCode == code &&
          _lastDetectedAt != null &&
          now.difference(_lastDetectedAt!).inSeconds < 3) {
        return;
      }
      _lastDetectedCode = code;
      _lastDetectedAt = now;
      _barcodeController.text = code;
      widget.onLookupBarcode!(code);
      return;
    }
  }

  Future<void> _toggleTorch() async {
    widget.onToggleFlashlight();
    try {
      await _scannerController.toggleTorch();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final BarcodeProductItem? scannedProduct = widget.scannedProduct;
    final bool flashlightOn = widget.flashlightOn;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool isDark = colorScheme.brightness == Brightness.dark;
    final Color secondaryText =
        isDark ? colorScheme.onSurfaceVariant : AppColors.textSecondary;
    final Color neutralBg =
        isDark ? colorScheme.surfaceContainerHighest : AppColors.surfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ClipRRect(
          borderRadius: AppRadius.cardBorderRadius,
          child: SizedBox(
            height: 228,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                MobileScanner(
                  controller: _scannerController,
                  onDetect: _handleLiveBarcode,
                  placeholderBuilder: (_) => Container(
                    color: AppColors.textPrimary,
                    alignment: Alignment.center,
                    child: const CircularProgressIndicator(
                      color: AppColors.primary,
                    ),
                  ),
                  errorBuilder: (_, _) => Container(
                    color: AppColors.textPrimary,
                    padding: AppSpacing.cardPadding,
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(
                          Icons.qr_code_scanner_rounded,
                          color: Colors.white70,
                          size: 34,
                        ),
                        const SizedBox(height: AppSpacing.space8),
                        Text(
                          context.tr(
                            'Camera preview unavailable. Type barcode number below to lookup.',
                            'معاينة الكاميرا غير متاحة هنا. أدخل رقم الباركود بالأسفل للبحث.',
                          ),
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  right: 12,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: AppRadius.pillBorderRadius,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              context.tr(
                                'Live Barcode Scanner',
                                'ماسح الباركود المباشر',
                              ),
                              style: AppTextStyles.labelChip.copyWith(
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _toggleTorch,
                        tooltip: context.tr(
                          'Flashlight toggle',
                          'تشغيل/إيقاف الفلاش',
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor:
                              flashlightOn ? AppColors.primary : Colors.black54,
                          foregroundColor: Colors.white,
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
                ),
                IgnorePointer(
                  child: Center(
                    child: Container(
                      width: 210,
                      height: 108,
                      decoration: BoxDecoration(
                        borderRadius: AppRadius.thumbnailBorderRadius,
                        border: Border.all(
                          color: AppColors.secondaryContainer,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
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
                    hintText: context.tr(
                      'Enter barcode (e.g. 033383002159)',
                      'أدخل الباركود (مثال: 033383002159)',
                    ),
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
                      : Text(context.tr('Lookup', 'بحث')),
                ),
              ),
            ],
          ),
          if (widget.notFoundBarcode != null) ...<Widget>[
            const SizedBox(height: AppSpacing.space12),
            Container(
              padding: const EdgeInsets.all(AppSpacing.space12),
              decoration: BoxDecoration(
                color: AppColors.warningContainer.withValues(alpha: 0.45),
                borderRadius: AppRadius.thumbnailBorderRadius,
                border: Border.all(
                  color: AppColors.warning.withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    context.tr(
                      'Barcode "${widget.notFoundBarcode}" was not found in the SEHATI catalog.',
                      'الباركود "${widget.notFoundBarcode}" غير موجود في قاعدة بيانات SEHATI.',
                    ),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (widget.onRequestMissingProduct != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.space8),
                    FilledButton.tonalIcon(
                      onPressed: widget.onRequestMissingProduct,
                      icon: const Icon(Icons.add_box_outlined, size: 18),
                      label: Text(
                        context.tr(
                          'Enter Product Data for Admin Review',
                          'إدخال بيانات المنتج وإرسالها لمراجعة الإدارة',
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.space12),
        ],
        if (scannedProduct != null) ...<Widget>[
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
                          context.tr('Product Found', 'تم العثور على المنتج'),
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
                        style: AppTextStyles.tabular(
                          AppTextStyles.bodySmall.copyWith(color: secondaryText),
                        ),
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
                        color: neutralBg,
                        borderRadius: AppRadius.thumbnailBorderRadius,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        scannedProduct.item.emoji,
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            scannedProduct.item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.titleSmall.copyWith(
                              color: colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            scannedProduct.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: secondaryText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 6,
                            runSpacing: 2,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              Text(
                                '${scannedProduct.item.calories} ${context.tr('kcal', 'سعرة')}',
                                style: AppTextStyles.tabular(
                                  AppTextStyles.labelChip.copyWith(
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                              ),
                              Text(
                                '•',
                                style: TextStyle(
                                  color: secondaryText,
                                  fontSize: 10,
                                ),
                              ),
                              Text(
                                context.tr(
                                  '${scannedProduct.item.proteinGrams.round()}g Protein',
                                  '${scannedProduct.item.proteinGrams.round()} جم بروتين',
                                ),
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
                      context.tr(
                        'Use This Scanned Item',
                        'استخدام هذا المنتج الممسوح',
                      ),
                      style: AppTextStyles.labelButton.copyWith(
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ] else if (widget.notFoundBarcode == null) ...<Widget>[
          SehatiCard(
            padding: AppSpacing.cardPadding,
            child: Row(
              children: <Widget>[
                const Icon(
                  Icons.qr_code_2_rounded,
                  color: AppColors.primary,
                  size: 28,
                ),
                const SizedBox(width: AppSpacing.space12),
                Expanded(
                  child: Text(
                    context.tr(
                      'Align a barcode inside the frame or enter digits above to search SEHATI verified products.',
                      'ضع الباركود داخل الإطار أو اكتب الرقم بالأعلى للبحث في منتجات SEHATI المعتمدة.',
                    ),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: secondaryText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (widget.onRequestMissingProduct != null &&
            widget.notFoundBarcode == null) ...<Widget>[
          const SizedBox(height: AppSpacing.space8),
          TextButton.icon(
            onPressed: widget.onRequestMissingProduct,
            icon: const Icon(Icons.add_box_outlined, size: 18),
            label: Text(
              context.tr(
                'Missing a packaged product? Submit request to SEHATI',
                'منتج غير موجود؟ أرسل طلب إضافته لـ SEHATI',
              ),
            ),
          ),
        ],
        if (widget.mySubmissions.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.space12),
          SehatiCard(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  context.tr(
                    'My Submitted Products',
                    'منتجاتي المرسلة للمراجعة',
                  ),
                  style: AppTextStyles.titleSmall.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.space8),
                for (final UserProductSubmissionSummary sub
                    in widget.mySubmissions.take(5))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                sub.productName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.labelButton.copyWith(
                                  color: colorScheme.onSurface,
                                ),
                              ),
                              Text(
                                <String>[
                                  if (sub.barcode != null &&
                                      sub.barcode!.isNotEmpty)
                                    sub.barcode!,
                                  '${sub.calories} kcal',
                                  if (sub.reviewNotes != null &&
                                      sub.reviewNotes!.isNotEmpty)
                                    sub.reviewNotes!,
                                ].join(' • '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        _SubmissionStatusPill(status: sub.status),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _SubmissionStatusPill extends StatelessWidget {
  const _SubmissionStatusPill({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final bool isApproved = status == 'approved';
    final bool isRejected = status == 'rejected';
    final Color bg = isApproved
        ? AppColors.primaryContainer
        : isRejected
            ? AppColors.errorContainer
            : AppColors.warningContainer;
    final Color fg = isApproved
        ? AppColors.primaryDark
        : isRejected
            ? AppColors.error
            : AppColors.warning;
    final String label = isApproved
        ? context.tr('Approved', 'مقبول')
        : isRejected
            ? context.tr('Rejected', 'مرفوض')
            : context.tr('Pending', 'قيد المراجعة');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.pillBorderRadius,
      ),
      child: Text(
        label,
        style: AppTextStyles.labelSmall.copyWith(
          color: fg,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
