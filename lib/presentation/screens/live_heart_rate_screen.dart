import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../domain/models/ble_device.dart';
import '../localization/watch_strings.dart';
import '../providers/watch_providers.dart';
import '../widgets/heart_rate_chart.dart';

class LiveHeartRateScreen extends ConsumerWidget {
  const LiveHeartRateScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final BleState state = ref.watch(bleControllerProvider);
    final WatchStrings strings = WatchStrings.of(context);
    final ThemeData theme = Theme.of(context);
    final String heartRate = state.currentHeartRate == null
        ? '—'
        : NumberFormat.decimalPattern(
            Localizations.localeOf(context).languageCode,
          ).format(state.currentHeartRate!.round());

    return Scaffold(
      appBar: AppBar(title: Text(strings.text('live'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              child: Column(
                children: <Widget>[
                  Icon(
                    Icons.favorite_rounded,
                    color: theme.colorScheme.error,
                    size: 34,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    heartRate,
                    style: theme.textTheme.displayLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.error,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                  Text(
                    strings.text('bpm'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    state.isConnected
                        ? state.deviceName
                        : strings.text('notConnected'),
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            strings.text('last60seconds'),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 220,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: HeartRateChart(samples: state.heartRates),
              ),
            ),
          ),
          if (state.message.isNotEmpty) ...<Widget>[
            const SizedBox(height: 16),
            Text(
              state.message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
          if (state.currentHeartRate == null &&
              state.status != BleConnectionState.connected) ...<Widget>[
            const SizedBox(height: 20),
            Text(
              strings.text('noHeartRate'),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
