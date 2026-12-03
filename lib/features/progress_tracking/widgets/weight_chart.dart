import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/progress_mock_data.dart';
import 'pt_colors.dart';

/// White card holding current/target weight, the trajectory chart, legend and
/// the uncertainty-margin chip.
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: PtColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Current Weight',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: PtColors.body)),
                  const SizedBox(height: 2),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: currentWeight.toStringAsFixed(1),
                          style: const TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.w700,
                              color: PtColors.ink,
                              height: 1.15),
                        ),
                        const TextSpan(
                          text: ' kg',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: PtColors.body),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_awesome,
                          size: 14, color: PtColors.indigo),
                      SizedBox(width: 4),
                      Text('Target',
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: PtColors.indigo)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: targetWeight.toStringAsFixed(1),
                          style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: PtColors.ink),
                        ),
                        const TextSpan(
                          text: ' kg',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: PtColors.body),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 200,
            width: double.infinity,
            child: CustomPaint(painter: WeightChartPainter(data)),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(top: 3),
                decoration: const BoxDecoration(
                    color: PtColors.primary, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Flexible(
                flex: 3,
                child: Text('Actual (${data.pastLabel})',
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: PtColors.ink)),
              ),
              const SizedBox(width: 12),
              Container(
                width: 10,
                height: 2,
                margin: const EdgeInsets.only(top: 7),
                color: PtColors.indigo,
              ),
              const SizedBox(width: 6),
              Flexible(
                flex: 4,
                child: Text('AI Forecast (−$deficit kcal/d)',
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: PtColors.indigo)),
              ),
              const SizedBox(width: 12),
              Flexible(
                flex: 1,
                child: Text(endDateLabel,
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: PtColors.ink)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            decoration: BoxDecoration(
              color: PtColors.lavenderSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.blur_on, size: 16, color: PtColors.muted),
                  SizedBox(width: 6),
                  Text('Uncertainty Margin: ',
                      style: TextStyle(fontSize: 12, color: PtColors.muted)),
                  Text('±0.4 kg metabolic variance',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: PtColors.ink)),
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

  static const _gridFractions = [0.084, 0.364, 0.644, 0.924];
  static const _gridLabels = ['65 kg', '63 kg', '61 kg', '58 kg'];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Dashed grid + y labels.
    final gridPaint = Paint()
      ..color = PtColors.grid
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < _gridFractions.length; i++) {
      final y = _gridFractions[i] * h;
      _dashLine(canvas, Offset(0, y), Offset(w, y), gridPaint, 4, 4);
      final tp = TextPainter(
        text: TextSpan(
          text: _gridLabels[i],
          style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: PtColors.muted),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, y - tp.height - 1));
    }

    final pts = data.actual.map((o) => Offset(o.dx * w, o.dy * h)).toList();
    final end = Offset(data.forecastEnd.dx * w, data.forecastEnd.dy * h);
    final last = pts.last;

    // Forecast path (quadratic with a slight sag).
    final mid = Offset((last.dx + end.dx) / 2,
        (last.dy + end.dy) / 2 + data.forecastBend * h);
    final forecast = Path()
      ..moveTo(last.dx, last.dy)
      ..quadraticBezierTo(mid.dx, mid.dy, end.dx, end.dy);

    // Uncertainty band around the forecast.
    final metric = forecast.computeMetrics().first;
    const steps = 28;
    final band = 0.05 * h;
    final upper = <Offset>[];
    final lower = <Offset>[];
    for (var i = 0; i <= steps; i++) {
      final t = metric.getTangentForOffset(metric.length * i / steps)!;
      upper.add(t.position.translate(0, -band));
      lower.add(t.position.translate(0, band));
    }
    final bandPath = Path()..moveTo(upper.first.dx, upper.first.dy);
    for (final p in upper.skip(1)) {
      bandPath.lineTo(p.dx, p.dy);
    }
    for (final p in lower.reversed) {
      bandPath.lineTo(p.dx, p.dy);
    }
    bandPath.close();
    canvas.drawPath(
      bandPath,
      Paint()..color = const Color(0x144749BE),
    );

    // Dashed forecast line.
    final forecastPaint = Paint()
      ..color = PtColors.indigo
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    _dashPath(canvas, forecast, forecastPaint, 6, 5);

    // Actual (smooth) line.
    final actualPaint = Paint()
      ..color = PtColors.primary
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(_smooth(pts), actualPaint);

    // Markers.
    for (var i = 0; i < pts.length; i++) {
      final isLast = i == pts.length - 1;
      if (isLast) {
        canvas.drawCircle(pts[i], 8,
            Paint()..color = const Color(0x33006B4B));
        canvas.drawCircle(pts[i], 6, Paint()..color = PtColors.primary);
      } else {
        canvas.drawCircle(pts[i], 6, Paint()..color = Colors.white);
        canvas.drawCircle(
          pts[i],
          5.2,
          Paint()
            ..color = PtColors.primary
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.6,
        );
      }
    }
    canvas.drawCircle(end, 6, Paint()..color = Colors.white);
    canvas.drawCircle(
      end,
      5,
      Paint()
        ..color = PtColors.indigo
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6,
    );
  }

  Path _smooth(List<Offset> pts) {
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 0; i < pts.length - 1; i++) {
      final p0 = i == 0 ? pts[i] : pts[i - 1];
      final p1 = pts[i];
      final p2 = pts[i + 1];
      final p3 = i + 2 < pts.length ? pts[i + 2] : p2;
      final c1 = p1 + (p2 - p0) / 6;
      final c2 = p2 - (p3 - p1) / 6;
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
    return path;
  }

  void _dashLine(
      Canvas c, Offset a, Offset b, Paint p, double dash, double gap) {
    final total = (b - a).distance;
    final dir = (b - a) / total;
    var d = 0.0;
    while (d < total) {
      final s = a + dir * d;
      final e = a + dir * math.min(d + dash, total);
      c.drawLine(s, e, p);
      d += dash + gap;
    }
  }

  void _dashPath(Canvas c, Path path, Paint p, double dash, double gap) {
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        c.drawPath(m.extractPath(d, math.min(d + dash, m.length)), p);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant WeightChartPainter old) => old.data != data;
}
