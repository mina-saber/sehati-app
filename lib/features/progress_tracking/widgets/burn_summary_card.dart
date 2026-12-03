import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/progress_mock_data.dart';
import 'pt_colors.dart';

/// "Today's Dynamic Burn" card with progress ring + two mini stats.
class BurnSummaryCard extends StatelessWidget {
  const BurnSummaryCard({
    super.key,
    required this.burned,
    required this.goal,
    required this.activeMinutes,
    required this.steps,
  });

  final int burned;
  final int goal;
  final int activeMinutes;
  final int steps;

  @override
  Widget build(BuildContext context) {
    final double progress = (burned / goal).clamp(0.0, 1.0).toDouble();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: PtColors.cardShadow,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFE9FBF2)],
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "TODAY'S DYNAMIC BURN",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.8,
                        color: PtColors.body,
                      ),
                    ),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '$burned',
                              style: const TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.w700,
                                color: PtColors.primary,
                              ),
                            ),
                            TextSpan(
                              text: ' / $goal kcal',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                                color: PtColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 84,
                height: 84,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(84, 84),
                      painter: _RingPainter(progress),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.local_fire_department_outlined,
                            size: 16, color: PtColors.primary),
                        Text(
                          '${(progress * 100).round()}%',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: PtColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                  icon: Icons.timer_outlined,
                  iconBg: PtColors.mint,
                  label: 'Active Time',
                  value: Text.rich(
                    TextSpan(children: [
                      TextSpan(
                        text: '$activeMinutes',
                        style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w600,
                            color: PtColors.ink),
                      ),
                      const TextSpan(
                        text: ' mins',
                        style: TextStyle(fontSize: 13, color: PtColors.body),
                      ),
                    ]),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MiniStat(
                  icon: Icons.directions_walk,
                  iconBg: PtColors.teal,
                  label: 'Daily Steps',
                  value: Text.rich(
                    TextSpan(children: [
                      TextSpan(
                        text: formatNumber(steps),
                        style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w600,
                            color: PtColors.ink),
                      ),
                      TextSpan(
                        text: ' / ${formatNumber(mockStepsGoal)}',
                        style:
                            const TextStyle(fontSize: 13, color: PtColors.body),
                      ),
                    ]),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.icon,
    required this.iconBg,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconBg;
  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: PtColors.lavenderSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 21, color: const Color(0xFF0B3D2E)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, color: PtColors.body),
                ),
                const SizedBox(height: 2),
                DefaultTextStyle.merge(
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  child: value,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;

    // soft disc
    canvas.drawCircle(center, radius, Paint()..color = const Color(0xFFEAEBFC));
    canvas.drawCircle(
        center, radius - 14, Paint()..color = const Color(0xFFF3F3FE));

    final ringRect = Rect.fromCircle(center: center, radius: radius - 7);
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..color = const Color(0xFFE1E1FA);
    canvas.drawArc(ringRect, 0, math.pi * 2, false, track);

    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..color = PtColors.primary;
    canvas.drawArc(ringRect, -math.pi / 2, math.pi * 2 * progress, false, arc);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.progress != progress;
}
