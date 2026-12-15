import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/ble_device.dart';
import '../localization/watch_strings.dart';
import '../providers/watch_providers.dart';

class WatchDevicesScreen extends ConsumerStatefulWidget {
  const WatchDevicesScreen({required this.onOpenLive, super.key});

  final VoidCallback onOpenLive;

  @override
  ConsumerState<WatchDevicesScreen> createState() => _WatchDevicesScreenState();
}

class _WatchDevicesScreenState extends ConsumerState<WatchDevicesScreen> {
  bool _heartRateOnly = false;
  bool _startedScan = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_startedScan) {
      _startedScan = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref.read(bleControllerProvider.notifier).startScan();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final BleState state = ref.watch(bleControllerProvider);
    final BleController controller = ref.read(bleControllerProvider.notifier);
    final WatchStrings strings = WatchStrings.of(context);
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.text('devices')),
        actions: <Widget>[
          IconButton(
            tooltip: state.isScanning
                ? strings.text('stopScan')
                : strings.text('scan'),
            onPressed: state.isScanning
                ? controller.stopScan
                : () => controller.startScan(heartRateOnly: _heartRateOnly),
            icon: Icon(state.isScanning ? Icons.stop_rounded : Icons.refresh),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
            title: Text(strings.text('hrOnly')),
            value: _heartRateOnly,
            onChanged: (bool value) {
              setState(() => _heartRateOnly = value);
              controller.startScan(heartRateOnly: value);
            },
          ),
          if (state.status == BleConnectionState.bluetoothOff)
            _InfoCard(
              icon: Icons.bluetooth_disabled_rounded,
              message: strings.text('bluetoothOff'),
            ),
          if (state.status == BleConnectionState.unsupported)
            _InfoCard(
              icon: Icons.bluetooth_disabled_rounded,
              message: strings.text('bluetoothUnsupported'),
            ),
          if (state.isConnected) ...<Widget>[
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.watch_rounded,
                  color: theme.colorScheme.primary,
                ),
                title: Text(state.deviceName),
                subtitle: Text(strings.text('connected')),
                trailing: IconButton(
                  tooltip: strings.text('disconnect'),
                  onPressed: controller.disconnect,
                  icon: const Icon(Icons.link_off_rounded),
                ),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: widget.onOpenLive,
              icon: const Icon(Icons.show_chart_rounded),
              label: Text(strings.text('live')),
            ),
          ],
          if (state.status == BleConnectionState.unsupportedServices)
            _InfoCard(
              icon: Icons.info_outline_rounded,
              message: state.message.isEmpty
                  ? strings.text('unsupportedServices')
                  : state.message,
            ),
          if (state.error.isNotEmpty)
            _InfoCard(icon: Icons.error_outline_rounded, message: state.error),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  strings.text('nearby'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (state.isScanning)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (!state.isScanning && state.devices.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Text(
                strings.text('noDevices'),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          for (final BleDeviceInfo device in state.devices)
            Card(
              child: ListTile(
                leading: Icon(
                  device.hasHeartRateService
                      ? Icons.favorite_outline_rounded
                      : Icons.bluetooth_rounded,
                  color: device.hasHeartRateService
                      ? theme.colorScheme.error
                      : theme.colorScheme.primary,
                ),
                title: Text(
                  device.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  'RSSI ${device.rssi} dBm'
                  '${device.hasHeartRateService ? '  ·  ${strings.text('heartRate')}' : ''}',
                ),
                trailing:
                    state.status == BleConnectionState.connecting &&
                        state.deviceName == device.name
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : TextButton(
                        onPressed: () => controller.connect(device),
                        child: Text(strings.text('connect')),
                      ),
              ),
            ),
          const SizedBox(height: 12),
          Text(
            strings.text('syncFromWatch'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: <Widget>[
            Icon(icon, color: theme.colorScheme.error),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }
}
