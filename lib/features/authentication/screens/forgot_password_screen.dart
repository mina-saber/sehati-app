import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/supabase/supabase_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../shared/repositories/auth_repository.dart';
import '../data/auth_mock_data.dart';
import '../widgets/forgot_password_widgets.dart';

/// Screen 05: Password recovery screen with validation, tokenization note, and reset confirmation.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    this.onBackPressed,
    this.onReturnToSignInTap,
    this.onResetLinkSent,
  });

  final VoidCallback? onBackPressed;
  final VoidCallback? onReturnToSignInTap;
  final ValueChanged<String>? onResetLinkSent;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;

  bool _isSending = false;
  bool _showSuccessCard = false;
  int _cooldownSeconds = AuthMockData.resendCooldownSeconds;
  Timer? _sendTimer;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: AuthMockData.demoUser.email);
  }

  @override
  void dispose() {
    _sendTimer?.cancel();
    _cooldownTimer?.cancel();
    _emailController.dispose();
    super.dispose();
  }

  void _clearEmail() {
    _emailController.clear();
    setState(() {});
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    setState(() {
      _cooldownSeconds = AuthMockData.resendCooldownSeconds;
    });

    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_cooldownSeconds <= 1) {
        timer.cancel();
        setState(() {
          _cooldownSeconds = 0;
        });
      } else {
        setState(() {
          _cooldownSeconds--;
        });
      }
    });
  }

  Future<void> _handleSendResetLink() async {
    if (_isSending) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isSending = true;
    });

    final String email = _emailController.text.trim();
    if (SupabaseService.isInitialized) {
      try {
        await AuthRepository.sendPasswordReset(email);
        if (!mounted) return;
        setState(() {
          _isSending = false;
          _showSuccessCard = true;
        });
        _startCooldown();
        widget.onResetLinkSent?.call(email);
      } catch (error) {
        if (!mounted) return;
        setState(() {
          _isSending = false;
        });
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(AuthRepository.friendlyErrorMessage(error)),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
      return;
    }

    _sendTimer?.cancel();
    _sendTimer = Timer(const Duration(milliseconds: 550), () {
      if (!mounted) return;
      setState(() {
        _isSending = false;
        _showSuccessCard = true;
      });
      _startCooldown();
      widget.onResetLinkSent?.call(email);
    });
  }

  void _handleBack() {
    if (widget.onBackPressed != null) {
      widget.onBackPressed!();
    } else if (widget.onReturnToSignInTap != null) {
      widget.onReturnToSignInTap!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _handleReturnToSignIn() {
    if (widget.onReturnToSignInTap != null) {
      widget.onReturnToSignInTap!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenMargin,
            AppSpacing.space8,
            AppSpacing.screenMargin,
            AppSpacing.space32,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ForgotPasswordTopBar(onBackPressed: _handleBack),
              const SizedBox(height: AppSpacing.space16),
              const ForgotPasswordHero(),
              const SizedBox(height: AppSpacing.space24),
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: AppSpacing.space4,
                      ),
                      child: Text(
                        context.tr('Registered Email Address', 'البريد الإلكتروني المسجل'),
                        style: AppTextStyles.labelButton.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space8),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: AppRadius.cardBorderRadius,
                        boxShadow: AppShadows.level1,
                      ),
                      child: TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        onChanged: (_) => setState(() {}),
                        onFieldSubmitted: (_) => _handleSendResetLink(),
                        style: AppTextStyles.bodyMediumStrong.copyWith(
                          color: colors.onSurface,
                        ),
                        decoration: InputDecoration(
                          hintText: 'name@domain.com',
                          prefixIcon: const Icon(
                            Icons.mail_outline_rounded,
                            size: 20.0,
                            color: AppColors.primary,
                          ),
                          suffixIcon: _emailController.text.isNotEmpty
                              ? IconButton(
                                  onPressed: _clearEmail,
                                  tooltip: context.tr('Clear field', 'مسح الحقل'),
                                  icon: Icon(
                                    Icons.cancel_outlined,
                                    size: 18.0,
                                    color: colors.onSurfaceVariant,
                                  ),
                                )
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: AppRadius.cardBorderRadius,
                            borderSide: BorderSide(
                              color: colors.outline,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: AppRadius.cardBorderRadius,
                            borderSide: BorderSide(
                              color: colors.outline,
                            ),
                          ),
                        ),
                        validator: (String? value) {
                          if (value == null || value.trim().isEmpty) {
                            return context.tr(
                              'Please enter your registered email',
                              'يرجى إدخال بريدك الإلكتروني المسجل',
                            );
                          }
                          if (!AuthMockData.isValidEmail(value)) {
                            return context.tr(
                              'Please enter a valid email address',
                              'أدخل بريداً إلكترونياً صحيحاً',
                            );
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.space16),

              // Simulation Architecture Note
              Container(
                padding: AppSpacing.cardPadding,
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest.withValues(alpha: 0.7),
                  borderRadius: AppRadius.cardBorderRadius,
                  border: Border.all(color: colors.outline),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Padding(
                      padding: EdgeInsets.only(top: 2.0),
                      child: Icon(
                        Icons.verified_user_outlined,
                        size: 20.0,
                        color: AppColors.accentAI,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            context.tr(
                              AuthMockData.tokenizationTitle,
                              'تشفير آمن للاستعادة',
                            ),
                            style: AppTextStyles.labelChip.copyWith(
                              color: AppColors.accentAI,
                            ),
                          ),
                          const SizedBox(height: 2.0),
                          Text(
                            context.tr(
                              AuthMockData.tokenizationNote,
                              'سيتم إرسال رابط آمن لإعادة تعيين كلمة المرور إلى بريدك المسجل.',
                            ),
                            style: AppTextStyles.bodySmall.copyWith(
                              color: colors.onSurfaceVariant,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.space16),

              // Primary CTA
              CustomButton(
                text: _isSending
                    ? context.tr('Sending Reset Link...', 'جاري إرسال الرابط...')
                    : context.tr('Send Reset Link', 'إرسال رابط الاستعادة'),
                leadingIcon: const Icon(Icons.send_outlined),
                borderRadius: AppRadius.sm,
                isLoading: _isSending,
                onPressed: _handleSendResetLink,
              ),

              if (_showSuccessCard) ...<Widget>[
                const SizedBox(height: AppSpacing.space16),
                ResetLinkSentCard(
                  secondsRemaining: _cooldownSeconds,
                  onResendTap: _handleSendResetLink,
                  onDismissTap: () {
                    _cooldownTimer?.cancel();
                    setState(() {
                      _showSuccessCard = false;
                    });
                  },
                ),
              ],

              const SizedBox(height: AppSpacing.space24),

              // Bottom Return to Sign In link
              Column(
                children: <Widget>[
                  Text(
                    context.tr('Remembered your credentials?', 'تذكرت كلمة المرور؟'),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space4),
                  TextButton.icon(
                    onPressed: _handleReturnToSignIn,
                    icon: const Icon(Icons.keyboard_backspace_rounded, size: 18.0),
                    label: Text(
                      context.tr('Return to Sign In', 'العودة لتسجيل الدخول'),
                      style: AppTextStyles.titleSmall.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
