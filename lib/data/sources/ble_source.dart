import 'dart:async';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../../domain/models/ble_device.dart';
import '../../domain/models/health_sample.dart';
import '../../domain/models/heart_rate_parser.dart';
import '../../domain/models/watch_data_source.dart';

class BleSource implements WatchDataSource {
  final StreamController<HealthSample> _sampleController =
      StreamController<HealthSample>.broadcast();
  final StreamController<List<BleDeviceInfo>> _scanController =
      StreamController<List<BleDeviceInfo>>.broadcast();
  final StreamController<BleStatus> _statusController =
      StreamController<BleStatus>.broadcast();
  final Map<String, BluetoothDevice> _devices = <String, BluetoothDevice>{};
  final Map<String, BleDeviceInfo> _discovered = <String, BleDeviceInfo>{};

  BluetoothDevice? _device;
  String _deviceName = '';
  BluetoothCharacteristic? _heartRateCharacteristic;
  BluetoothCharacteristic? _batteryCharacteristic;
  StreamSubscription<List<ScanResult>>? _scanSubscription;
  StreamSubscription<BluetoothConnectionState>? _connectionSubscription;
  StreamSubscription<List<int>>? _heartRateSubscription;
  StreamSubscription<List<int>>? _batterySubscription;
  StreamSubscription<BluetoothAdapterState>? _adapterSubscription;
  Timer? _reconnectTimer;
  bool _manualDisconnect = false;
  bool _hasConnected = false;
  bool _discoveringServices = false;
  int _reconnectAttempt = 0;

  Stream<List<BleDeviceInfo>> get scanResults => _scanController.stream;
  Stream<BleStatus> get connectionStatuses => _statusController.stream;
  Stream<BluetoothAdapterState> get adapterStates =>
      FlutterBluePlus.adapterState;
  BluetoothAdapterState get adapterStateNow => FlutterBluePlus.adapterStateNow;

  @override
  Future<bool> requestPermissions() async {
    _listenForAdapterChanges();
    if (!await FlutterBluePlus.isSupported) {
      _statusController.add(
        const BleStatus(
          state: BleConnectionState.unsupported,
          message: 'Bluetooth LE is not supported on this device.',
        ),
      );
      return false;
    }
    BluetoothAdapterState currentState = adapterStateNow;
    if (currentState == BluetoothAdapterState.unknown) {
      try {
        currentState = await FlutterBluePlus.adapterState
            .firstWhere(
              (BluetoothAdapterState state) =>
                  state != BluetoothAdapterState.unknown,
            )
            .timeout(const Duration(seconds: 5));
      } on TimeoutException {
        currentState = adapterStateNow;
      }
    }
    if (currentState != BluetoothAdapterState.on) {
      _statusController.add(
        const BleStatus(
          state: BleConnectionState.bluetoothOff,
          message: 'Turn on Bluetooth to scan for devices.',
        ),
      );
      return false;
    }
    return true;
  }

  @override
  Stream<HealthSample> samples() => _sampleController.stream;

  Future<void> startScan({bool heartRateOnly = false}) async {
    if (!await requestPermissions()) return;

    await _scanSubscription?.cancel();
    _discovered.clear();
    _devices.clear();
    _scanController.add(const <BleDeviceInfo>[]);
    _scanSubscription = FlutterBluePlus.onScanResults.listen(
      (List<ScanResult> results) {
        for (final ScanResult result in results) {
          final String remoteId = result.device.remoteId.str;
          final String advertisedName = result.advertisementData.advName;
          final bool hasHeartRateService = result.advertisementData.serviceUuids
              .any(_isHeartRateService);
          _devices[remoteId] = result.device;
          _discovered[remoteId] = BleDeviceInfo(
            remoteId: remoteId,
            name: advertisedName.isEmpty ? remoteId : advertisedName,
            rssi: result.rssi,
            hasHeartRateService: hasHeartRateService,
          );
        }
        _scanController.add(_discovered.values.toList(growable: false));
      },
      onError: (Object error, StackTrace stackTrace) {
        _statusController.add(
          BleStatus(
            state: BleConnectionState.disconnected,
            message: 'Bluetooth scan failed: $error',
          ),
        );
      },
    );
    FlutterBluePlus.cancelWhenScanComplete(_scanSubscription!);
    await FlutterBluePlus.startScan(
      withServices: heartRateOnly ? <Guid>[Guid('180D')] : <Guid>[],
      timeout: const Duration(seconds: 15),
    );
  }

