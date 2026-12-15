import 'health_sample.dart';

abstract interface class WatchDataSource {
  Future<bool> requestPermissions();

  Stream<HealthSample> samples();

  Future<void> dispose();
}
