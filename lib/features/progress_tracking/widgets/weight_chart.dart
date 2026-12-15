import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';
import '../data/progress_mock_data.dart';

/// Card holding current/target weight, trajectory chart, legend, and margin chip.
class WeightChartCard extends StatelessWidget {
  const WeightChartCard({
    super.key,
    required this.data,
    required this.currentWeight,
    required this.targetWeight,
    required this.deficit,
    required this.endDateLabel,
  });

  final WeightRangeData data;
  final double currentWeight;
  final double targetWeight;
  final int deficit;
  final String endDateLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String localizedPastLabel = context.isArabic
        ? data.pastLabel
            .replaceAll('logs', 'سجل')
            .replaceAll('days', 'يوم')
            .replaceAll('mo', 'ش')
        : data.pastLabel;

    return SehatiCard(
      padding: AppSpacing.cardPadding,
      borderRadius: AppRadius.lg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    context.tr('Current Weight', 'الوزن الحالي'),
                    style: AppTextStyles.labelMedium.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text.rich(
                    TextSpan(
                      children: <InlineSpan>[
                        TextSpan(
                          text: currentWeight.toStringAsFixed(1),
                          style: AppTextStyles.metricDisplay.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                        TextSpan(
                          text: context.tr(' kg', ' كجم'),
                          style: AppTextStyles.titleMedium.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(
                        Icons.auto_awesome,
                        size: 14,
                        color: AppColors.accentAI,
                      ),
                      const SizedBox(width: AppSpacing.space4),
                      Text(
                        context.tr('Target', 'الهدف'),
                        style: AppTextStyles.labelMedium.copyWith(
                          color: AppColors.accentAI,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space4),
                  Text.rich(
                    TextSpan(
                      children: <InlineSpan>[
                        TextSpan(
                          text: targetWeight.toStringAsFixed(1),
                          style: AppTextStyles.tabular(
                            AppTextStyles.headlineMedium.copyWith(
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                        TextSpan(
                          text: context.tr(' kg', ' كجم'),
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space20),
          SizedBox(
            height: 200,
            width: double.infinity,
            child: CustomPaint(painter: WeightChartPainter(data)),
          ),
          const SizedBox(height: AppSpacing.space12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(top: 3),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                flex: 3,
                child: Text(
                  context.tr(
                    'Actual (${data.pastLabel})',
                    'الفعلي ($localizedPastLabel)',
                  ),
                  style: AppTextStyles.labelMedium.copyWith(
                    color: colors.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.space12),
              Container(
                width: 10,
                height: 2,
                margin: const EdgeInsets.only(top: 7),
                color: AppColors.accentAI,
              ),
              const SizedBox(width: 6),
              Flexible(
                flex: 4,
                child: Text(
                  context.tr(
                    'AI Forecast (−$deficit kcal/d)',
                    'توقع AI (−$deficit سعرة/ي)',
                  ),
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.accentAI,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.space12),
              Flexible(
                flex: 1,
                child: Text(
                  endDateLabel,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: colors.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space12,
              vertical: AppSpacing.space8,
            ),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.blur_on,
                    size: 16,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    context.tr('Uncertainty Margin: ', 'هامش التغيّر: '),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    context.tr(
                      '±0.4 kg metabolic variance',
                      '±0.4 كجم تباين أيضي',
                    ),
                    style: AppTextStyles.labelChip.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class WeightChartPainter extends CustomPainter {
  WeightChartPainter(this.data);

  final WeightRangeData data;

  static const List<double> _gridFractions = <double>[0.084, 0.364, 0.644, 0.924];
  static const List<String> _gridLabels = <String>[
    '65 kg',
    '63 kg',
    '61 kg',
    '58 kg',
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final Paint gridPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < _gridFractions.length; i++) {
      final double y = _gridFractions[i] * h;
      _dashLine(canvas, Offset(0, y), Offset(w, y), gridPaint, 4, 4);
      final TextPainter tp = TextPainter(
        text: TextSpan(
          text: _gridLabels[i],
          style: AppTextStyles.labelSmall,
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, y - tp.height - 1));
    }

    final List<Offset> pts = data.actual
        .map((Offset o) => Offset(o.dx * w, o.dy * h))
        .toList();
    final Offset end = Offset(data.forecastEnd.dx * w, data.forecastEnd.dy * h);
    final Offset last = pts.last;

    final Offset mid = Offset(
      (last.dx + end.dx) / 2,
      (last.dy + end.dy) / 2 + data.forecastBend * h,
    );
    final Path forecast = Path()
      ..moveTo(last.dx, last.dy)
      ..quadraticBezierTo(mid.dx, mid.dy, end.dx, end.dy);

    final dynamic metric = forecast.computeMetrics().first;
    const int steps = 28;
    final double band = 0.05 * h;
    final List<Offset> upper = <Offset>[];
    final List<Offset> lower = <Offset>[];
    for (int i = 0; i <= steps; i++) {
      final dynamic t = metric.getTangentForOffset(metric.length * i / steps)!;
      upper.add((t.position as Offset).translate(0, -band));
      lower.add((t.position as Offset).translate(0, band));
    }
    final Path bandPath = Path()..moveTo(upper.first.dx, upper.first.dy);
    for (final Offset p in upper.skip(1)) {
      bandPath.lineTo(p.dx, p.dy);
    }
    for (final Offset p in lower.reversed) {
      bandPath.lineTo(p.dx, p.dy);
    }
    bandPath.close();
    canvas.drawPath(
      bandPath,
      Paint()..color = AppColors.accentAI.withValues(alpha: 0.1),
    );

    final Paint forecastPaint = Paint()
      ..color = AppColors.accentAI
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    _dashPath(canvas, forecast, forecastPaint, 6, 5);

    final Paint actualPaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(_smooth(pts), actualPaint);

    for (int i = 0; i < pts.length; i++) {
      final bool isLast = i == pts.length - 1;
      if (isLast) {
        canvas.drawCircle(
          pts[i],
          8,
          Paint()..color = AppColors.primary.withValues(alpha: 0.2),
        );
        canvas.drawCircle(pts[i], 6, Paint()..color = AppColors.primary);
      } else {
        canvas.drawCircle(pts[i], 6, Paint()..color = AppColors.surface);
        canvas.drawCircle(
          pts[i],
          5.2,
          Paint()
            ..color = AppColors.primary
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.6,
        );
      }
    }
    canvas.drawCircle(end, 6, Paint()..color = AppColors.surface);
    canvas.drawCircle(
      end,
      5,
      Paint()
        ..color = AppColors.accentAI
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6,
    );
  }

  Path _smooth(List<Offset> pts) {
    final Path path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (int i = 0; i < pts.length - 1; i++) {
      final Offset p0 = i == 0 ? pts[i] : pts[i - 1];
      final Offset p1 = pts[i];
      final Offset p2 = pts[i + 1];
      final Offset p3 = i + 2 < pts.length ? pts[i + 2] : p2;
      final Offset c1 = p1 + (p2 - p0) / 6;
      final Offset c2 = p2 - (p3 - p1) / 6;
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
    return path;
  }

  void _dashLine(
    Canvas c,
    Offset a,
    Offset b,
    Paint p,
    double dash,
    double gap,
  ) {
    final double total = (b - a).distance;
    final Offset dir = (b - a) / total;
    double d = 0.0;
    while (d < total) {
      final Offset s = a + dir * d;
      final Offset e = a + dir * math.min(d + dash, total);
      c.drawLine(s, e, p);
      d += dash + gap;
    }
  }

  void _dashPath(Canvas c, Path path, Paint p, double dash, double gap) {
    for (final dynamic m in path.computeMetrics()) {
      double d = 0.0;
      while (d < m.length) {
        c.drawPath(
          m.extractPath(d, math.min(d + dash, m.length as double)),
          p,
        );
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant WeightChartPainter old) => old.data != data;
}
