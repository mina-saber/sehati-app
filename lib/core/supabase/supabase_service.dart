import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';

/// Safe singleton wrapper around [Supabase.instance].
///
/// Uses a lightweight file-backed [LocalStorage] and [GotrueAsyncStorage]
/// on native platforms to avoid `shared_preferences_android` native-assets /
/// Pigeon channel incompatibilities while still persisting sessions across
/// app restarts.
abstract final class SupabaseService {
  static bool _isInitialized = false;

  static bool get isInitialized => _isInitialized;

  static SupabaseClient? get clientOrNull {
    if (!_isInitialized) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  static Session? get currentSession => clientOrNull?.auth.currentSession;

  static User? get currentUser => clientOrNull?.auth.currentUser;

  /// Initializes Supabase once at startup. Safe to call multiple times.
  static Future<void> initialize() async {
    if (_isInitialized || !SupabaseConfig.isConfigured) return;
    try {
      final _FileAuthStore store = _FileAuthStore();
      await Supabase.initialize(
        url: SupabaseConfig.supabaseUrl,
        publishableKey: SupabaseConfig.supabasePublishableKey,
        authOptions: FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
          localStorage: kIsWeb ? null : store,
          pkceAsyncStorage: kIsWeb ? null : store,
        ),
      );
      _isInitialized = true;
      debugPrint('Supabase initialized successfully.');
    } catch (error, stackTrace) {
      debugPrint('Supabase initialization skipped/failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }
}

class _FileAuthStore extends LocalStorage implements GotrueAsyncStorage {
  final Map<String, String> _memory = <String, String>{};
  File? _file;
  bool _loaded = false;

  File _resolveStoreFile() {
    if (_file != null) return _file!;
    final Directory tempDir = Directory.systemTemp;
    Directory targetDir = tempDir;
    try {
      if (Platform.isAndroid || Platform.isIOS) {
        final Directory filesDir = Directory('${tempDir.parent.path}/files');
        if (!filesDir.existsSync()) {
          filesDir.createSync(recursive: true);
        }
        targetDir = filesDir;
      }
    } catch (_) {
      targetDir = tempDir;
    }
    _file = File('${targetDir.path}/sehati_supabase_auth.json');
    return _file!;
  }

  Future<void> _ensureLoaded() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final File file = _resolveStoreFile();
      if (await file.exists()) {
        final String raw = await file.readAsString();
        if (raw.trim().isNotEmpty) {
          final Object? decoded = jsonDecode(raw);
          if (decoded is Map<String, dynamic>) {
            for (final MapEntry<String, dynamic> entry in decoded.entries) {
              if (entry.value is String) {
                _memory[entry.key] = entry.value as String;
              }
            }
          }
        }
      }
    } catch (error) {
      debugPrint('Auth store read skipped: $error');
    }
  }

  Future<void> _flush() async {
    try {
      final File file = _resolveStoreFile();
      await file.writeAsString(jsonEncode(_memory), flush: true);
    } catch (error) {
      debugPrint('Auth store write skipped: $error');
    }
  }

  @override
  Future<void> initialize() => _ensureLoaded();

  @override
  Future<bool> hasAccessToken() async {
    await _ensureLoaded();
    return _memory.containsKey(supabasePersistSessionKey);
  }

  @override
  Future<String?> accessToken() async {
    await _ensureLoaded();
    return _memory[supabasePersistSessionKey];
  }

  @override
  Future<void> persistSession(String persistSessionString) async {
    await _ensureLoaded();
    _memory[supabasePersistSessionKey] = persistSessionString;
    await _flush();
  }

  @override
  Future<void> removePersistedSession() async {
    await _ensureLoaded();
    _memory.remove(supabasePersistSessionKey);
    await _flush();
  }

  @override
  Future<String?> getItem({required String key}) async {
    await _ensureLoaded();
    return _memory[key];
  }

  @override
  Future<void> setItem({required String key, required String value}) async {
    await _ensureLoaded();
    _memory[key] = value;
    await _flush();
  }

  @override
  Future<void> removeItem({required String key}) async {
    await _ensureLoaded();
    _memory.remove(key);
    await _flush();
  }
}
