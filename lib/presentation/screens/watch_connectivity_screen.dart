import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../localization/watch_strings.dart';
import '../providers/watch_providers.dart';
import 'live_heart_rate_screen.dart';
import 'watch_dashboard_screen.dart';
import 'watch_devices_screen.dart';
import 'watch_onboarding_screen.dart';
import 'watch_settings_screen.dart';

class WatchConnectivityScreen extends ConsumerStatefulWidget {
  const WatchConnectivityScreen({super.key});

  @override
  ConsumerState<WatchConnectivityScreen> createState() =>
      _WatchConnectivityScreenState();
}

class _WatchConnectivityScreenState
    extends ConsumerState<WatchConnectivityScreen> {
  bool _showOnboarding = true;
  int _selectedIndex = 0;

  Future<void> _selectHealthStore() async {
    await ref.read(healthStoreControllerProvider.notifier).requestPermissions();
    if (!mounted) return;
    setState(() {
      _showOnboarding = false;
      _selectedIndex = 0;
    });
  }

  void _selectBluetooth() {
    setState(() {
      _showOnboarding = false;
      _selectedIndex = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showOnboarding) {
      return WatchOnboardingScreen(
        onHealthStore: _selectHealthStore,
        onBluetooth: _selectBluetooth,
      );
    }

    final WatchStrings strings = WatchStrings.of(context);
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      body: switch (_selectedIndex) {
        0 => WatchDashboardScreen(
          onOpenDevices: () => setState(() => _selectedIndex = 1),
        ),
        1 => WatchDevicesScreen(
          onOpenLive: () => setState(() => _selectedIndex = 2),
        ),
        2 => const LiveHeartRateScreen(),
        _ => const WatchSettingsScreen(),
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
          setState(() => _selectedIndex = index);
        },
        destinations: <NavigationDestination>[
          NavigationDestination(
            icon: const Icon(Icons.dashboard_outlined),
            selectedIcon: const Icon(Icons.dashboard_rounded),
            label: strings.text('dashboard'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.bluetooth_searching_rounded),
            selectedIcon: const Icon(Icons.bluetooth_connected_rounded),
            label: strings.text('devices'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.favorite_outline_rounded),
            selectedIcon: const Icon(Icons.favorite_rounded),
            label: strings.text('live'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings_rounded),
            label: strings.text('settings'),
          ),
        ],
        backgroundColor: theme.colorScheme.surface,
      ),
    );
  }
}
