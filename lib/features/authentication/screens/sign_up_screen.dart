import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/supabase/supabase_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/sehati_card.dart';
import '../../../shared/repositories/auth_repository.dart';
import '../data/auth_mock_data.dart';
import '../widgets/password_strength_meter.dart';
import '../widgets/sign_up_header.dart';

/// Screen 04: Create Account screen with live strength meter and match validation.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({
    super.key,
    this.onSignUpSuccess,
    this.onSignInTap,
  });

  final ValueChanged<SignUpDraftData>? onSignUpSuccess;
  final VoidCallback? onSignInTap;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final TextEditingController _confirmPasswordController;
  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _acceptedTerms = true;
  bool _isSubmitting = false;
  Timer? _submitTimer;
  Timer? _dialogTimer;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
    _termsRecognizer = TapGestureRecognizer()
      ..onTap = () => _showLegalInfoDialog(
            title: context.tr('Terms of Service', 'شروط الاستخدام'),
            body: context.tr(
              'SEHATI provides AI-assisted nutritional estimation and wellness tracking for informational purposes. Always consult a healthcare professional for medical dietary advice.',
              'يقدم تطبيق SEHATI تقديرات غذائية مدعومة بالذكاء الاصطناعي لأغراض المتابعة الصحية ولا يغني عن الاستشارة الطبية المتخصصة.',
            ),
          );
    _privacyRecognizer = TapGestureRecognizer()
      ..onTap = () => _showLegalInfoDialog(
            title: context.tr('Clinical Privacy Policy', 'سياسة الخصوصية'),
            body: context.tr(
              'Your meal logs, body metrics, and nutrition preferences are protected with 256-bit encryption and used solely to personalize your SEHATI experience.',
              'بيانات وجباتك ومؤشراتك الحيوية مشفرة ومحمية وتُستخدم فقط لتخصيص تجربتك داخل SEHATI.',
            ),
          );
  }

  @override
  void dispose() {
    _submitTimer?.cancel();
    _dialogTimer?.cancel();
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  bool get _isEmailValid => AuthMockData.isValidEmail(_emailController.text);

  bool get _passwordsMatch =>
      _passwordController.text.isNotEmpty &&
      _passwordController.text == _confirmPasswordController.text;

  PasswordStrengthResult get _passwordStrength =>
      AuthMockData.evaluatePasswordStrength(_passwordController.text);

  void _showLegalInfoDialog({
    required String title,
    required String body,
  }) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Text(body, style: AppTextStyles.bodyMedium),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(dialogContext.tr('Got it', 'حسناً')),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleCreateAccount() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr(
              'Please agree to the Terms of Service and Privacy Policy to continue.',
              'يرجى الموافقة على شروط الاستخدام وسياسة الخصوصية للمتابعة.',
            ),
          ),
        ),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isSubmitting = true;
    });

    final SignUpDraftData draft = SignUpDraftData(
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      acceptedTerms: _acceptedTerms,
    );

    if (SupabaseService.isInitialized) {
      try {
        final AuthActionResult result = await AuthRepository.signUpWithEmail(
          fullName: draft.fullName,
          email: draft.email,
          password: _passwordController.text,
        );
        if (!mounted) return;
        setState(() {
          _isSubmitting = false;
        });

        if (result.requiresEmailConfirmation) {
          await showDialog<void>(
            context: context,
            builder: (BuildContext dialogContext) {
              return AlertDialog(
                title: Text(dialogContext.tr('Confirm Your Email', 'تأكيد البريد الإلكتروني')),
                content: Text(
                  dialogContext.tr(
                    'Your SEHATI account was created! Please check ${draft.email} and click the confirmation link, then sign in.',
                    'تم إنشاء حسابك في SEHATI! يرجى التحقق من ${draft.email} والضغط على رابط التأكيد ثم تسجيل الدخول.',
                  ),
                  style: AppTextStyles.bodyMedium,
                ),
                actions: <Widget>[
                  TextButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                      _handleSignInTap();
                    },
                    child: Text(dialogContext.tr('Go to Sign In', 'الذهاب لتسجيل الدخول')),
                  ),
                ],
              );
            },
          );
          return;
        }

        _showSuccessAndProceed(draft, delayMs: 900);
      } catch (error) {
        if (!mounted) return;
        setState(() {
          _isSubmitting = false;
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

    _submitTimer?.cancel();
    _submitTimer = Timer(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
      });
      _showSuccessAndProceed(draft, delayMs: 1400);
    });
  }

  void _showSuccessAndProceed(SignUpDraftData draft, {required int delayMs}) {
    bool isDialogOpen = true;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return SignUpSuccessDialog(firstName: draft.firstName);
      },
    ).whenComplete(() {
      isDialogOpen = false;
    });

    _dialogTimer?.cancel();
    _dialogTimer = Timer(Duration(milliseconds: delayMs), () {
      if (!mounted) return;
      if (isDialogOpen) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      widget.onSignUpSuccess?.call(draft);
    });
  }

  void _handleSignInTap() {
    if (widget.onSignInTap != null) {
      widget.onSignInTap!();
      return;
    }
    Navigator.of(context).maybePop();
  }

  InputDecoration _softFieldDecoration({
    required BuildContext context,
    required String hintText,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return InputDecoration(
      hintText: hintText,
      filled: true,
      fillColor: Theme.of(context).scaffoldBackgroundColor,
      prefixIcon: Icon(
        prefixIcon,
        size: 20.0,
        color: colors.onSurfaceVariant,
      ),
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: AppRadius.thumbnailBorderRadius,
        borderSide: BorderSide(color: colors.outline, width: 1.0),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: AppRadius.thumbnailBorderRadius,
        borderSide: BorderSide(color: colors.outline, width: 1.0),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool emailValid = _isEmailValid;
    final bool passwordsMatch = _passwordsMatch;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenMargin,
            AppSpacing.space20,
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
              const SignUpHeader(),
              const SizedBox(height: AppSpacing.space20),
              SehatiCard(
                padding: AppSpacing.cardPadding,
                borderRadius: AppRadius.card,
                elevation: SehatiElevationLevel.level1,
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      // Full Name
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            context.tr('Full Name', 'الاسم الكامل'),
                            style: AppTextStyles.labelChip.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            context.tr('Required', 'مطلوب'),
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6.0),
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        style: AppTextStyles.bodyMediumStrong.copyWith(
                          color: colors.onSurface,
                        ),
                        decoration: _softFieldDecoration(
                          context: context,
                          hintText: context.tr('Enter your full name', 'أدخل اسمك الكامل'),
                          prefixIcon: Icons.person_outline_rounded,
                        ),
                        validator: (String? value) {
                          if (value == null || value.trim().length < 2) {
                            return context.tr(
                              'Please enter your full name',
                              'من فضلك أدخل اسمك الكامل',
                            );
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.space16),

                      // Email Address
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            context.tr('Email Address', 'البريد الإلكتروني'),
                            style: AppTextStyles.labelChip.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          AnimatedOpacity(
                            duration: AppConstants.shortAnimation,
                            opacity: emailValid ? 1.0 : 0.0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.space8,
                                vertical: 3.0,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: AppRadius.pillBorderRadius,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    size: 13.0,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 4.0),
                                  Text(
                                    context.tr('Verified format', 'صيغة صحيحة'),
                                    style: AppTextStyles.labelSmall.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6.0),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        onChanged: (_) => setState(() {}),
                        style: AppTextStyles.bodyMediumStrong.copyWith(
                          color: colors.onSurface,
                        ),
                        decoration: _softFieldDecoration(
                          context: context,
                          hintText: context.tr('Enter your email', 'أدخل بريدك الإلكتروني'),
                          prefixIcon: Icons.mail_outline_rounded,
                          suffixIcon: emailValid
                              ? const Icon(
                                  Icons.check_circle_rounded,
                                  size: 20.0,
                                  color: AppColors.primary,
                                )
                              : null,
                        ),
                        validator: (String? value) {
                          if (value == null || value.trim().isEmpty) {
                            return context.tr(
                              'Please enter your email address',
                              'من فضلك أدخل البريد الإلكتروني',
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
                      const SizedBox(height: AppSpacing.space16),

                      // Password
                      Text(
                        context.tr('Password', 'كلمة المرور'),
                        style: AppTextStyles.labelChip.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6.0),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.next,
                        onChanged: (_) => setState(() {}),
                        style: AppTextStyles.bodyMediumStrong.copyWith(
                          color: colors.onSurface,
                        ),
                        decoration: _softFieldDecoration(
                          context: context,
                          hintText: context.tr('Create strong password', 'أنشئ كلمة مرور قوية'),
                          prefixIcon: Icons.lock_outline_rounded,
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                            tooltip: context.tr('Toggle password visibility', 'إظهار/إخفاء كلمة المرور'),
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 20.0,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        validator: (String? value) {
                          if (value == null || value.length < 8) {
                            return context.tr(
                              'Use at least 8 characters',
                              'استخدم ٨ أحرف على الأقل',
                            );
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.space8),
                      PasswordStrengthMeter(strength: _passwordStrength),
                      const SizedBox(height: AppSpacing.space16),

                      // Confirm Password
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            context.tr('Confirm Password', 'تأكيد كلمة المرور'),
                            style: AppTextStyles.labelChip.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.space8,
                              vertical: 3.0,
                            ),
                            decoration: BoxDecoration(
                              color: passwordsMatch
                                  ? AppColors.primaryContainer
                                  : AppColors.errorContainer,
                              borderRadius: AppRadius.pillBorderRadius,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Icon(
                                  passwordsMatch
                                      ? Icons.check_rounded
                                      : Icons.close_rounded,
                                  size: 13.0,
                                  color: passwordsMatch
                                      ? AppColors.primaryDark
                                      : AppColors.error,
                                ),
                                const SizedBox(width: 4.0),
                                Text(
                                  passwordsMatch
                                      ? context.tr('Passwords match', 'كلمات المرور متطابقة')
                                      : context.tr('Do not match', 'غير متطابقة'),
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: passwordsMatch
                                        ? AppColors.primaryDark
                                        : AppColors.error,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6.0),
                      TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: _obscureConfirmPassword,
                        textInputAction: TextInputAction.done,
                        onChanged: (_) => setState(() {}),
                        onFieldSubmitted: (_) => _handleCreateAccount(),
                        style: AppTextStyles.bodyMediumStrong.copyWith(
                          color: colors.onSurface,
                        ),
                        decoration: _softFieldDecoration(
                          context: context,
                          hintText: context.tr('Repeat password', 'أعد كتابة كلمة المرور'),
                          prefixIcon: Icons.lock_reset_rounded,
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                _obscureConfirmPassword =
                                    !_obscureConfirmPassword;
                              });
                            },
                            tooltip: context.tr('Toggle confirm password visibility', 'إظهار/إخفاء التأكيد'),
                            icon: Icon(
                              passwordsMatch
                                  ? Icons.done_all_rounded
                                  : (_obscureConfirmPassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined),
                              size: 20.0,
                              color: passwordsMatch
                                  ? AppColors.primary
                                  : colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        validator: (String? value) {
                          if (value == null || value.isEmpty) {
                            return context.tr(
                              'Please confirm your password',
                              'من فضلك أكد كلمة المرور',
                            );
                          }
                          if (value != _passwordController.text) {
                            return context.tr(
                              'Passwords do not match',
                              'كلمات المرور غير متطابقة',
                            );
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.space16),

                      // Terms & Privacy Acceptance
                      InkWell(
                        onTap: () {
                          setState(() {
                            _acceptedTerms = !_acceptedTerms;
                          });
                        },
                        borderRadius: AppRadius.checkboxBorderRadius,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              AnimatedContainer(
                                duration: AppConstants.shortAnimation,
                                width: 20.0,
                                height: 20.0,
                                margin: const EdgeInsets.only(top: 2.0),
                                decoration: BoxDecoration(
                                  color: _acceptedTerms
                                      ? AppColors.primary
                                      : colors.surfaceContainerHighest,
                                  borderRadius:
                                      AppRadius.checkboxBorderRadius,
                                  border: _acceptedTerms
                                      ? null
                                      : Border.all(color: colors.outline),
                                ),
                                child: _acceptedTerms
                                    ? const Icon(
                                        Icons.check_rounded,
                                        size: 14.0,
                                        color: AppColors.onPrimary,
                                      )
                                    : null,
                              ),
                              const SizedBox(width: AppSpacing.space12),
                              Expanded(
                                child: RichText(
                                  text: TextSpan(
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: colors.onSurfaceVariant,
                                      height: 1.45,
                                    ),
                                    children: <InlineSpan>[
                                      TextSpan(
                                        text: context.tr('I agree to the ', 'أوافق على '),
                                      ),
                                      TextSpan(
                                        text: context.tr('Terms of Service', 'شروط الاستخدام'),
                                        recognizer: _termsRecognizer,
                                        style: AppTextStyles.bodySmall.copyWith(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w600,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                      TextSpan(
                                        text: context.tr(
                                          ' and acknowledge the clinical ',
                                          ' وأقر بالاطلاع على ',
                                        ),
                                      ),
                                      TextSpan(
                                        text: context.tr('Privacy Policy', 'سياسة الخصوصية'),
                                        recognizer: _privacyRecognizer,
                                        style: AppTextStyles.bodySmall.copyWith(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w600,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                      const TextSpan(text: '.'),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space16),

                      // Create Account CTA
                      CustomButton(
                        text: _isSubmitting
                            ? context.tr('Setting up account...', 'جاري إعداد الحساب...')
                            : context.tr('Create Account', 'إنشاء حساب'),
                        trailingIcon: const Icon(Icons.arrow_forward_rounded),
                        borderRadius: AppRadius.sm,
                        isLoading: _isSubmitting,
                        onPressed: _handleCreateAccount,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.space16),

              // Security Note Pill
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space12,
                    vertical: 6.0,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest.withValues(alpha: 0.75),
                    borderRadius: AppRadius.pillBorderRadius,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(
                        Icons.shield_outlined,
                        size: 16.0,
                        color: AppColors.accentAI,
                      ),
                      const SizedBox(width: AppSpacing.space8),
                      Flexible(
                        child: Text(
                          context.tr(
                            AuthMockData.signUpSecurityNote,
                            'تشفير متقدم وحماية كاملة لبياناتك الصحية',
                          ),
                          style: AppTextStyles.labelSmall.copyWith(
                            color: colors.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.space20),

              // Sign In Footer Link
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    context.tr('Already have an account?', 'لديك حساب بالفعل؟'),
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 4.0),
                  InkWell(
                    onTap: _handleSignInTap,
                    borderRadius: AppRadius.buttonBorderRadius,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4.0,
                        vertical: 2.0,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            context.tr('Sign In', 'تسجيل الدخول'),
                            style: AppTextStyles.labelButton.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 2.0),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 18.0,
                            color: AppColors.primary,
                          ),
                        ],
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
