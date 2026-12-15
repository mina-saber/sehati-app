import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/sources/ble_source.dart';
import '../../data/sources/health_store_source.dart';
import '../../domain/models/ble_device.dart';
import '../../domain/models/health_sample.dart';

enum HealthAccessStatus { unknown, granted, denied, needsInstall, unavailable }

final Provider<HealthStoreSource> healthStoreSourceProvider =
    Provider<HealthStoreSource>((Ref ref) {
      final HealthStoreSource source = HealthStoreSource();
      ref.onDispose(() => unawaited(source.dispose()));
      return source;
    });

final Provider<BleSource> bleSourceProvider = Provider<BleSource>((Ref ref) {
  final BleSource source = BleSource();
  ref.onDispose(() => unawaited(source.dispose()));
  return source;
});

final NotifierProvider<HealthStoreController, HealthStoreState>
healthStoreControllerProvider =
    NotifierProvider<HealthStoreController, HealthStoreState>(
      HealthStoreController.new,
    );

class HealthStoreState {
  const HealthStoreState({
    this.access = HealthAccessStatus.unknown,
    this.isLoading = false,
    this.metrics = const <HealthMetric, double>{},
    this.heartRates = const <HealthSample>[],
    this.error = '',
  });

  final HealthAccessStatus access;
  final bool isLoading;
  final Map<HealthMetric, double> metrics;
  final List<HealthSample> heartRates;
  final String error;

  HealthStoreState copyWith({
    HealthAccessStatus? access,
    bool? isLoading,
    Map<HealthMetric, double>? metrics,
    List<HealthSample>? heartRates,
    String? error,
  }) {
    return HealthStoreState(
      access: access ?? this.access,
      isLoading: isLoading ?? this.isLoading,
      metrics: metrics ?? this.metrics,
      heartRates: heartRates ?? this.heartRates,
      error: error ?? this.error,
    );
  }
}

class HealthStoreController extends Notifier<HealthStoreState> {
  late HealthStoreSource _source;
  StreamSubscription<HealthSample>? _sampleSubscription;

  @override
  HealthStoreState build() {
    _source = ref.watch(healthStoreSourceProvider);
    ref.onDispose(() => unawaited(_sampleSubscription?.cancel()));
    return const HealthStoreState();
  }

  Future<void> requestPermissions() async {
    state = state.copyWith(isLoading: true, error: '');
    try {
      final bool granted = await _source.requestPermissions();
      if (!granted) {
        state = state.copyWith(
          isLoading: false,
          access: _accessFailureStatus,
          error: _permissionError,
        );
        return;
      }

      state = state.copyWith(
        isLoading: false,
        access: HealthAccessStatus.granted,
        error: '',
      );
      await refresh();
      _sampleSubscription ??= _source.samples().listen(
        _receiveSample,
        onError: (Object error, StackTrace stackTrace) {
          state = state.copyWith(error: error.toString());
        },
      );
    } on Object catch (error) {
      state = state.copyWith(
        isLoading: false,
        access: _accessFailureStatus,
        error: error.toString(),
      );
    }
  }

  HealthAccessStatus get _accessFailureStatus {
    if (_source.needsHealthConnectInstall) {
      return HealthAccessStatus.needsInstall;
    }
    if (_source.healthConnectUnavailable) {
      return HealthAccessStatus.unavailable;
    }
    return HealthAccessStatus.denied;
  }

  String get _permissionError {
    switch (_accessFailureStatus) {
      case HealthAccessStatus.needsInstall:
        return 'Health Connect needs to be installed or updated.';
      case HealthAccessStatus.unavailable:
        return 'Health Connect is unavailable on this device or profile.';
      case HealthAccessStatus.denied:
        return 'Health read permissions were not granted.';
      case HealthAccessStatus.unknown:
      case HealthAccessStatus.granted:
        return '';
    }
  }

  Future<void> refresh() async {
    if (state.access != HealthAccessStatus.granted) {
      await requestPermissions();
      return;
    }
    state = state.copyWith(isLoading: true, error: '');
    try {
      final List<HealthSample> samples = await _source.refresh();
      final Map<HealthMetric, double> metrics = <HealthMetric, double>{};
      final List<HealthSample> heartRates = <HealthSample>[];
      for (final HealthSample sample in samples) {
        if (sample.metric == HealthMetric.heartRate) {
          heartRates.add(sample);
        } else {
          metrics[sample.metric] = sample.value;
        }
      }
      heartRates.sort(
        (HealthSample a, HealthSample b) => a.timestamp.compareTo(b.timestamp),
      );
      state = state.copyWith(
        isLoading: false,
        metrics: metrics,
        heartRates: heartRates,
        error: '',
      );
    } on Object catch (error) {
      state = state.copyWith(
        isLoading: false,
        access: _accessFailureStatus,
        error: error.toString(),
      );
    }
  }

  Future<void> installHealthConnect() async {
    await _source.installHealthConnect();
  }

  void _receiveSample(HealthSample sample) {
    if (sample.metric == HealthMetric.heartRate) {
      final DateTime cutoff = DateTime.now().subtract(
        const Duration(hours: 24),
      );
      final List<HealthSample> heartRates = <HealthSample>[
        ...state.heartRates.where(
          (HealthSample item) => item.timestamp.isAfter(cutoff),
        ),
        sample,
      ];
      state = state.copyWith(heartRates: heartRates);
      return;
    }

    final Map<HealthMetric, double> metrics = <HealthMetric, double>{
      ...state.metrics,
      sample.metric: sample.value,
    };
    state = state.copyWith(metrics: metrics);
  }
}

