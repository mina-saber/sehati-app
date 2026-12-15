import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../domain/models/health_sample.dart';
import '../localization/watch_strings.dart';
import '../providers/watch_providers.dart';
import '../widgets/health_metric_card.dart';

class WatchDashboardScreen extends ConsumerWidget {
  const WatchDashboardScreen({required this.onOpenDevices, super.key});

  final VoidCallback onOpenDevices;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final HealthStoreState health = ref.watch(healthStoreControllerProvider);
    final BleState ble = ref.watch(bleControllerProvider);
    final HealthStoreController healthController = ref.read(
      healthStoreControllerProvider.notifier,
    );
    final WatchStrings strings = WatchStrings.of(context);
    final ThemeData theme = Theme.of(context);
    final List<HealthSample> allHeartRates =
        <HealthSample>[...health.heartRates, ...ble.heartRates]..sort(
          (HealthSample a, HealthSample b) =>
              a.timestamp.compareTo(b.timestamp),
        );
    final double? currentHeartRate = ble.isConnected
        ? ble.currentHeartRate
        : (health.heartRates.isEmpty ? null : health.heartRates.last.value);
    final List<double> heartValues = allHeartRates
        .map((HealthSample sample) => sample.value)
        .toList(growable: false);
    final double? minimumHeartRate = heartValues.isEmpty
        ? null
        : heartValues.reduce(_minimum);
    final double? maximumHeartRate = heartValues.isEmpty
        ? null
        : heartValues.reduce(_maximum);
    final String heartRateSource = ble.isConnected
        ? ble.deviceName
        : health.heartRates.isNotEmpty
        ? health.heartRates.last.source
        : strings.text('healthStoreSource');
    final double? battery = ble.batteryLevel;
    final String batterySource = battery == null ? '—' : ble.deviceName;

    return Scaffold(
      appBar: AppBar(title: Text(strings.text('dashboard'))),
      body: RefreshIndicator(
        onRefresh: healthController.refresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: <Widget>[
            if (health.access == HealthAccessStatus.unknown ||
                health.access == HealthAccessStatus.denied)
              _HealthNotice(
                icon: Icons.health_and_safety_outlined,
                title: strings.text('healthStore'),
                message: health.error.isEmpty
                    ? strings.text('permissionsDenied')
                    : health.error,
                buttonLabel: strings.text('grantPermissions'),
                onPressed: healthController.requestPermissions,
              ),
            if (health.access == HealthAccessStatus.needsInstall)
              _HealthNotice(
                icon: Icons.download_for_offline_outlined,
                title: strings.text('healthConnectMissing'),
                message: strings.text('syncHint'),
                buttonLabel: strings.text('installHealthConnect'),
                onPressed: () => healthController.installHealthConnect(),
              ),
            if (health.access == HealthAccessStatus.unavailable)
              _HealthNotice(
                icon: Icons.info_outline_rounded,
                title: strings.text('healthUnavailable'),
                message: strings.text('syncHint'),
              ),
            if (health.error.isNotEmpty &&
                health.access == HealthAccessStatus.granted)
              _HealthNotice(
                icon: Icons.error_outline_rounded,
                title: strings.text('healthLoadFailed'),
                message: health.error,
                buttonLabel: strings.text('refresh'),
                onPressed: healthController.refresh,
              ),
            if (health.access == HealthAccessStatus.granted &&
                !health.isLoading &&
                _hasNoHealthData(health))
              _HealthNotice(
                icon: Icons.sync_problem_rounded,
                title: strings.text('noData'),
                message: strings.text('syncHint'),
              ),
            if (health.isLoading)
              const Padding(
                padding: EdgeInsets.only(bottom: 14),
                child: LinearProgressIndicator(),
              ),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    strings.text('today'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  DateFormat.yMMMd(Localizations.localeOf(context).languageCode)
                      .format(DateTime.now()),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double width = (constraints.maxWidth - 12) / 2;
                final double steps = health.metrics[HealthMetric.steps] ?? 0;
                final double calories =
                    health.metrics[HealthMetric.activeCalories] ?? 0;
                final double distance =
                    health.metrics[HealthMetric.distance] ?? 0;
                final double sleep = health.metrics[HealthMetric.sleep] ?? 0;
                final double distanceValue = distance >= 1000
                    ? distance / 1000
                    : distance;
                final String distanceUnit = distance >= 1000
                    ? 'km'
                    : strings.text('meters');

                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: <Widget>[
                    SizedBox(
                      width: width,
                      child: HealthMetricCard(
                        title: strings.text('steps'),
                        value: health.access == HealthAccessStatus.granted
                            ? steps
                            : null,
                        unit: strings.text('stepsUnit'),
                        source: strings.text('healthStoreSource'),
                        icon: Icons.directions_walk_rounded,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: HealthMetricCard(
                        title: strings.text('heartRate'),
                        value: currentHeartRate,
                        unit: strings.text('bpm'),
                        source: heartRateSource,
                        icon: Icons.favorite_rounded,
                        color: theme.colorScheme.error,
                        detail:
                            minimumHeartRate == null || maximumHeartRate == null
                            ? strings.text('last24h')
                            : '${strings.text('minimum')} '
                                  '${minimumHeartRate.round()}  ·  '
                                  '${strings.text('maximum')} '
                                  '${maximumHeartRate.round()}',
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: HealthMetricCard(
                        title: strings.text('calories'),
                        value: health.access == HealthAccessStatus.granted
                            ? calories
                            : null,
                        unit: strings.text('kcal'),
                        source: strings.text('healthStoreSource'),
                        icon: Icons.local_fire_department_rounded,
                        color: Colors.deepOrange,
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: HealthMetricCard(
                        title: strings.text('distance'),
                        value: health.access == HealthAccessStatus.granted
                            ? distanceValue
                            : null,
                        unit: distanceUnit,
                        source: strings.text('healthStoreSource'),
                        icon: Icons.route_rounded,
                        color: Colors.blue,
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: HealthMetricCard(
                        title: strings.text('sleep'),
                        value: health.access == HealthAccessStatus.granted
                            ? sleep
                            : null,
                        unit: strings.text('hours'),
                        source: strings.text('healthStoreSource'),
                        icon: Icons.bedtime_outlined,
                        color: Colors.deepPurple,
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: HealthMetricCard(
                        title: strings.text('battery'),
                        value: battery,
                        unit: battery == null ? '' : strings.text('percentage'),
                        source: batterySource,
                        icon: Icons.battery_5_bar_rounded,
                        color: Colors.teal,
                      ),
                    ),
                  ],
                );
              },
            ),
            if (!ble.isConnected) ...<Widget>[
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: onOpenDevices,
                icon: const Icon(Icons.bluetooth_searching_rounded),
                label: Text(strings.text('scanDevices')),
              ),
            ],
          ],
        ),
      ),
    );
  }

  bool _hasNoHealthData(HealthStoreState state) {
    final bool hasMetrics = state.metrics.values.any(
      (double value) => value > 0,
    );
    return !hasMetrics && state.heartRates.isEmpty;
  }

  double _minimum(double a, double b) => a < b ? a : b;
  double _maximum(double a, double b) => a > b ? a : b;
}

class _HealthNotice extends StatelessWidget {
  const _HealthNotice({
    required this.icon,
    required this.title,
    required this.message,
    this.buttonLabel,
    this.onPressed,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? buttonLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(icon, color: theme.colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (buttonLabel != null && onPressed != null) ...<Widget>[
              const SizedBox(height: 10),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: onPressed,
                  child: Text(buttonLabel!),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
