import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/food_scanner_mock_data.dart';

/// Interactive AR-style camera viewfinder with live reticle, scan laser, and tags.
class ScannerViewfinder extends StatefulWidget {
  const ScannerViewfinder({
    required this.activeMeal,
    this.capturedImageBytes,
    required this.isFlashOn,
    required this.showShutterFlash,
    required this.onToggleFlash,
    super.key,
  });

  final ScannerPresetMeal activeMeal;
  final Uint8List? capturedImageBytes;
  final bool isFlashOn;
  final bool showShutterFlash;
  final VoidCallback onToggleFlash;

  @override
  State<ScannerViewfinder> createState() => _ScannerViewfinderState();
}

class _ScannerViewfinderState extends State<ScannerViewfinder>
    with SingleTickerProviderStateMixin {
  static const Color _reticleMint = Color(0xFF68DBA9);
  late final AnimationController _scanController;

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(AppRadius.lg),
      ),
      child: Container(
        width: double.infinity,
        height: 430.0,
        decoration: const BoxDecoration(
          color: AppColors.textPrimary,
          boxShadow: AppShadows.level2,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            // Meal background preview with smooth cross-fade
            AnimatedSwitcher(
              duration: AppConstants.mediumAnimation,
              child: widget.capturedImageBytes != null
                  ? Image.memory(
                      widget.capturedImageBytes!,
                      key: ValueKey<int>(widget.capturedImageBytes.hashCode),
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    )
                  : Image.asset(
                widget.activeMeal.imageAssetPath,
                key: ValueKey<String>(widget.activeMeal.imageAssetPath),
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                errorBuilder: (
                  BuildContext context,
                  Object error,
                  StackTrace? stackTrace,
                ) {
                  return Container(
                    color: const Color(0xFF1E293B),
                    child: const Center(
                      child: Icon(
                        Icons.restaurant_rounded,
                        size: 56.0,
                        color: _reticleMint,
                      ),
                    ),
                  );
                },
              ),
            ),

            // Top and bottom legibility scrim
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    Color(0x990F172A),
                    Colors.transparent,
                    Colors.transparent,
                    Color(0xCC0F172A),
                  ],
                  stops: <double>[0.0, 0.25, 0.65, 1.0],
                ),
              ),
            ),

            // Active scanning laser line
            AnimatedBuilder(
              animation: _scanController,
              builder: (BuildContext context, Widget? child) {
                return Align(
                  alignment: Alignment(0.0, -0.78 + (_scanController.value * 1.56)),
                  child: child,
                );
              },
              child: Container(
                height: 3.0,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: <Color>[
                      Colors.transparent,
                      _reticleMint.withValues(alpha: 0.9),
                      Colors.transparent,
                    ],
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: _reticleMint.withValues(alpha: 0.55),
                      blurRadius: 10.0,
                      spreadRadius: 1.0,
                    ),
                  ],
                ),
              ),
            ),

            // Main HUD & Reticle layout
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenMargin,
                AppSpacing.space12,
                AppSpacing.screenMargin,
                AppSpacing.space16,
              ),
              child: Column(
                children: <Widget>[
                  // Top HUD bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space12,
                          vertical: 6.0,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xD91E293B),
                          borderRadius: AppRadius.pillBorderRadius,
                          boxShadow: AppShadows.level1,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const _PulsingDot(color: _reticleMint, size: 8.0),
                            const SizedBox(width: 6.0),
                            Text(
                              'AI Vision v2.4 Active',
                              style: AppTextStyles.labelChip.copyWith(
                                color: AppColors.onPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Material(
                        color: widget.isFlashOn
                            ? const Color(0xD91E293B)
                            : AppColors.primaryContainer,
                        shape: const CircleBorder(),
                        elevation: 2.0,
                        child: InkWell(
                          onTap: widget.onToggleFlash,
                          customBorder: const CircleBorder(),
                          child: SizedBox(
                            width: 40.0,
                            height: 40.0,
                            child: Icon(
                              widget.isFlashOn
                                  ? Icons.flash_on_rounded
                                  : Icons.flash_off_rounded,
                              size: 20.0,
                              color: widget.isFlashOn
                                  ? AppColors.onPrimary
                                  : AppColors.primaryDark,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Central AR Reticle & Floating Food Tags
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.space8,
                        vertical: AppSpacing.space12,
                      ),
                      child: Stack(
                        children: <Widget>[
                          // 4 Glowing Corner Brackets
                          const Positioned.fill(
                            child: CustomPaint(
                              painter: _ReticleBracketsPainter(
                                color: _reticleMint,
                              ),
                            ),
                          ),

                          // Dynamic Floating Tags
                          Positioned.fill(
                            child: AnimatedSwitcher(
                              duration: AppConstants.mediumAnimation,
                              child: Stack(
                                key: ValueKey<String>(widget.activeMeal.id),
                                children: widget.activeMeal.detectionTags
                                    .map(_buildPositionedTag)
                                    .toList(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Bottom Live Calorie Realtime Tally HUD
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space12,
                          vertical: 6.0,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xB30F172A),
                          borderRadius: AppRadius.pillBorderRadius,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(
                              Icons.check_circle_outline_rounded,
                              size: 16.0,
                              color: _reticleMint,
                            ),
                            const SizedBox(width: 6.0),
                            Text(
                              '${widget.activeMeal.detectionTags.length} components locked',
                              style: AppTextStyles.labelChip.copyWith(
                                color: AppColors.onPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space12,
                          vertical: 6.0,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xB30F172A),
                          borderRadius: AppRadius.pillBorderRadius,
                        ),
                        child: RichText(
                          text: TextSpan(
                            children: <InlineSpan>[
                              TextSpan(
                                text: '~${widget.activeMeal.totalCalories}',
                                style: AppTextStyles.tabular(
                                  AppTextStyles.titleSmall,
                                ).copyWith(
                                  color: _reticleMint,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              TextSpan(
                                text: ' kcal total',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.onPrimary
                                      .withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Shutter Flash Effect Overlay
            IgnorePointer(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 180),
                opacity: widget.showShutterFlash ? 0.88 : 0.0,
                child: const ColoredBox(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPositionedTag(ScannerDetectionTag tag) {
    final Alignment alignment = switch (tag.alignment) {
      DetectionTagAlignment.topRight => const Alignment(0.95, -0.72),
      DetectionTagAlignment.topCenter => const Alignment(0.0, -0.58),
      DetectionTagAlignment.midLeft => const Alignment(-0.95, 0.05),
      DetectionTagAlignment.bottomLeft => const Alignment(-0.88, 0.56),
      DetectionTagAlignment.bottomCenter => const Alignment(0.0, 0.82),
    };

    return Align(
      alignment: alignment,
      child: _DetectionTagCard(tag: tag),
    );
  }
}

class _DetectionTagCard extends StatelessWidget {
  const _DetectionTagCard({required this.tag});

  final ScannerDetectionTag tag;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 230.0),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space12,
        vertical: 7.0,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.94),
        borderRadius: AppRadius.thumbnailBorderRadius,
        border: Border(
          left: BorderSide(color: tag.accentColor, width: 3.0),
        ),
        boxShadow: AppShadows.level2,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (tag.isPulsing)
            _PulsingDot(color: tag.accentColor, size: 6.0)
          else
            Container(
              width: 6.0,
              height: 6.0,
              decoration: BoxDecoration(
                color: tag.accentColor,
                shape: BoxShape.circle,
              ),
            ),
          const SizedBox(width: 7.0),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  tag.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelChip.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  tag.details,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PulsingDot extends StatefulWidget {
  const _PulsingDot({
    required this.color,
    required this.size,
  });

  final Color color;
  final double size;

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.45, end: 1.0).animate(_controller),
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          color: widget.color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _ReticleBracketsPainter extends CustomPainter {
  const _ReticleBracketsPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const double arm = 26.0;
    const double radius = 10.0;
    const double inset = 6.0;

    final Paint glowPaint = Paint()
      ..color = color.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7.0
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0);

    final Paint strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    final double left = inset;
    final double top = inset;
    final double right = size.width - inset;
    final double bottom = size.height - inset;

    final Path path = Path()
      // Top-left
      ..moveTo(left, top + arm)
      ..lineTo(left, top + radius)
      ..quadraticBezierTo(left, top, left + radius, top)
      ..lineTo(left + arm, top)
      // Top-right
      ..moveTo(right - arm, top)
      ..lineTo(right - radius, top)
      ..quadraticBezierTo(right, top, right, top + radius)
      ..lineTo(right, top + arm)
      // Bottom-right
      ..moveTo(right, bottom - arm)
      ..lineTo(right, bottom - radius)
      ..quadraticBezierTo(right, bottom, right - radius, bottom)
      ..lineTo(right - arm, bottom)
      // Bottom-left
      ..moveTo(left + arm, bottom)
      ..lineTo(left + radius, bottom)
      ..quadraticBezierTo(left, bottom, left, bottom - radius)
      ..lineTo(left, bottom - arm);

    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _ReticleBracketsPainter oldDelegate) =>
      oldDelegate.color != color;
}