  bool _isHeartRateService(Guid guid) {
    final String value = guid.str.toLowerCase();
    return value == '180d' || value.startsWith('0000180d-');
  }

  Future<void> stopScan() async {
    if (FlutterBluePlus.isScanningNow) {
      await FlutterBluePlus.stopScan();
    }
    await _scanSubscription?.cancel();
    _scanSubscription = null;
  }

  Future<void> connect(String remoteId, {required String name}) async {
    await disconnect();
    final BluetoothDevice device =
        _devices[remoteId] ?? BluetoothDevice.fromId(remoteId);
    _device = device;
    _deviceName = name;
    _manualDisconnect = false;
    _hasConnected = false;
    _reconnectAttempt = 0;
    _listenForAdapterChanges();
    _statusController.add(
      BleStatus(state: BleConnectionState.connecting, deviceName: name),
    );

    _connectionSubscription = device.connectionState.listen((
      BluetoothConnectionState state,
    ) {
      if (state == BluetoothConnectionState.connected) {
        _hasConnected = true;
        _reconnectAttempt = 0;
        _statusController.add(
          BleStatus(
            state: BleConnectionState.connected,
            deviceName: _deviceName,
          ),
        );
        unawaited(
          _discoverServices(device).catchError((Object error) {
            _statusController.add(
              BleStatus(
                state: BleConnectionState.unsupportedServices,
                deviceName: _deviceName,
                message: 'Could not discover standard BLE services: $error',
              ),
            );
          }),
        );
      } else if (_hasConnected && !_manualDisconnect) {
        _cancelCharacteristicSubscriptions();
        _scheduleReconnect();
      }
    });

    try {
      await device.connect(license: License.nonprofit);
      await _discoverServices(device);
    } catch (error) {
      _statusController.add(
        BleStatus(
          state: BleConnectionState.disconnected,
          deviceName: name,
          message: 'Could not connect to $name: $error',
        ),
      );
      rethrow;
    }
  }

  Future<void> _discoverServices(BluetoothDevice device) async {
    if (_discoveringServices || !_hasConnected) return;
    _discoveringServices = true;
    try {
      await _heartRateSubscription?.cancel();
      await _batterySubscription?.cancel();
      final List<BluetoothService> services = await device.discoverServices();
      _heartRateCharacteristic = null;
      _batteryCharacteristic = null;

      for (final BluetoothService service in services) {
        if (_isService(service.serviceUuid, '180D')) {
          for (final BluetoothCharacteristic characteristic
              in service.characteristics) {
            if (_isCharacteristic(characteristic.characteristicUuid, '2A37')) {
              _heartRateCharacteristic = characteristic;
            }
          }
        } else if (_isService(service.serviceUuid, '180F')) {
          for (final BluetoothCharacteristic characteristic
              in service.characteristics) {
            if (_isCharacteristic(characteristic.characteristicUuid, '2A19')) {
              _batteryCharacteristic = characteristic;
            }
          }
        }
      }

      if (_heartRateCharacteristic == null) {
        _statusController.add(
          BleStatus(
            state: BleConnectionState.unsupportedServices,
            deviceName: _deviceName,
            message: 'This device does not expose the standard Heart Rate service (0x180D / 0x2A37).',
          ),
        );
      } else {
        final BluetoothCharacteristic characteristic =
            _heartRateCharacteristic!;
        if (characteristic.properties.notify ||
            characteristic.properties.indicate) {
          await characteristic.setNotifyValue(true);
          _heartRateSubscription = characteristic.onValueReceived.listen(
            _handleHeartRate,
          );
        } else if (characteristic.properties.read) {
          _handleHeartRate(await characteristic.read());
        }
      }

      await _readBattery();
    } finally {
      _discoveringServices = false;
    }
  }

  bool _isService(Guid guid, String shortUuid) {
    final String value = guid.str.toLowerCase();
    return value == shortUuid.toLowerCase() ||
        value.startsWith('0000${shortUuid.toLowerCase()}-');
  }

