import 'dart:async';
import 'dart:io';

import 'package:health/health.dart';

import '../../domain/models/health_sample.dart';
import '../../domain/models/watch_data_source.dart';

class HealthStoreSource implements WatchDataSource {
  HealthStoreSource({Health? health}) : _health = health ?? Health();

  static const Duration refreshInterval = Duration(seconds: 60);
  static const List<HealthDataType> _types = <HealthDataType>[
    HealthDataType.STEPS,
    HealthDataType.HEART_RATE,
    HealthDataType.ACTIVE_ENERGY_BURNED,
    HealthDataType.DISTANCE_DELTA,
    HealthDataType.SLEEP_SESSION,
  ];

  final Health _health;
  bool _configured = false;
  bool _disposed = false;
  bool needsHealthConnectInstall = false;
  bool healthConnectUnavailable = false;

  Future<void> _ensureConfigured() async {
    if (_configured) return;
    await _health.configure();
    _configured = true;
  }

  Future<HealthConnectSdkStatus?> _checkHealthConnect() async {
    if (!Platform.isAndroid) return null;

    final HealthConnectSdkStatus? status = await _health
        .getHealthConnectSdkStatus();
    needsHealthConnectInstall =
        status == HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired;
    healthConnectUnavailable =
        status == null || status == HealthConnectSdkStatus.sdkUnavailable;
    return status;
  }

  @override
  Future<bool> requestPermissions() async {
    if (_disposed) throw StateError('HealthStoreSource is disposed.');
    await _ensureConfigured();

    final HealthConnectSdkStatus? status = await _checkHealthConnect();
    if (Platform.isAndroid && status != HealthConnectSdkStatus.sdkAvailable) {
      return false;
    }

    final bool requested = await _health.requestAuthorization(_types);
    if (!requested) return false;
    if (!Platform.isAndroid) return true;

    for (final HealthDataType type in _types) {
      if (await _health.hasPermissions(<HealthDataType>[type]) == true) {
        return true;
      }
    }
    return false;
  }

  Future<List<HealthSample>> refresh() async {
    if (_disposed) throw StateError('HealthStoreSource is disposed.');
    await _ensureConfigured();

    final HealthConnectSdkStatus? status = await _checkHealthConnect();
    if (Platform.isAndroid && status != HealthConnectSdkStatus.sdkAvailable) {
      throw StateError(
        needsHealthConnectInstall
            ? 'Health Connect needs to be installed or updated.'
            : 'Health Connect is unavailable on this device or profile.',
      );
    }

    final DateTime now = DateTime.now();
    final DateTime startOfDay = DateTime(now.year, now.month, now.day);
    final DateTime heartRateWindow = now.subtract(const Duration(hours: 24));

    final int steps = await _health.getTotalStepsInInterval(startOfDay, now);
    final List<HealthDataPoint> activityPoints = await _health
        .getHealthDataFromTypes(
          types: <HealthDataType>[
            HealthDataType.ACTIVE_ENERGY_BURNED,
            HealthDataType.DISTANCE_DELTA,
          ],
          startTime: startOfDay,
          endTime: now,
          preferredUnits: const <HealthDataType, HealthDataUnit>{
            HealthDataType.ACTIVE_ENERGY_BURNED: HealthDataUnit.KILOCALORIE,
            HealthDataType.DISTANCE_DELTA: HealthDataUnit.METER,
          },
        );
    final List<HealthDataPoint> recoveryPoints = await _health
        .getHealthDataFromTypes(
          types: <HealthDataType>[
            HealthDataType.HEART_RATE,
            HealthDataType.SLEEP_SESSION,
          ],
          startTime: heartRateWindow,
          endTime: now,
          preferredUnits: const <HealthDataType, HealthDataUnit>{
            HealthDataType.HEART_RATE: HealthDataUnit.BEATS_PER_MINUTE,
          },
        );

    double sum(HealthDataType type) => activityPoints
        .where((HealthDataPoint point) => point.type == type)
        .fold<double>(
          0,
          (double total, HealthDataPoint point) => total + _numericValue(point),
        );

    final List<HealthSample> samples = <HealthSample>[
      HealthSample(
        metric: HealthMetric.steps,
        value: steps.toDouble(),
        timestamp: now,
        source: 'Health Store',
      ),
      HealthSample(
        metric: HealthMetric.activeCalories,
        value: sum(HealthDataType.ACTIVE_ENERGY_BURNED),
        timestamp: now,
        source: 'Health Store',
      ),
      HealthSample(
        metric: HealthMetric.distance,
        value: sum(HealthDataType.DISTANCE_DELTA),
        timestamp: now,
        source: 'Health Store',
      ),
    ];

    final Iterable<HealthDataPoint> heartRatePoints = recoveryPoints.where(
      (HealthDataPoint point) => point.type == HealthDataType.HEART_RATE,
    );
    for (final HealthDataPoint point in heartRatePoints) {
      samples.add(
        HealthSample(
          metric: HealthMetric.heartRate,
          value: _numericValue(point),
          timestamp: point.dateTo,
          source: point.sourceName.isEmpty ? 'Health Store' : point.sourceName,
        ),
      );
    }

    final double sleepHours = recoveryPoints
        .where(
          (HealthDataPoint point) => point.type == HealthDataType.SLEEP_SESSION,
        )
        .fold<double>(0, (double total, HealthDataPoint point) {
          final int durationSeconds = point.dateTo
              .difference(point.dateFrom)
              .inSeconds;
          if (durationSeconds > 0) return total + durationSeconds / 3600;

          final double minutes = _numericValue(point);
          return total + minutes / 60;
        });
    samples.add(
      HealthSample(
        metric: HealthMetric.sleep,
        value: sleepHours,
        timestamp: now,
        source: 'Health Store',
      ),
    );
    return samples;
  }

  double _numericValue(HealthDataPoint point) {
    final HealthValue value = point.value;
    return value is NumericHealthValue ? value.numericValue.toDouble() : 0;
  }

  Future<void> installHealthConnect() async {
    if (_disposed) throw StateError('HealthStoreSource is disposed.');
    await _ensureConfigured();
    await _health.installHealthConnect();
  }

  @override
  Stream<HealthSample> samples() async* {
    while (!_disposed) {
      final List<HealthSample> current = await refresh();
      for (final HealthSample sample in current) {
        yield sample;
      }
      if (!_disposed) await Future<void>.delayed(refreshInterval);
    }
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
  }
}
