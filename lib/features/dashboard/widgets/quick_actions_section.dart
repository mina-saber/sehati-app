import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sehati_card.dart';

/// Quick Actions grid on Screen 09 (AI Scan Food, Log Water, Manual Log, Weight Check-in).
class QuickActionsSection extends StatelessWidget {
  const QuickActionsSection({
    required this.waterLoggedLiters,
    required this.waterGoalLiters,
    required this.waterLoggedFeedback,
    required this.lastWeightNote,
    required this.suggestedWeightKg,
    required this.onScanFoodTap,
    required this.onLogWaterTap,
    required this.onManualLogTap,
    required this.onWeightCheckInTap,
    super.key,
  });

  final double waterLoggedLiters;
  final double waterGoalLiters;
  final bool waterLoggedFeedback;
  final String lastWeightNote;
  final double suggestedWeightKg;
  final VoidCallback onScanFoodTap;
  final VoidCallback onLogWaterTap;
  final VoidCallback onManualLogTap;
  final VoidCallback onWeightCheckInTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String localizedWeightNote = context.isArabic
        ? lastWeightNote
            .replaceAll('Last recorded:', 'آخر تسجيل:')
            .replaceAll('(Just now)', '(الآن)')
            .replaceAll('No weight logged yet', 'لم يتم تسجيل وزن بعد')
        : lastWeightNote;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          context.tr('Quick Actions', 'إجراءات سريعة'),
          style: AppTextStyles.titleMedium.copyWith(color: colors.onSurface),
        ),
        const SizedBox(height: AppSpacing.space8),
        // Primary Indigo AI Scan Food Banner
        Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: <Color>[Color(0xFF4648D4), Color(0xFF6366F1)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: AppRadius.cardBorderRadius,
            boxShadow: AppShadows.level3AI,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: AppRadius.cardBorderRadius,
            child: InkWell(
              onTap: onScanFoodTap,
              borderRadius: AppRadius.cardBorderRadius,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.space16),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: const Icon(
                        Icons.photo_camera_rounded,
                        color: AppColors.onPrimary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            context.tr('AI Scan Food', 'تحليل الوجبة بالـ AI'),
                            style: AppTextStyles.titleSmall.copyWith(
                              color: AppColors.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            context.tr(
                              'Instant lens calorie & macro breakdown',
                              'حساب فوري للسعرات والماكروز بالصورة',
                            ),
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.onPrimary.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space8),
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_forward_rounded,
                        color: AppColors.onPrimary,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space8),
        // Two-column row: Log Water & Manual Log
        Row(
          children: <Widget>[
            Expanded(
              child: SehatiCard(
                padding: const EdgeInsets.all(AppSpacing.space12),
                onTap: onLogWaterTap,
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.secondaryContainer,
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                      ),
                      child: const Icon(
                        Icons.water_drop_rounded,
                        size: 20,
                        color: AppColors.secondary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            context.tr('Log Water', 'تسجيل الماء'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelChip.copyWith(
                              color: colors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          RichText(
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            text: TextSpan(
                              style: AppTextStyles.tabular(
                                AppTextStyles.bodySmall.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                              children: <InlineSpan>[
                                TextSpan(
                                  text:
                                      '${waterLoggedLiters.toStringAsFixed(2).replaceAll(RegExp(r'0$'), '')} / ${waterGoalLiters.toStringAsFixed(1)}L ',
                                ),
                                TextSpan(
                                  text: waterLoggedFeedback
                                      ? context.tr('Logged!', 'تم التسجيل!')
                                      : context.tr('+250ml', '+٢٥٠ مل'),
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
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
            ),
            const SizedBox(width: AppSpacing.space8),
            Expanded(
              child: SehatiCard(
                padding: const EdgeInsets.all(AppSpacing.space12),
                onTap: onManualLogTap,
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                      ),
                      child: const Icon(
                        Icons.edit_note_rounded,
                        size: 20,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            context.tr('Manual Log', 'تسجيل يدوي'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelChip.copyWith(
                              color: colors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            context.tr('Search database', 'بحث في الأطعمة'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space8),
        // Weight Check-in Row
        SehatiCard(
          padding: const EdgeInsets.all(AppSpacing.space12),
          onTap: onWeightCheckInTap,
          child: Row(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
                child: Icon(
                  Icons.monitor_weight_outlined,
                  size: 20,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(width: AppSpacing.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      context.tr('Weight Check-in', 'تسجيل الوزن'),
                      style: AppTextStyles.labelChip.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      localizedWeightNote,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
                child: Text(
                  context.tr(
                    'Log ${suggestedWeightKg.toStringAsFixed(1)} kg',
                    'سجّل ${suggestedWeightKg.toStringAsFixed(1)} كجم',
                  ),
                  style: AppTextStyles.tabular(
                    AppTextStyles.labelChip.copyWith(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w600,
                    ),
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
