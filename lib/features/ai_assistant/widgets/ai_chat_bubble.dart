import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../data/ai_assistant_models.dart';

/// Chat message bubble supporting user prompts, metabolic breakdowns, and recipes.
class AiChatBubble extends StatelessWidget {
  const AiChatBubble({
    required this.message,
    super.key,
    this.onAddRecipeToDiary,
    this.onSpeakPressed,
    this.isSpeaking = false,
  });

  final AiChatMessage message;
  final ValueChanged<RecipeRecommendation>? onAddRecipeToDiary;
  final VoidCallback? onSpeakPressed;
  final bool isSpeaking;

  @override
  Widget build(BuildContext context) {
    if (message.sender == ChatSender.user) {
      return _UserBubble(message: message);
    }
    return _CoachBubble(
      message: message,
      onAddRecipeToDiary: onAddRecipeToDiary,
      onSpeakPressed: onSpeakPressed,
      isSpeaking: isSpeaking,
    );
  }
}

class _UserBubble extends StatelessWidget {
  const _UserBubble({required this.message});

  final AiChatMessage message;

  @override
  Widget build(BuildContext context) {
    final double maxBubbleWidth = MediaQuery.sizeOf(context).width * 0.80;

    return Align(
      alignment: Alignment.centerRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxBubbleWidth),
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.space16,
            AppSpacing.space12,
            AppSpacing.space16,
            AppSpacing.space12,
          ),
          decoration: const BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(4),
              bottomLeft: Radius.circular(18),
              bottomRight: Radius.circular(18),
            ),
            boxShadow: AppShadows.level1,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                message.text,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.onPrimary,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    message.timestampLabel,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.onPrimary.withValues(alpha: 0.8),
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    message.isRead
                        ? Icons.done_all_rounded
                        : Icons.done_rounded,
                    size: 14,
                    color: AppColors.onPrimary.withValues(alpha: 0.85),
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

class _CoachBubble extends StatelessWidget {
  const _CoachBubble({
    required this.message,
    this.onAddRecipeToDiary,
    this.onSpeakPressed,
    this.isSpeaking = false,
  });

