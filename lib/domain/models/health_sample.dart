enum HealthMetric { steps, heartRate, activeCalories, distance, sleep, battery }

class HealthSample {
  const HealthSample({
    required this.metric,
    required this.value,
    required this.timestamp,
    required this.source,
  });

  final HealthMetric metric;
  final double value;
  final DateTime timestamp;
  final String source;
}
