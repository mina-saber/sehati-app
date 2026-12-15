import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:record/record.dart';

/// Result of stopping a microphone recording session.
class VoiceRecordingResult {
  const VoiceRecordingResult({
    this.bytes,
    this.isSilent = false,
    this.peakAmplitude = 0,
  });

  final Uint8List? bytes;
  final bool isSilent;
  final int peakAmplitude;
}

/// Handles microphone voice recording (for Deepgram STT) and bilingual
/// voice playback (Deepgram Aura MP3 for English, `flutter_tts` for Arabic
/// and offline fallback) in Screen 20 (`AiNutritionAssistantScreen`).
class AiVoiceService {
  AudioRecorder? _recorder;
  AudioPlayer? _player;
  FlutterTts? _tts;
  String? _activeRecordingPath;

  AudioRecorder get _audioRecorder => _recorder ??= AudioRecorder();
  AudioPlayer get _audioPlayer => _player ??= AudioPlayer();
  FlutterTts get _flutterTts => _tts ??= FlutterTts();

  static final RegExp _arabicChars = RegExp(r'[\u0600-\u06FF]');

  /// Checks whether [text] contains Arabic characters.
  static bool containsArabic(String text) => _arabicChars.hasMatch(text);

  /// Requests microphone permission and begins 16kHz mono WAV recording.
  /// Returns `true` if recording started, or `false` if permission/hardware
  /// is unavailable.
  Future<bool> startRecording() async {
    try {
      final bool permitted = await _audioRecorder.hasPermission();
      if (!permitted) return false;

      final Directory tempDir = Directory.systemTemp;
      final String path =
          '${tempDir.path}${Platform.pathSeparator}sehati_voice_${DateTime.now().millisecondsSinceEpoch}.wav';
      _activeRecordingPath = path;

      await _audioRecorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        ),
        path: path,
      );
      return true;
    } catch (error) {
      debugPrint('Voice recording start skipped: $error');
      _activeRecordingPath = null;
      return false;
    }
  }

  /// Stops active recording and returns raw WAV bytes (deleting temp file).
  Future<Uint8List?> stopRecordingAndReadBytes() async {
    final VoiceRecordingResult result = await stopRecordingAndReadResult();
    return result.bytes;
  }

  /// Stops active recording, measures PCM16 peak amplitude to detect muted
  /// hardware/emulator microphones, and returns [VoiceRecordingResult].
  Future<VoiceRecordingResult> stopRecordingAndReadResult() async {
    try {
      final String? path = await _audioRecorder.stop() ?? _activeRecordingPath;
      _activeRecordingPath = null;
      if (path == null || path.isEmpty) {
        return const VoiceRecordingResult();
      }

      final File file = File(path);
      if (!await file.exists()) {
        return const VoiceRecordingResult();
      }
      final Uint8List bytes = await file.readAsBytes();
      try {
        await file.delete();
      } catch (_) {}
      if (bytes.length <= 44) {
        return const VoiceRecordingResult();
      }

      final int peakAmplitude = _computePcm16Peak(bytes);
      final bool isSilent = peakAmplitude < 20;
      debugPrint(
        'Voice WAV captured: ${bytes.length} bytes, peakAmplitude=$peakAmplitude, isSilent=$isSilent',
      );
      return VoiceRecordingResult(
        bytes: bytes,
        isSilent: isSilent,
        peakAmplitude: peakAmplitude,
      );
    } catch (error) {
      debugPrint('Voice recording stop skipped: $error');
      _activeRecordingPath = null;
      return const VoiceRecordingResult();
    }
  }

  static int _computePcm16Peak(Uint8List wavBytes) {
    if (wavBytes.length <= 44) return 0;
    final ByteData data = ByteData.sublistView(wavBytes);
    int peak = 0;
    for (int i = 44; i + 1 < wavBytes.length; i += 2) {
      final int sample = data.getInt16(i, Endian.little).abs();
      if (sample > peak) peak = sample;
    }
    return peak;
  }

  /// Stops any ongoing playback (Deepgram audio or device TTS).
  Future<void> stopSpeaking() async {
    try {
      await _player?.stop();
    } catch (_) {}
    try {
      await _tts?.stop();
    } catch (_) {}
  }

  /// Speaks [text]: uses Deepgram Aura TTS via [fetchDeepgramTts] for English
  /// when available, and native `flutter_tts` for Arabic or offline fallback.
  Future<void> speak({
    required String text,
    Future<Uint8List?> Function(String text)? fetchDeepgramTts,
  }) async {
    final String clean = text.trim();
    if (clean.isEmpty) return;

    await stopSpeaking();

    final bool isArabic = containsArabic(clean);
    if (!isArabic && fetchDeepgramTts != null) {
      try {
        final Uint8List? mp3Bytes = await fetchDeepgramTts(clean);
        if (mp3Bytes != null && mp3Bytes.isNotEmpty) {
          await _audioPlayer.play(
            BytesSource(mp3Bytes, mimeType: 'audio/mpeg'),
          );
          return;
        }
      } catch (error) {
        debugPrint('Deepgram TTS playback fallback to flutter_tts: $error');
      }
    }

    try {
      await _flutterTts.setLanguage(isArabic ? 'ar-EG' : 'en-US');
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setPitch(1.0);
      await _flutterTts.speak(clean);
    } catch (error) {
      debugPrint('Device TTS unavailable: $error');
    }
  }

  Future<void> dispose() async {
    await stopSpeaking();
    try {
      await _recorder?.dispose();
    } catch (_) {}
    try {
      await _player?.dispose();
    } catch (_) {}
  }
}
