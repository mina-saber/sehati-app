/// Represents a mock authenticated user profile for Screen 03 (`sign_in`).
class AuthDemoUser {
  const AuthDemoUser({
    required this.id,
    required this.firstName,
    required this.fullName,
    required this.goalLabel,
    required this.email,
    required this.password,
  });

  final String id;
  final String firstName;
  final String fullName;
  final String goalLabel;
  final String email;
  final String password;
}

/// Local mock credentials and demo profiles for the `authentication` feature.
abstract final class AuthMockData {
  static const AuthDemoUser demoUser = AuthDemoUser(
    id: 'user_sarah_01',
    firstName: 'Sarah',
    fullName: 'Sarah Wellness',
    goalLabel: 'Weight Loss',
    email: 'sarah.wellness@sehati.app',
    password: 'SehatiHealthy2025!',
  );

  static const String brandTitle = 'SEHATI';
  static const String brandSubtitle = 'SMART NUTRITION & AI LIVING';
  static const String privacyNote = '256-bit encrypted clinical privacy';

  /// Simple RFC-like validation matching the Screen 03 design behavior.
  static bool isValidEmail(String email) {
    final String trimmed = email.trim();
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(trimmed);
  }
}