  final AiChatMessage message;
  final ValueChanged<RecipeRecommendation>? onAddRecipeToDiary;
  final VoidCallback? onSpeakPressed;
  final bool isSpeaking;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool isDark = colors.brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 32,
          height: 32,
          margin: const EdgeInsets.only(top: 4),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.bottomLeft,
              end: Alignment.topRight,
              colors: <Color>[
                AppColors.accentAI,
                AppColors.primary,
              ],
            ),
            boxShadow: AppShadows.level1,
          ),
          child: const Icon(
            Icons.hub_rounded,
            color: AppColors.onPrimary,
            size: 17,
          ),
        ),
        const SizedBox(width: AppSpacing.space8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 6),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      context.tr('SEHATI Coach', 'مدرب SEHATI'),
                      style: AppTextStyles.labelChip.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (message.coachModeBadge != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accentAIContainer,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          message.coachModeBadge!,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.accentAI,
                            fontWeight: FontWeight.w700,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    if (onSpeakPressed != null)
                      InkWell(
                        onTap: onSpeakPressed,
                        borderRadius: AppRadius.pillBorderRadius,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                isSpeaking
                                    ? Icons.stop_circle_outlined
                                    : Icons.volume_up_outlined,
                                size: 15,
                                color: AppColors.accentAI,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                isSpeaking
                                    ? context.tr('Stop', 'إيقاف')
                                    : context.tr('Listen', 'استماع'),
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: AppColors.accentAI,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.space16),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(18),
                    bottomLeft: Radius.circular(18),
                    bottomRight: Radius.circular(18),
                  ),
                  border: Border.all(
                    color: isDark ? colors.outline : AppColors.border,
                    width: 0.8,
                  ),
                  boxShadow: isDark ? null : AppShadows.level1,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      message.text,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: colors.onSurface,
                        height: 1.45,
                      ),
                    ),
                    if (message.metabolicBreakdown != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.space12),
                      _MetabolicBreakdownSection(
                        breakdown: message.metabolicBreakdown!,
                      ),
                    ],
                    if (message.recipeRecommendation != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.space12),
                      _RecipeCardSection(
                        recipe: message.recipeRecommendation!,
                        onAddRecipeToDiary: onAddRecipeToDiary,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetabolicBreakdownSection extends StatelessWidget {
  const _MetabolicBreakdownSection({required this.breakdown});

  final MetabolicBreakdown breakdown;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: _MetricTile(
                label: 'REMAINING ENERGY',
                value: '${breakdown.remainingCalories}',
                unit: 'kcal',
                valueColor: AppColors.primary,
                progress: breakdown.caloriesProgress,
              ),
            ),
            const SizedBox(width: AppSpacing.space8),
            Expanded(
              child: _MetricTile(
                label: 'REMAINING PROTEIN',
                value: '${breakdown.remainingProteinGrams}',
                unit: 'g',
                valueColor: AppColors.accentAI,
                progress: breakdown.proteinProgress,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space12),
        RichText(
          text: TextSpan(
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
              fontSize: 12.5,
              height: 1.4,
            ),
            children: <TextSpan>[
              const TextSpan(text: "You've successfully hit "),
              TextSpan(
                text: '${breakdown.consumedProteinGrams}g',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              TextSpan(
                text:
                    ' of your daily ${breakdown.targetProteinGrams}g goal!',
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space12),
        Container(
          padding: const EdgeInsets.all(AppSpacing.space12),
          decoration: BoxDecoration(
            color: AppColors.secondaryContainer.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(
                  Icons.lightbulb_outline_rounded,
                  color: AppColors.secondary,
                  size: 18,
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textPrimary,
                      height: 1.4,
                    ),
                    children: <TextSpan>[
                      TextSpan(
                        text: 'Suggestion: ',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(text: breakdown.suggestionText),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.unit,
    required this.valueColor,
    required this.progress,
  });

  final String label;
  final String value;
  final String unit;
  final Color valueColor;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.space12),
      decoration: BoxDecoration(
        color: AppColors.accentAIContainer.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              fontSize: 10,
              letterSpacing: 0.6,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: <Widget>[
                Text(
                  value,
                  style: AppTextStyles.headlineMedium.copyWith(
                    color: valueColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  unit,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: valueColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: AppRadius.pillBorderRadius,
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation<Color>(valueColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecipeCardSection extends StatelessWidget {
  const _RecipeCardSection({
    required this.recipe,
    this.onAddRecipeToDiary,
  });

  final RecipeRecommendation recipe;
  final ValueChanged<RecipeRecommendation>? onAddRecipeToDiary;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: AppColors.border, width: 0.8),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Stack(
                children: <Widget>[
                  Image.asset(
                    recipe.imageAssetPath,
                    height: 118,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.textPrimary.withValues(alpha: 0.72),
                        borderRadius: AppRadius.pillBorderRadius,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(
                            Icons.timer_outlined,
                            color: AppColors.onPrimary,
                            size: 13,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            recipe.prepTimeLabel,
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.onPrimary,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.space12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      recipe.title,
                      style: AppTextStyles.titleSmall.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      recipe.ingredientsSummary,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.space12,
                        vertical: AppSpacing.space8,
                      ),
                      decoration: BoxDecoration(
                        color:
                            AppColors.accentAIContainer.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Expanded(
                            child: _RecipeMacroCol(
                              label: 'CALORIES',
                              value: '${recipe.calories} kcal',
                              valueColor: AppColors.primary,
                            ),
                          ),
                          Expanded(
                            child: _RecipeMacroCol(
                              label: 'PROTEIN',
                              value: '${recipe.proteinGrams}g',
                              valueColor: AppColors.accentAI,
                            ),
                          ),
                          Expanded(
                            child: _RecipeMacroCol(
                              label: 'NET BUFFER',
                              value: '+${recipe.netBufferKcal} kcal',
                              valueColor: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space12),
        _buildSummaryRichText(recipe.summaryText),
        const SizedBox(height: AppSpacing.space12),
        CustomButton(
          text: recipe.isAddedToDiary
              ? 'Added to Dinner Diary'
              : 'Add to Dinner Diary',
          height: 44,
          borderRadius: AppRadius.sm,
          variant: recipe.isAddedToDiary
              ? CustomButtonVariant.secondary
              : CustomButtonVariant.primary,
          leadingIcon: Icon(
            recipe.isAddedToDiary
                ? Icons.check_circle_rounded
                : Icons.add_circle_outline_rounded,
            size: 18,
            color: recipe.isAddedToDiary ? AppColors.primary : null,
          ),
          onPressed: onAddRecipeToDiary == null
              ? null
              : () => onAddRecipeToDiary!(recipe),
        ),
      ],
    );
  }

  Widget _buildSummaryRichText(String summary) {
    const String highlight = '36g lean protein';
    final int index = summary.indexOf(highlight);
    final TextStyle baseStyle = AppTextStyles.bodySmall.copyWith(
      color: AppColors.textSecondary,
      height: 1.4,
    );

    if (index == -1) {
      return Text(summary, style: baseStyle);
    }

    return RichText(
      text: TextSpan(
        style: baseStyle,
        children: <TextSpan>[
          TextSpan(text: summary.substring(0, index)),
          const TextSpan(
            text: highlight,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(text: summary.substring(index + highlight.length)),
        ],
      ),
    );
  }
}

class _RecipeMacroCol extends StatelessWidget {
  const _RecipeMacroCol({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.labelSmall.copyWith(
            fontSize: 9.5,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: AppTextStyles.labelButton.copyWith(
              color: valueColor,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}
