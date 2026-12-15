import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/ai_assistant_models.dart';

/// Quick prompt chips and chat message composer pinned above bottom navigation.
class AiChatComposer extends StatelessWidget {
  const AiChatComposer({
    required this.formKey,
    required this.controller,
    required this.promptChips,
    required this.isVoiceListening,
    required this.onSend,
    required this.onVoiceToggle,
    required this.onPromptChipTap,
    super.key,
    this.focusNode,
    this.isTranscribing = false,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final List<QuickPromptChip> promptChips;
  final bool isVoiceListening;
  final bool isTranscribing;
  final VoidCallback onSend;
  final VoidCallback onVoiceToggle;
  final ValueChanged<QuickPromptChip> onPromptChipTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final Color bg = Theme.of(context).scaffoldBackgroundColor;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            bg.withValues(alpha: 0.0),
            bg.withValues(alpha: 0.94),
            bg,
          ],
          stops: const <double>[0.0, 0.25, 1.0],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(
        0,
        AppSpacing.space8,
        0,
        AppSpacing.space12,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: AppSpacing.screenHorizontalPadding,
              itemCount: promptChips.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(width: AppSpacing.space8),
              itemBuilder: (BuildContext context, int index) {
                final QuickPromptChip chip = promptChips[index];
                return ActionChip(
                  onPressed: () => onPromptChipTap(chip),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  backgroundColor:
                      colors.tertiaryContainer.withValues(alpha: 0.72),
                  side: BorderSide(
                    color: AppColors.accentAI.withValues(alpha: 0.12),
                  ),
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space8,
                    vertical: 2,
                  ),
                  avatar: Icon(
                    chip.icon,
                    size: 16,
                    color: chip.iconColor,
                  ),
                  label: Text(
                    chip.label,
                    style: AppTextStyles.labelChip.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.space8),
          Padding(
            padding: AppSpacing.screenHorizontalPadding,
            child: Form(
              key: formKey,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: isVoiceListening
                        ? AppColors.accentAI
                        : colors.outline,
                    width: isVoiceListening ? 1.4 : 1.0,
                  ),
                  boxShadow: AppShadows.level2,
                ),
                child: Row(
                  children: <Widget>[
                    InkWell(
                      onTap: isTranscribing ? null : onVoiceToggle,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      child: AnimatedContainer(
                        duration: AppConstants.shortAnimation,
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isVoiceListening
                              ? AppColors.accentAI
                              : AppColors.accentAIContainer,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: isTranscribing
                            ? const Center(
                                child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.accentAI,
                                  ),
                                ),
                              )
                            : Icon(
                                isVoiceListening
                                    ? Icons.graphic_eq_rounded
                                    : Icons.mic_none_rounded,
                                color: isVoiceListening
                                    ? AppColors.onPrimary
                                    : AppColors.accentAI,
                                size: 20,
                              ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space8),
                    Expanded(
                      child: TextFormField(
                        controller: controller,
                        focusNode: focusNode,
                        textInputAction: TextInputAction.send,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (String? value) {
                          if (value == null || value.trim().isEmpty) {
                            return context.tr(
                              'Enter a nutrition question',
                              'اكتب سؤالك الغذائي أولاً',
                            );
                          }
                          return null;
                        },
                        onFieldSubmitted: (_) => onSend(),
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: colors.onSurface,
                        ),
                        decoration: InputDecoration(
                          hintText: isTranscribing
                              ? context.tr(
                                  'Converting voice to text...',
                                  'جاري تحويل الصوت إلى نص...',
                                )
                              : isVoiceListening
                                  ? context.tr(
                                      'Listening... tap mic again to send',
                                      'أستمع الآن... اضغط المايك مجدداً للإرسال',
                                    )
                                  : context.tr(
                                      'Ask SEHATI AI anything about your diet...',
                                      'اسأل مساعد SEHATI الذكي عن نظامك الغذائي...',
                                    ),
                          hintStyle: AppTextStyles.bodyMedium.copyWith(
                            color: (isVoiceListening || isTranscribing)
                                ? AppColors.accentAI
                                : colors.onSurfaceVariant,
                          ),
                          errorStyle: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.error,
                            fontSize: 11,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          focusedErrorBorder: InputBorder.none,
                          filled: false,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.space4,
                            vertical: AppSpacing.space8,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space8),
                    InkWell(
                      onTap: onSend,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: const Icon(
                          Icons.arrow_upward_rounded,
                          color: AppColors.onPrimary,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
