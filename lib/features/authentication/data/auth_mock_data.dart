/// Password strength tiers evaluated locally for Screen 04 (`sign_up`).
enum PasswordStrengthLevel {
  empty,
  weak,
  fair,
  good,
  strong,
}

/// Summary of password strength evaluation used by the strength meter UI.
class PasswordStrengthResult {
  const PasswordStrengthResult({
    required this.level,
    required this.filledBars,
    required this.label,
  });

  final PasswordStrengthLevel level;
  final int filledBars;
  final String label;
}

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

/// Payload emitted when a user completes registration on Screen 04 (`sign_up`).
class SignUpDraftData {
  const SignUpDraftData({
    required this.fullName,
    required this.email,
    required this.acceptedTerms,
  });

  final String fullName;
  final String email;
  final bool acceptedTerms;

  String get firstName {
    final List<String> parts = fullName.trim().split(RegExp(r'\s+'));
    return parts.isEmpty || parts.first.isEmpty ? 'Friend' : parts.first;
  }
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

  static const String demoSignUpName = 'Sarah Jenkins';
  static const String demoSignUpEmail = 'sarah.jenkins@gmail.com';
  static const String demoSignUpPassword = 'KetoVital#2024!';

  static const String brandTitle = 'SEHATI';
  static const String brandSubtitle = 'SMART NUTRITION & AI LIVING';
  static const String signUpBadgeLabel = 'Smart Metabolic Tracking';
  static const String privacyNote = '256-bit encrypted clinical privacy';
  static const String signUpSecurityNote =
      '256-bit encrypted health & macro journal';

  // Screen 05 (Forgot Password) mock constants
  static const String sehatiIdBadge = 'SEHATI ID';
  static const String tokenizationTitle = 'Flutter Auth Tokenization';
  static const String tokenizationNote =
      'Simulation Note: In production, a secure tokenized link is sent via Firebase / Flutter Auth.';
  static const int resetLinkValidityMinutes = 15;
  static const int resendCooldownSeconds = 45;

  /// Simple RFC-like validation matching the Screen 03 & 04 design behavior.
  static bool isValidEmail(String email) {
    final String trimmed = email.trim();
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(trimmed);
  }

  /// Evaluates password strength across 4 criteria for the Screen 04 meter.
  static PasswordStrengthResult evaluatePasswordStrength(String password) {
    if (password.isEmpty) {
      return const PasswordStrengthResult(
        level: PasswordStrengthLevel.empty,
        filledBars: 0,
        label: 'Enter at least 8 characters',
      );
    }

    int score = 0;
    if (password.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(password) &&
        RegExp(r'[a-z]').hasMatch(password)) {
      score++;
    }
    if (RegExp(r'\d').hasMatch(password)) score++;
    if (RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-]').hasMatch(password)) score++;

    return switch (score) {
      <= 1 => const PasswordStrengthResult(
          level: PasswordStrengthLevel.weak,
          filledBars: 1,
          label: 'Weak (use 8+ chars)',
        ),
      2 => const PasswordStrengthResult(
          level: PasswordStrengthLevel.fair,
          filledBars: 2,
          label: 'Fair (add numbers or symbols)',
        ),
      3 => const PasswordStrengthResult(
          level: PasswordStrengthLevel.good,
          filledBars: 3,
          label: 'Good (almost strong)',
        ),
      _ => const PasswordStrengthResult(
          level: PasswordStrengthLevel.strong,
          filledBars: 4,
          label: 'Strong (8+ chars, numbers, symbols)',
        ),
    };
  }
}
