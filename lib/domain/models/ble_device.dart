enum BleConnectionState {
  disconnected,
  bluetoothOff,
  unsupported,
  connecting,
  connected,
  reconnecting,
  unsupportedServices,
}

class BleDeviceInfo {
  const BleDeviceInfo({
    required this.remoteId,
    required this.name,
    required this.rssi,
    required this.hasHeartRateService,
  });

  final String remoteId;
  final String name;
  final int rssi;
  final bool hasHeartRateService;
}

class BleStatus {
  const BleStatus({
    required this.state,
    this.deviceName = '',
    this.message = '',
  });

  final BleConnectionState state;
  final String deviceName;
  final String message;
}
