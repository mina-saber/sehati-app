import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/supabase/supabase_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../shared/repositories/auth_repository.dart';
import '../data/auth_mock_data.dart';
import '../widgets/sign_in_header_widgets.dart';
import '../widgets/social_sign_in_section.dart';

/// Screen 03: Sign In screen with Supabase Auth, Google Sign-In, and validation.
class SignInScreen extends StatefulWidget {
  const SignInScreen({
    super.key,
    this.onSignInSuccess,
    this.onAuthenticated,
    this.onForgotPasswordTap,
    this.onCreateAccountTap,
    this.onSocialSignIn,
  });

  final ValueChanged<AuthDemoUser>? onSignInSuccess;

  /// Triggered after real Supabase authentication completes.
  /// The boolean indicates whether user setup (`user_goals`) is already saved.
  final ValueChanged<bool>? onAuthenticated;

  final VoidCallback? onForgotPasswordTap;
  final VoidCallback? onCreateAccountTap;
  final ValueChanged<String>? onSocialSignIn;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;

  bool _obscurePassword = true;
  bool _rememberMe = true;
  bool _isEmailValid = false;
  bool _isSubmitting = false;
  bool _showSuccessAlert = false;
  bool _awaitingExternalOAuth = false;
  String _welcomeName = AuthMockData.demoUser.firstName;
  Timer? _submitTimer;
  Timer? _routeTimer;
  StreamSubscription<AuthState>? _authSub;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _isEmailValid = false;
    _authSub = AuthRepository.onAuthStateChange.listen((AuthState state) async {
      if (!_awaitingExternalOAuth ||
          state.event != AuthChangeEvent.signedIn ||
          !mounted) {
        return;
      }
      _awaitingExternalOAuth = false;
      final bool hasSetup =
          await AuthRepository.hasCompletedSetup(state.session?.user.id);
      if (!mounted) return;
      _completeRealLogin(user: state.session?.user, hasCompletedSetup: hasSetup);
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _submitTimer?.cancel();
    _routeTimer?.cancel();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onEmailChanged(String value) {
    final bool valid = AuthMockData.isValidEmail(value);
    if (valid != _isEmailValid) {
      setState(() {
        _isEmailValid = valid;
      });
    } else {
      // Trigger rebuild so the clear button visibility updates immediately.
      setState(() {});
    }
  }

  void _clearEmail() {
    _emailController.clear();
    setState(() {
      _isEmailValid = false;
    });
  }

  void _autofillDemoCredentials() {
    setState(() {
      _emailController.text = AuthMockData.demoUser.email;
      _passwordController.text = AuthMockData.demoUser.password;
      _isEmailValid = true;
    });
  }

  Future<void> _handleSignIn() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isSubmitting = true;
      _showSuccessAlert = false;
    });

    if (SupabaseService.isInitialized) {
      try {
        final AuthActionResult result = await AuthRepository.signInWithEmail(
          email: _emailController.text,
          password: _passwordController.text,
        );
        if (!mounted) return;
        _completeRealLogin(
          user: result.user,
          hasCompletedSetup: result.hasCompletedSetup,
        );
      } catch (error) {
        if (!mounted) return;
        setState(() {
          _isSubmitting = false;
        });
        _showErrorSnackBar(AuthRepository.friendlyErrorMessage(error));
      }
      return;
    }

