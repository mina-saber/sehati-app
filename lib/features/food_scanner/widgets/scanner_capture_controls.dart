import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';

/// Capture control row with Gallery, pulsing Shutter trigger, and Barcode button.
class ScannerCaptureControls extends StatelessWidget {
  const ScannerCaptureControls({
    required this.onGalleryTap,
    required this.onShutterTap,
    required this.onBarcodeTap,
    super.key,
  });

  final VoidCallback onGalleryTap;
  final VoidCallback onShutterTap;
  final VoidCallback onBarcodeTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.space4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: <Widget>[
          _SecondaryCaptureAction(
            icon: Icons.photo_library_outlined,
            label: 'Gallery',
            onTap: onGalleryTap,
          ),
          _ShutterButton(onTap: onShutterTap),
          _SecondaryCaptureAction(
            icon: Icons.qr_code_scanner_rounded,
            label: 'Barcode',
            onTap: onBarcodeTap,
          ),
        ],
      ),
    );
  }
}

class _SecondaryCaptureAction extends StatelessWidget {
  const _SecondaryCaptureAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.cardBorderRadius,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space8,
          vertical: AppSpacing.space4,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 48.0,
              height: 48.0,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border, width: 1.0),
                boxShadow: AppShadows.level1,
              ),
              child: Icon(
                icon,
                size: 24.0,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6.0),
            Text(
              label,
              style: AppTextStyles.labelChip.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShutterButton extends StatefulWidget {
  const _ShutterButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_ShutterButton> createState() => _ShutterButtonState();
}

class _ShutterButtonState extends State<_ShutterButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 84.0,
      height: 84.0,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          AnimatedBuilder(
            animation: _pulseController,
            builder: (BuildContext context, Widget? child) {
              final double scale = 0.92 + (_pulseController.value * 0.22);
              final double opacity = (1.0 - _pulseController.value) * 0.28;
              return Transform.scale(
                scale: scale,
                child: Container(
                  width: 76.0,
                  height: 76.0,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withValues(alpha: opacity),
                  ),
                ),
              );
            },
          ),
          Material(
            color: AppColors.surface,
            shape: const CircleBorder(),
            elevation: 4.0,
            child: InkWell(
              onTap: widget.onTap,
              customBorder: const CircleBorder(),
              child: Container(
                width: 72.0,
                height: 72.0,
                padding: const EdgeInsets.all(4.0),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border, width: 1.0),
                ),
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.photo_camera_outlined,
                    size: 32.0,
                    color: AppColors.onPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
