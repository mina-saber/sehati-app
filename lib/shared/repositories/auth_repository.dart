import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/supabase_config.dart';
import '../../core/supabase/supabase_service.dart';

/// Result of an authentication action against Supabase.
class AuthActionResult {
  const AuthActionResult({
    this.user,
    this.session,
    this.hasCompletedSetup = false,
    this.requiresEmailConfirmation = false,
    this.pendingExternalOAuth = false,
  });

  final User? user;
  final Session? session;
  final bool hasCompletedSetup;
  final bool requiresEmailConfirmation;
  final bool pendingExternalOAuth;
}

/// Centralized Supabase authentication & Google Sign-In repository.
abstract final class AuthRepository {
  static SupabaseClient _requireClient() {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    if (client == null) {
      throw StateError(
        'Cloud authentication is unavailable right now. Please check your connection and try again.',
      );
    }
    return client;
  }

  static Session? get currentSession => SupabaseService.currentSession;

  static User? get currentUser => SupabaseService.currentUser;

  static Stream<AuthState> get onAuthStateChange =>
      SupabaseService.clientOrNull?.auth.onAuthStateChange ??
      const Stream<AuthState>.empty();

  /// Signs in with email and password, then resolves whether initial setup
  /// (`user_goals`) has been completed.
  static Future<AuthActionResult> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final SupabaseClient client = _requireClient();
    final AuthResponse response = await client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    final bool setupDone = await hasCompletedSetup(response.user?.id);
    return AuthActionResult(
      user: response.user,
      session: response.session,
      hasCompletedSetup: setupDone,
    );
  }

  /// Creates a new user account in Supabase.
  ///
  /// Supports both instant-session signups (when `Confirm email` is disabled)
  /// and confirmation-required signups (`session == null`).
  static Future<AuthActionResult> signUpWithEmail({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final SupabaseClient client = _requireClient();
    final String trimmedName = fullName.trim();
    final AuthResponse response = await client.auth.signUp(
      email: email.trim(),
      password: password,
      data: <String, dynamic>{
        'full_name': trimmedName,
        'name': trimmedName,
      },
      emailRedirectTo: SupabaseConfig.oauthRedirectUrl,
    );

    if (response.session != null && response.user != null) {
      await _ensureProfileName(response.user!.id, trimmedName, email.trim());
    }

    return AuthActionResult(
      user: response.user,
      session: response.session,
      hasCompletedSetup: false,
      requiresEmailConfirmation: response.session == null,
    );
  }

  /// Native Google Sign-In on Android/iOS using Web Client ID for `idToken`,
  /// falling back to Supabase browser PKCE OAuth when Play Services tokens
  /// are unavailable. Returns `null` if the user cancels the Google prompt.
  static Future<AuthActionResult?> signInWithGoogle() async {
    final SupabaseClient client = _requireClient();

    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS)) {
      try {
        final GoogleSignIn googleSignIn = GoogleSignIn(
          serverClientId: SupabaseConfig.googleWebClientId,
          scopes: const <String>['email', 'profile'],
        );
        final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
        if (googleUser == null) {
          return null;
        }

        final GoogleSignInAuthentication googleAuth =
            await googleUser.authentication;
        final String? idToken = googleAuth.idToken;

        if (idToken != null) {
          final AuthResponse response = await client.auth.signInWithIdToken(
            provider: OAuthProvider.google,
            idToken: idToken,
            accessToken: googleAuth.accessToken,
          );
          final bool setupDone = await hasCompletedSetup(response.user?.id);
          return AuthActionResult(
            user: response.user,
            session: response.session,
            hasCompletedSetup: setupDone,
          );
        }
      } on PlatformException catch (error) {
        final String msg = (error.message ?? '').toLowerCase();
        // Common cancellation codes should exit silently without browser fallback.
        if (error.code == GoogleSignIn.kSignInCanceledError ||
            msg.contains('cancel')) {
          return null;
        }
        debugPrint(
          'Native Google Sign-In unavailable (${error.code}), falling back to browser OAuth: ${error.message}',
        );
      }
    }

    await client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: SupabaseConfig.oauthRedirectUrl,
    );
    return const AuthActionResult(pendingExternalOAuth: true);
  }

  /// Sends a password reset email via Supabase Auth.
  static Future<void> sendPasswordReset(String email) async {
    final SupabaseClient client = _requireClient();
    await client.auth.resetPasswordForEmail(
      email.trim(),
      redirectTo: SupabaseConfig.oauthRedirectUrl,
    );
  }

  /// Signs out from both Supabase and GoogleSignIn (if signed in).
  static Future<void> signOut() async {
    try {
      if (!kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS)) {
        final GoogleSignIn googleSignIn = GoogleSignIn(
          serverClientId: SupabaseConfig.googleWebClientId,
        );
        if (await googleSignIn.isSignedIn()) {
          await googleSignIn.signOut();
        }
      }
    } catch (_) {
      // Ignore GoogleSignIn cleanup failures on emulators without Play Services.
    }

    final SupabaseClient? client = SupabaseService.clientOrNull;
    if (client != null) {
      await client.auth.signOut();
    }
  }

  /// Permanently deletes the signed-in user's account and data via RPC,
  /// falling back to row cleanup if the RPC hasn't been deployed yet, then signs out.
  static Future<void> deleteCurrentUserAccount() async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client != null && user != null) {
      try {
        await client.rpc('delete_my_account');
      } catch (error) {
        debugPrint('delete_my_account RPC unavailable, cleaning user rows: $error');
        for (final ({String table, String col}) entry in const <({String table, String col})>[
          (table: 'food_logs', col: 'user_id'),
          (table: 'weight_records', col: 'user_id'),
          (table: 'physical_activity_logs', col: 'user_id'),
          (table: 'daily_nutrition_summaries', col: 'user_id'),
          (table: 'chat_messages', col: 'user_id'),
          (table: 'user_goals', col: 'user_id'),
          (table: 'user_profiles', col: 'id'),
        ]) {
          try {
            await client.from(entry.table).delete().eq(entry.col, user.id);
          } catch (_) {}
        }
      }
    }
    await signOut();
  }

  /// Checks whether the signed-in user already has an active `user_goals` row.
  static Future<bool> hasCompletedSetup([String? userId]) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final String? uid = userId ?? client?.auth.currentUser?.id;
    if (client == null || uid == null) return false;

    try {
      final Map<String, dynamic>? row = await client
          .from('user_goals')
          .select('id')
          .eq('user_id', uid)
          .eq('is_active', true)
          .limit(1)
          .maybeSingle();
      return row != null;
    } catch (error) {
      debugPrint('Failed to inspect setup status: $error');
      return false;
    }
  }

  static Future<void> _ensureProfileName(
    String userId,
    String fullName,
    String email,
  ) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    if (client == null || fullName.isEmpty) return;
    try {
      await client.from('user_profiles').update(<String, dynamic>{
        'full_name': fullName,
        'email': email,
      }).eq('id', userId);
    } catch (error) {
      debugPrint('Profile name upsert skipped: $error');
    }
  }

  /// Translates Supabase / network exceptions into user-friendly UI messages.
  static String friendlyErrorMessage(Object error) {
    if (error is AuthException) {
      final String lower = error.message.toLowerCase();
      if (lower.contains('invalid login credentials')) {
        return 'Incorrect email or password. Please try again.';
      }
      if (lower.contains('email not confirmed')) {
        return 'Please confirm your email address before signing in.';
      }
      if (lower.contains('user already registered')) {
        return 'An account with this email already exists.';
      }
      if (lower.contains('rate limit')) {
        return 'Too many attempts. Please wait a moment and try again.';
      }
      return error.message;
    }
    if (error is PostgrestException) {
      return error.message;
    }
    if (error is StateError) {
      return error.message;
    }
    final String text = error.toString();
    if (text.contains('SocketException') || text.contains('Failed host lookup')) {
      return 'No internet connection. Please check your network and try again.';
    }
    return 'Something went wrong. Please try again.';
  }
}