    _submitTimer?.cancel();
    _submitTimer = Timer(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _showSuccessAlert = true;
        _welcomeName = AuthMockData.demoUser.firstName;
      });

      _routeTimer?.cancel();
      _routeTimer = Timer(const Duration(milliseconds: 800), () {
        if (!mounted) return;
        widget.onSignInSuccess?.call(AuthMockData.demoUser);
      });
    });
  }

  void _completeRealLogin({
    required User? user,
    required bool hasCompletedSetup,
  }) {
    final String? metaName =
        ((user?.userMetadata?['full_name'] ?? user?.userMetadata?['name'])
                as String?)
            ?.trim();
    final String fallbackName =
        (user?.email ?? '').split('@').first.trim();
    final String displayFirst = (metaName != null && metaName.isNotEmpty)
        ? metaName.split(RegExp(r'\s+')).first
        : (fallbackName.isNotEmpty ? fallbackName : 'Member');

    setState(() {
      _isSubmitting = false;
      _showSuccessAlert = true;
      _welcomeName = displayFirst;
    });

    _routeTimer?.cancel();
    _routeTimer = Timer(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      if (widget.onAuthenticated != null) {
        widget.onAuthenticated!(hasCompletedSetup);
      } else {
        widget.onSignInSuccess?.call(AuthMockData.demoUser);
      }
    });
  }

  Future<void> _handleSocialAuth(String provider) async {
    if (_isSubmitting) return;

    if (provider == 'Apple' &&
        (kIsWeb ||
            (defaultTargetPlatform != TargetPlatform.iOS &&
                defaultTargetPlatform != TargetPlatform.macOS))) {
      _showErrorSnackBar(
        'Apple Sign-In is available on iOS devices. Please use Google or Email.',
        isError: false,
      );
      return;
    }

    if (SupabaseService.isInitialized && provider == 'Google') {
      setState(() {
        _isSubmitting = true;
        _showSuccessAlert = false;
      });
      try {
        final AuthActionResult? result = await AuthRepository.signInWithGoogle();
        if (!mounted) return;
        if (result == null) {
          setState(() => _isSubmitting = false);
          return;
        }
        if (result.pendingExternalOAuth) {
          setState(() {
            _isSubmitting = false;
            _awaitingExternalOAuth = true;
          });
          return;
        }
        _completeRealLogin(
          user: result.user,
          hasCompletedSetup: result.hasCompletedSetup,
        );
      } catch (error) {
        if (!mounted) return;
        setState(() => _isSubmitting = false);
        _showErrorSnackBar(AuthRepository.friendlyErrorMessage(error));
      }
      return;
    }

    if (widget.onSocialSignIn != null) {
      widget.onSocialSignIn!(provider);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Continuing with $provider (Demo UI mode)...'),
      ),
    );
  }

  void _showErrorSnackBar(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? AppColors.error : AppColors.textPrimary,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _handleForgotPassword() {
    if (widget.onForgotPasswordTap != null) {
      widget.onForgotPasswordTap!();
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Navigating to Forgot Password (Screen 05)...'),
      ),
    );
  }

  void _handleCreateAccount() {
    if (widget.onCreateAccountTap != null) {
      widget.onCreateAccountTap!();
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Navigating to Create Account (Screen 04)...'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenMargin,
            AppSpacing.space24,
            AppSpacing.screenMargin,
            AppSpacing.space32,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Align(
                alignment: AlignmentDirectional.centerEnd,
                child: LanguageToggleChip(),
              ),
              const SizedBox(height: AppSpacing.space8),
              const SignInBrandHeader(),
              const SizedBox(height: AppSpacing.space24),
              QuickDemoProfileBanner(
                user: AuthMockData.demoUser,
                onAutofillTap: _autofillDemoCredentials,
              ),
              const SizedBox(height: AppSpacing.space20),
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    // Email Label + Live Valid Status
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          context.tr('Email Address', 'البريد الإلكتروني'),
                          style: AppTextStyles.labelChip.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        AnimatedOpacity(
                          duration: AppConstants.shortAnimation,
                          opacity: _isEmailValid ? 1.0 : 0.0,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const Icon(
                                Icons.check_circle_rounded,
                                size: 14.0,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 4.0),
                              Text(
                                'Valid account',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6.0),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: AppRadius.thumbnailBorderRadius,
                        boxShadow: AppShadows.level1,
                      ),
                      child: TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        onChanged: _onEmailChanged,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: 'name@example.com',
                          prefixIcon: const Icon(
                            Icons.mail_outline_rounded,
                            size: 20.0,
                            color: AppColors.textMuted,
                          ),
                          suffixIcon: _emailController.text.isNotEmpty
                              ? IconButton(
                                  onPressed: _clearEmail,
                                  tooltip: 'Clear email',
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 16.0,
                                    color: AppColors.textMuted,
                                  ),
                                )
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: AppRadius.thumbnailBorderRadius,
                            borderSide: const BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: AppRadius.thumbnailBorderRadius,
                            borderSide: const BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                        ),
                        validator: (String? value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your email address';
                          }
                          if (!AuthMockData.isValidEmail(value)) {
                            return 'Please enter a valid email address';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space16),

                    // Password Label + Protected Badge
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          context.tr('Password', 'كلمة المرور'),
                          style: AppTextStyles.labelChip.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(
                              Icons.verified_user_outlined,
                              size: 13.0,
                              color: AppColors.secondary,
                            ),
                            const SizedBox(width: 4.0),
                            Text(
                              'Protected',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.secondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 6.0),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: AppRadius.thumbnailBorderRadius,
                        boxShadow: AppShadows.level1,
                      ),
                      child: TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _handleSignIn(),
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textPrimary,
                          letterSpacing: _obscurePassword ? 1.4 : 0.0,
                        ),
                        decoration: InputDecoration(
                          hintText: '••••••••••••',
                          prefixIcon: const Icon(
                            Icons.lock_outline_rounded,
                            size: 20.0,
                            color: AppColors.textMuted,
                          ),
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                            tooltip: 'Toggle password visibility',
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              size: 20.0,
                              color: AppColors.textMuted,
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: AppRadius.thumbnailBorderRadius,
                            borderSide: const BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: AppRadius.thumbnailBorderRadius,
                            borderSide: const BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                        ),
                        validator: (String? value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your password';
                          }
                          if (value.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space12),

                    // Remember Me & Forgot Password
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        InkWell(
                          onTap: () {
                            setState(() {
                              _rememberMe = !_rememberMe;
                            });
                          },
                          borderRadius: AppRadius.checkboxBorderRadius,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                AnimatedContainer(
                                  duration: AppConstants.shortAnimation,
                                  width: 20.0,
                                  height: 20.0,
                                  decoration: BoxDecoration(
                                    color: _rememberMe
                                        ? AppColors.primary
                                        : AppColors.surfaceVariant,
                                    borderRadius:
                                        AppRadius.checkboxBorderRadius,
                                    border: _rememberMe
                                        ? null
                                        : Border.all(color: AppColors.border),
                                  ),
                                  child: _rememberMe
                                      ? const Icon(
                                          Icons.check_rounded,
                                          size: 14.0,
                                          color: AppColors.onPrimary,
                                        )
                                      : null,
                                ),
                                const SizedBox(width: AppSpacing.space8),
                                Text(
                                  context.tr('Remember me', 'تذكرني'),
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: _handleForgotPassword,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.space4,
                              vertical: AppSpacing.space4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            context.tr('Forgot Password?', 'نسيت كلمة المرور؟'),
                            style: AppTextStyles.labelChip.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space16),

                    // Primary Sign In CTA
                    CustomButton(
                      text: _isSubmitting
                          ? context.tr('Verifying Health Pass...', 'جارٍ التحقق...')
                          : context.tr('Sign In', 'تسجيل الدخول'),
                      trailingIcon: const Icon(Icons.arrow_forward_rounded),
                      borderRadius: AppRadius.sm,
                      isLoading: _isSubmitting,
                      onPressed: _handleSignIn,
                    ),

                    // Simulated Route Confirmation Alert
                    if (_showSuccessAlert) ...<Widget>[
                      const SizedBox(height: AppSpacing.space12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space12,
                          vertical: AppSpacing.space8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer.withValues(
                            alpha: 0.55,
                          ),
                          borderRadius: AppRadius.thumbnailBorderRadius,
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            const Icon(
                              Icons.celebration_rounded,
                              size: 16.0,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 6.0),
                            Flexible(
                              child: Text(
                                'Welcome, $_welcomeName! Routing to your Dashboard...',
                                textAlign: TextAlign.center,
                                style: AppTextStyles.labelChip.copyWith(
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.space20),
              SocialSignInSection(
                onAppleTap: () => _handleSocialAuth('Apple'),
                onGoogleTap: () => _handleSocialAuth('Google'),
                onCreateAccountTap: _handleCreateAccount,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
