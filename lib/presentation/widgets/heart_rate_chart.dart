import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../domain/models/health_sample.dart';
import '../localization/watch_strings.dart';

class HeartRateChart extends StatelessWidget {
  const HeartRateChart({required this.samples, super.key});

  final List<HealthSample> samples;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final DateTime now = DateTime.now();
    final List<HealthSample> recent =
        samples
            .where(
              (HealthSample sample) =>
                  now.difference(sample.timestamp) <=
                  const Duration(seconds: 60),
            )
            .toList()
          ..sort(
            (HealthSample a, HealthSample b) =>
                a.timestamp.compareTo(b.timestamp),
          );
    final List<FlSpot> spots = recent
        .map(
          (HealthSample sample) => FlSpot(
            sample.timestamp.difference(now).inMilliseconds / 1000,
            sample.value,
          ),
        )
        .toList(growable: false);
    final double minimumHeartRate = recent.isEmpty
        ? 40
        : recent
                  .map((HealthSample sample) => sample.value)
                  .reduce((double a, double b) => a < b ? a : b) -
              8;
    final double maximumHeartRate = recent.isEmpty
        ? 160
        : recent
                  .map((HealthSample sample) => sample.value)
                  .reduce((double a, double b) => a > b ? a : b) +
              8;

    return Semantics(
      label: WatchStrings.of(context).text('last60seconds'),
      child: LineChart(
        LineChartData(
          minX: -60,
          maxX: 0,
          minY: minimumHeartRate,
          maxY: maximumHeartRate,
          titlesData: const FlTitlesData(show: false),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 20,
            getDrawingHorizontalLine: (double value) => FlLine(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          lineTouchData: const LineTouchData(enabled: false),
          lineBarsData: <LineChartBarData>[
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: theme.colorScheme.primary,
              barWidth: 3,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: theme.colorScheme.primary.withValues(alpha: 0.12),
              ),
            ),
          ],
        ),
        duration: const Duration(milliseconds: 250),
      ),
    );
  }
}
