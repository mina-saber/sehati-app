import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Reusable modal sheet providing live camera barcode scanning via
/// `mobile_scanner` plus manual barcode entry fallback.
class BarcodeLiveScannerSheet extends StatefulWidget {
  const BarcodeLiveScannerSheet({
    super.key,
    this.initialBarcode,
  });

  final String? initialBarcode;

  /// Opens the barcode scanner sheet and returns the scanned or entered
  /// barcode string, or `null` if cancelled.
  static Future<String?> show(
    BuildContext context, {
    String? initialBarcode,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => BarcodeLiveScannerSheet(initialBarcode: initialBarcode),
    );
  }

  @override
  State<BarcodeLiveScannerSheet> createState() =>
      _BarcodeLiveScannerSheetState();
}

class _BarcodeLiveScannerSheetState extends State<BarcodeLiveScannerSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _barcodeController;
  MobileScannerController? _scannerController;
  bool _handledScan = false;
  bool _torchOn = false;

  @override
  void initState() {
    super.initState();
    _barcodeController = TextEditingController(
      text: widget.initialBarcode ?? '',
    );
    _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
    );
  }

  @override
  void dispose() {
    _barcodeController.dispose();
    _scannerController?.dispose();
    super.dispose();
  }

  void _onBarcodeDetected(BarcodeCapture capture) {
    if (_handledScan || !mounted) return;
    for (final Barcode barcode in capture.barcodes) {
      final String raw = (barcode.rawValue ?? '').trim();
      if (raw.length >= 4) {
        _handledScan = true;
        Navigator.of(context).pop(raw);
        return;
      }
    }
  }

  Future<void> _toggleTorch() async {
    final MobileScannerController? ctrl = _scannerController;
    if (ctrl == null) return;
    try {
      await ctrl.toggleTorch();
      if (mounted) {
        setState(() => _torchOn = !_torchOn);
      }
    } catch (_) {}
  }

  Future<void> _switchCamera() async {
    final MobileScannerController? ctrl = _scannerController;
    if (ctrl == null) return;
    try {
      await ctrl.switchCamera();
    } catch (_) {}
  }

  void _submitManual() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(_barcodeController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenMargin,
        AppSpacing.space4,
        AppSpacing.screenMargin,
        bottomInset + AppSpacing.space24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        context.tr(
                          'Scan Product Barcode',
                          'امسح باركود المنتج',
                        ),
                        style: AppTextStyles.headlineMedium.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        context.tr(
                          'Point camera at EAN/UPC barcode or type it below.',
                          'وجّه الكاميرا نحو الباركود أو اكتبه يدوياً بالأسفل.',
                        ),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _toggleTorch,
                  tooltip: context.tr('Toggle Flashlight', 'تشغيل الفلاش'),
                  icon: Icon(
                    _torchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                    color: _torchOn ? AppColors.primary : colors.onSurface,
                  ),
                ),
                IconButton(
                  onPressed: _switchCamera,
                  tooltip: context.tr('Switch Camera', 'تبديل الكاميرا'),
                  icon: Icon(
                    Icons.cameraswitch_outlined,
                    color: colors.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.space12),
            ClipRRect(
              borderRadius: AppRadius.cardBorderRadius,
              child: SizedBox(
                height: 220,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    MobileScanner(
                      controller: _scannerController,
                      onDetect: _onBarcodeDetected,
                      placeholderBuilder: (_) => Container(
                        color: Colors.black87,
                        alignment: Alignment.center,
                        child: const CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      ),
                      errorBuilder: (_, MobileScannerException error) =>
                          Container(
                        color: Colors.black87,
                        padding: const EdgeInsets.all(AppSpacing.space16),
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(
                              Icons.videocam_off_outlined,
                              color: Colors.white70,
                              size: 32,
                            ),
                            const SizedBox(height: AppSpacing.space8),
                            Text(
                              context.tr(
                                'Camera preview unavailable (${error.errorCode.name}). Use manual barcode lookup below.',
                                'معاينة الكاميرا غير متاحة. استخدم إدخال الباركود اليدوي بالأسفل.',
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
                    IgnorePointer(
                      child: Center(
                        child: Container(
                          width: 220,
                          height: 112,
                          decoration: BoxDecoration(
                            borderRadius: AppRadius.thumbnailBorderRadius,
                            border: Border.all(
                              color: AppColors.secondaryContainer,
                              width: 2.2,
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
            Form(
              key: _formKey,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: TextFormField(
                      controller: _barcodeController,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.search,
                      onFieldSubmitted: (_) => _submitManual(),
                      decoration: InputDecoration(
                        labelText: context.tr(
                          'EAN / UPC Barcode',
                          'رقم الباركود EAN / UPC',
                        ),
                        hintText: 'e.g. 622100000101',
                        prefixIcon: const Icon(Icons.qr_code_rounded),
                      ),
                      validator: (String? value) {
                        final String trimmed = (value ?? '').trim();
                        if (trimmed.isEmpty) {
                          return context.tr(
                            'Enter a barcode number',
                            'أدخل رقم الباركود',
                          );
                        }
                        if (!RegExp(r'^[A-Za-z0-9\-]{4,24}$')
                            .hasMatch(trimmed)) {
                          return context.tr(
                            'Enter a valid barcode (4–24 chars)',
                            'أدخل باركود صحيح (4–24 رمزاً)',
                          );
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space8),
                  SizedBox(
                    height: 54,
                    child: FilledButton.icon(
                      onPressed: _submitManual,
                      icon: const Icon(Icons.search_rounded, size: 18),
                      label: Text(context.tr('Lookup', 'بحث')),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
