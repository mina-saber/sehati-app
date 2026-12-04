import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../data/auth_mock_data.dart';
import '../widgets/sign_in_header_widgets.dart';
import '../widgets/social_sign_in_section.dart';

/// Screen 03: Sign In screen with quick demo autofill, validation, and social auth.
class SignInScreen extends StatefulWidget {
  const SignInScreen({
    super.key,
    this.onSignInSuccess,
    this.onForgotPasswordTap,
    this.onCreateAccountTap,
    this.onSocialSignIn,
  });

  final ValueChanged<AuthDemoUser>? onSignInSuccess;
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
  bool _isEmailValid = true;
  bool _isSubmitting = false;
  bool _showSuccessAlert = false;
  Timer? _submitTimer;
  Timer? _routeTimer;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: AuthMockData.demoUser.email);
    _passwordController = TextEditingController(
      text: AuthMockData.demoUser.password,
    );
    _isEmailValid = AuthMockData.isValidEmail(_emailController.text);
  }

  @override
  void dispose() {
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

  void _handleSignIn() {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isSubmitting = true;
      _showSuccessAlert = false;
    });

    _submitTimer?.cancel();
    _submitTimer = Timer(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _showSuccessAlert = true;
      });

      _routeTimer?.cancel();
      _routeTimer = Timer(const Duration(milliseconds: 800), () {
        if (!mounted) return;
        widget.onSignInSuccess?.call(AuthMockData.demoUser);
      });
    });
  }

  void _handleSocialAuth(String provider) {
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
                          'Email Address',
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
                          'Password',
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
                                  'Remember me',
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
                            'Forgot Password?',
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
                          ? 'Verifying Health Pass...'
                          : 'Sign In',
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
                                'Welcome, ${AuthMockData.demoUser.firstName}! Routing to your Dashboard...',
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
