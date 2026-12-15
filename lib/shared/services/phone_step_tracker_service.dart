import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Status snapshot from the phone's native pedometer (`TYPE_STEP_COUNTER`).
class PhoneStepStatus {
  const PhoneStepStatus({
    required this.available,
    required this.permissionGranted,
    required this.todaySteps,
    required this.listening,
  });

  static const PhoneStepStatus unavailable = PhoneStepStatus(
    available: false,
    permissionGranted: false,
    todaySteps: 0,
    listening: false,
  );

  final bool available;
  final bool permissionGranted;
  final int todaySteps;
  final bool listening;

  factory PhoneStepStatus.fromMap(Map<dynamic, dynamic>? raw) {
    if (raw == null) return unavailable;
    return PhoneStepStatus(
      available: raw['available'] == true,
      permissionGranted: raw['permissionGranted'] == true,
      todaySteps: (raw['todaySteps'] as num?)?.toInt() ?? 0,
      listening: raw['listening'] == true,
    );
  }
}

/// Bridges Android's built-in hardware pedometer (`Sensor.TYPE_STEP_COUNTER`)
/// and runtime `ACTIVITY_RECOGNITION` permission cleanly without cloud bloat.
abstract final class PhoneStepTrackerService {
  static const MethodChannel _methodChannel = MethodChannel(
    'com.sehati/step_tracker',
  );
  static const EventChannel _eventChannel = EventChannel(
    'com.sehati/step_stream',
  );

  /// Queries current step sensor availability, permission state, and today's steps.
  static Future<PhoneStepStatus> getStatus() async {
    if (kIsWeb || !Platform.isAndroid) return PhoneStepStatus.unavailable;
    try {
      final Map<dynamic, dynamic>? raw =
          await _methodChannel.invokeMapMethod<dynamic, dynamic>(
            'getStepStatus',
          );
      return PhoneStepStatus.fromMap(raw);
    } catch (_) {
      return PhoneStepStatus.unavailable;
    }
  }

  /// Requests `ACTIVITY_RECOGNITION` if needed, starts the step listener, and
  /// returns the updated today step count from the device sensor.
  static Future<PhoneStepStatus> requestPermissionAndSync() async {
    if (kIsWeb || !Platform.isAndroid) return PhoneStepStatus.unavailable;
    try {
      final Map<dynamic, dynamic>? raw =
          await _methodChannel.invokeMapMethod<dynamic, dynamic>(
            'requestAndSyncSteps',
          );
      return PhoneStepStatus.fromMap(raw);
    } catch (_) {
      return PhoneStepStatus.unavailable;
    }
  }

  /// Streams live step-counter totals for the current day as the user walks.
  static Stream<int> liveStepsStream() {
    if (kIsWeb || !Platform.isAndroid) return const Stream<int>.empty();
    try {
      return _eventChannel
          .receiveBroadcastStream()
          .map((dynamic event) => (event as num?)?.toInt() ?? 0)
          .handleError((Object _) {});
    } catch (_) {
      return const Stream<int>.empty();
    }
  }
}