final NotifierProvider<BleController, BleState> bleControllerProvider =
    NotifierProvider<BleController, BleState>(BleController.new);

class BleState {
  const BleState({
    this.devices = const <BleDeviceInfo>[],
    this.isScanning = false,
    this.status = BleConnectionState.disconnected,
    this.deviceName = '',
    this.message = '',
    this.currentHeartRate,
    this.batteryLevel,
    this.heartRates = const <HealthSample>[],
    this.error = '',
  });

  final List<BleDeviceInfo> devices;
  final bool isScanning;
  final BleConnectionState status;
  final String deviceName;
  final String message;
  final double? currentHeartRate;
  final double? batteryLevel;
  final List<HealthSample> heartRates;
  final String error;

  bool get isConnected => status == BleConnectionState.connected;

  BleState copyWith({
    List<BleDeviceInfo>? devices,
    bool? isScanning,
    BleConnectionState? status,
    String? deviceName,
    String? message,
    double? currentHeartRate,
    double? batteryLevel,
    List<HealthSample>? heartRates,
    String? error,
    bool clearHeartRate = false,
    bool clearBattery = false,
  }) {
    return BleState(
      devices: devices ?? this.devices,
      isScanning: isScanning ?? this.isScanning,
      status: status ?? this.status,
      deviceName: deviceName ?? this.deviceName,
      message: message ?? this.message,
      currentHeartRate: clearHeartRate
          ? null
          : currentHeartRate ?? this.currentHeartRate,
      batteryLevel: clearBattery ? null : batteryLevel ?? this.batteryLevel,
      heartRates: heartRates ?? this.heartRates,
      error: error ?? this.error,
    );
  }
}

class BleController extends Notifier<BleState> {
  late BleSource _source;
  StreamSubscription<List<BleDeviceInfo>>? _scanSubscription;
  StreamSubscription<HealthSample>? _sampleSubscription;
  StreamSubscription<BleStatus>? _statusSubscription;
  Timer? _scanTimer;

  @override
  BleState build() {
    _source = ref.watch(bleSourceProvider);
    _scanSubscription = _source.scanResults.listen((
      List<BleDeviceInfo> devices,
    ) {
      state = state.copyWith(devices: devices);
    });
    _sampleSubscription = _source.samples().listen(_receiveSample);
    _statusSubscription = _source.connectionStatuses.listen(_receiveStatus);
    ref.onDispose(() {
      _scanTimer?.cancel();
      unawaited(_scanSubscription?.cancel());
      unawaited(_sampleSubscription?.cancel());
      unawaited(_statusSubscription?.cancel());
    });
    return const BleState();
  }

  Future<void> startScan({bool heartRateOnly = false}) async {
    state = state.copyWith(isScanning: true, error: '', message: '');
    _scanTimer?.cancel();
    try {
      final bool supported = await _source.requestPermissions();
      if (!supported) {
        state = state.copyWith(isScanning: false);
        return;
      }
      await _source.startScan(heartRateOnly: heartRateOnly);
      _scanTimer = Timer(const Duration(seconds: 16), () {
        state = state.copyWith(isScanning: false);
      });
    } on Object catch (error) {
      state = state.copyWith(isScanning: false, error: error.toString());
    }
  }

  Future<void> stopScan() async {
    _scanTimer?.cancel();
    await _source.stopScan();
    state = state.copyWith(isScanning: false);
  }

  Future<void> connect(BleDeviceInfo device) async {
    state = state.copyWith(
      status: BleConnectionState.connecting,
      deviceName: device.name,
      error: '',
      message: '',
      clearHeartRate: true,
      clearBattery: true,
      heartRates: const <HealthSample>[],
    );
    try {
      await _source.connect(device.remoteId, name: device.name);
    } on Object catch (error) {
      state = state.copyWith(
        status: BleConnectionState.disconnected,
        error: error.toString(),
      );
    }
  }

  Future<void> disconnect() async {
    await _source.disconnect();
    state = state.copyWith(
      status: BleConnectionState.disconnected,
      deviceName: '',
      message: '',
      clearHeartRate: true,
      clearBattery: true,
      heartRates: const <HealthSample>[],
    );
  }

  void _receiveStatus(BleStatus status) {
    state = state.copyWith(
      status: status.state,
      deviceName: status.deviceName,
      message: status.message,
      error: status.state == BleConnectionState.disconnected
          ? status.message
          : '',
      clearHeartRate:
          status.state == BleConnectionState.disconnected ||
          status.state == BleConnectionState.bluetoothOff,
    );
  }

  void _receiveSample(HealthSample sample) {
    if (sample.metric == HealthMetric.heartRate) {
      final DateTime cutoff = DateTime.now().subtract(
        const Duration(seconds: 60),
      );
      final List<HealthSample> samples = <HealthSample>[
        ...state.heartRates.where(
          (HealthSample item) => item.timestamp.isAfter(cutoff),
        ),
        sample,
      ];
      state = state.copyWith(
        currentHeartRate: sample.value,
        heartRates: samples,
      );
    } else if (sample.metric == HealthMetric.battery) {
      state = state.copyWith(batteryLevel: sample.value);
    }
  }
}