  bool _isCharacteristic(Guid guid, String shortUuid) =>
      _isService(guid, shortUuid);

  Future<void> _readBattery() async {
    final BluetoothCharacteristic? characteristic = _batteryCharacteristic;
    if (characteristic == null) return;

    if (characteristic.properties.read) {
      _handleBattery(await characteristic.read());
    }
    if (characteristic.properties.notify ||
        characteristic.properties.indicate) {
      await characteristic.setNotifyValue(true);
      _batterySubscription = characteristic.onValueReceived.listen(
        _handleBattery,
      );
    }
  }

  void _handleHeartRate(List<int> bytes) {
    final int? heartRate = HeartRateParser.parse(bytes);
    if (heartRate == null) return;
    _sampleController.add(
      HealthSample(
        metric: HealthMetric.heartRate,
        value: heartRate.toDouble(),
        timestamp: DateTime.now(),
        source: _deviceName,
      ),
    );
  }

  void _handleBattery(List<int> bytes) {
    if (bytes.isEmpty || bytes.first < 0 || bytes.first > 100) return;
    _sampleController.add(
      HealthSample(
        metric: HealthMetric.battery,
        value: bytes.first.toDouble(),
        timestamp: DateTime.now(),
        source: _deviceName,
      ),
    );
  }

  void _listenForAdapterChanges() {
    if (_adapterSubscription != null) return;
    _adapterSubscription = FlutterBluePlus.adapterState.listen((
      BluetoothAdapterState state,
    ) {
      if (state == BluetoothAdapterState.off) {
        _reconnectTimer?.cancel();
        if (_device != null) {
          _statusController.add(
            BleStatus(
              state: BleConnectionState.bluetoothOff,
              deviceName: _deviceName,
              message: 'Bluetooth is off. Turn it on to reconnect.',
            ),
          );
        }
      } else if (state == BluetoothAdapterState.on &&
          _device != null &&
          _hasConnected &&
          !_manualDisconnect) {
        _scheduleReconnect();
      }
    });
  }

  void _scheduleReconnect() {
    if (_manualDisconnect ||
        _device == null ||
        _reconnectTimer?.isActive == true) {
      return;
    }
    if (adapterStateNow != BluetoothAdapterState.on) return;
    final int seconds = (1 << _reconnectAttempt.clamp(1, 5)).clamp(2, 30);
    _reconnectAttempt++;
    _statusController.add(
      BleStatus(
        state: BleConnectionState.reconnecting,
        deviceName: _deviceName,
        message: 'Connection lost. Reconnecting…',
      ),
    );
    _reconnectTimer = Timer(Duration(seconds: seconds), () async {
      final BluetoothDevice? device = _device;
      if (device == null || _manualDisconnect) return;
      try {
        await device.connect(license: License.nonprofit);
        await _discoverServices(device);
      } catch (error) {
        _statusController.add(
          BleStatus(
            state: BleConnectionState.reconnecting,
            deviceName: _deviceName,
            message: 'Reconnect failed: $error',
          ),
        );
        _scheduleReconnect();
      }
    });
  }

  void _cancelCharacteristicSubscriptions() {
    unawaited(_heartRateSubscription?.cancel());
    unawaited(_batterySubscription?.cancel());
    _heartRateSubscription = null;
    _batterySubscription = null;
    _heartRateCharacteristic = null;
    _batteryCharacteristic = null;
  }

  Future<void> disconnect() async {
    _manualDisconnect = true;
    _reconnectTimer?.cancel();
    _cancelCharacteristicSubscriptions();
    await _connectionSubscription?.cancel();
    _connectionSubscription = null;
    final BluetoothDevice? device = _device;
    if (device != null && device.isConnected) {
      await device.disconnect();
    }
    _device = null;
    _deviceName = '';
    _hasConnected = false;
    _statusController.add(
      const BleStatus(state: BleConnectionState.disconnected),
    );
  }

  @override
  Future<void> dispose() async {
    await stopScan();
    await disconnect();
    await _adapterSubscription?.cancel();
    await _sampleController.close();
    await _scanController.close();
    await _statusController.close();
  }
}
