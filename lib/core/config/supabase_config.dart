/// Public client configuration for Supabase and Google Sign-In.
///
/// Secret keys (`SUPABASE_SECRET_KEY`, `DATABASE_URL`) MUST NEVER be placed
/// in this file or bundled into the Flutter application.
abstract final class SupabaseConfig {
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://xkbydqebdakcxblwxauq.supabase.co',
  );

  static const String supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_hcCx9F75Iu5WhPkYMnTPJg_2i27VhLk',
  );

  static const String googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue:
        '710741123635-0r1kjbn01v7bmf1bunmdc55niqhoj196.apps.googleusercontent.com',
  );

  static const String oauthRedirectUrl = 'com.sehati.sehatiapp://login-callback/';

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;
}
