import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/localization/app_localizations.dart';
import '../localization/watch_strings.dart';
import '../providers/watch_providers.dart';

class WatchSettingsScreen extends ConsumerWidget {
  const WatchSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final HealthStoreState health = ref.watch(healthStoreControllerProvider);
    final BleState ble = ref.watch(bleControllerProvider);
    final HealthStoreController healthController = ref.read(
      healthStoreControllerProvider.notifier,
    );
    final Locale locale = AppLocaleController.locale;
    final WatchStrings strings = WatchStrings.of(context);
    final ThemeData theme = Theme.of(context);

    String permissionStatus;
    switch (health.access) {
      case HealthAccessStatus.granted:
        permissionStatus = strings.text('granted');
      case HealthAccessStatus.denied:
        permissionStatus = strings.text('notGranted');
      case HealthAccessStatus.needsInstall:
        permissionStatus = strings.text('healthConnectMissing');
      case HealthAccessStatus.unavailable:
        permissionStatus = strings.text('healthUnavailable');
      case HealthAccessStatus.unknown:
        permissionStatus = strings.text('notGranted');
    }

    return Scaffold(
      appBar: AppBar(title: Text(strings.text('settings'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          Text(
            strings.text('connectedSources'),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: Icon(
                Icons.health_and_safety_outlined,
                color: theme.colorScheme.primary,
              ),
              title: Text(strings.text('healthStore')),
              subtitle: Text(permissionStatus),
              trailing: Icon(
                health.access == HealthAccessStatus.granted
                    ? Icons.check_circle_rounded
                    : Icons.info_outline_rounded,
                color: health.access == HealthAccessStatus.granted
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: Icon(
                Icons.bluetooth_rounded,
                color: theme.colorScheme.primary,
              ),
              title: Text(strings.text('bluetooth')),
              subtitle: Text(
                ble.isConnected
                    ? '${strings.text('connected')}: ${ble.deviceName}'
                    : strings.text('noHealthStoreConnection'),
              ),
              trailing: Icon(
                ble.isConnected
                    ? Icons.check_circle_rounded
                    : Icons.link_off_rounded,
                color: ble.isConnected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          if (health.access == HealthAccessStatus.needsInstall) ...<Widget>[
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: healthController.installHealthConnect,
              icon: const Icon(Icons.download_for_offline_outlined),
              label: Text(strings.text('installHealthConnect')),
            ),
          ],
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: health.isLoading
                ? null
                : healthController.requestPermissions,
            icon: const Icon(Icons.lock_open_rounded),
            label: Text(strings.text('reRequest')),
          ),
          if (health.error.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              health.error,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
          const SizedBox(height: 24),
          Text(
            strings.text('language'),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: <ButtonSegment<String>>[
              ButtonSegment<String>(
                value: 'ar',
                label: Text(strings.text('arabic')),
              ),
              ButtonSegment<String>(
                value: 'en',
                label: Text(strings.text('english')),
              ),
            ],
            selected: <String>{locale.languageCode},
            onSelectionChanged: (Set<String> selected) {
              AppLocaleController.setLocale(Locale(selected.first));
            },
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                strings.text('healthBatteryNote'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
