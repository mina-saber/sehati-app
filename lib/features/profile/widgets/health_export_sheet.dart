import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../shared/repositories/auth_repository.dart';
import '../../../shared/repositories/user_profile_repository.dart';
import 'profile_toast.dart';
import 'settings_components.dart';

/// Interactive modal sheet for exporting live health records (`csv`, `json`,
/// or `summary`) with file saving and one-tap clipboard copy.
class HealthExportSheet {
  static Future<void> show(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext sheetContext) => const _HealthExportSheetBody(),
    );
  }
}

class _HealthExportSheetBody extends StatefulWidget {
  const _HealthExportSheetBody();

  @override
  State<_HealthExportSheetBody> createState() => _HealthExportSheetBodyState();
}

class _HealthExportSheetBodyState extends State<_HealthExportSheetBody> {
  bool _isExporting = false;
  HealthExportResult? _result;

  Future<void> _runExport(String format) async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    try {
      final HealthExportResult res =
          await UserProfileRepository.exportPersonalHealthData(format: format);
      if (!mounted) return;
      setState(() => _result = res);
    } catch (error) {
      if (!mounted) return;
      showProfileToast(
        context,
        AuthRepository.friendlyErrorMessage(error),
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _copyContent() async {
    final HealthExportResult? res = _result;
    if (res == null) return;
    await Clipboard.setData(ClipboardData(text: res.content));
    if (!mounted) return;
    showProfileToast(
      context,
      context.tr(
        'Health export copied to clipboard!',
        'تم نسخ ملف التصدير إلى الحافظة!',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final HealthExportResult? res = _result;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.82,
      ),
      child: SingleChildScrollView(
        child: SettingsSheetContainer(
          title: context.tr(
            'Export Personal Health Data',
            'تصدير البيانات الصحية الشخصية',
          ),
          subtitle: context.tr(
            'Generate a live report from your SEHATI profile, nutrition logs & weights',
            'إنشاء تقرير حي من ملفك وسجلات التغذية والوزن والتمارين',
          ),
          leadingIcon: Icons.download_for_offline_outlined,
          leadingBackground: AppColors.primaryContainer,
          leadingColor: AppColors.primaryDark,
          child: res == null
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    _FormatTile(
                      icon: Icons.table_chart_outlined,
                      iconColor: AppColors.primary,
                      title: context.tr(
                        'Spreadsheet Logs (CSV)',
                        'جداول البيانات (CSV / Excel)',
                      ),
                      subtitle: context.tr(
                        'Meals, daily macros, weigh-ins & workouts',
                        'الوجبات اليومية، الوزن والتمارين بصيغة Excel',
                      ),
                      disabled: _isExporting,
                      onTap: () => _runExport('csv'),
                    ),
                    const SizedBox(height: AppSpacing.space8),
                    _FormatTile(
                      icon: Icons.description_outlined,
                      iconColor: AppColors.accentAI,
                      title: context.tr(
                        'Clinical Summary Report (TXT)',
                        'ملخص طبي منسق (TXT)',
                      ),
                      subtitle: context.tr(
                        'Readable report for your doctor or dietitian',
                        'تقرير واضح جاهز للطبيب أو أخصائي التغذية',
                      ),
                      disabled: _isExporting,
                      onTap: () => _runExport('summary'),
                    ),
                    const SizedBox(height: AppSpacing.space8),
                    _FormatTile(
                      icon: Icons.data_object_rounded,
                      iconColor: AppColors.secondary,
                      title: context.tr(
                        'Full Data Backup (JSON)',
                        'نسخة احتياطية كاملة (JSON)',
                      ),
                      subtitle: context.tr(
                        'Structured machine-readable health archive',
                        'أرشيف كامل للبيانات بصيغة JSON',
                      ),
                      disabled: _isExporting,
                      onTap: () => _runExport('json'),
                    ),
                    if (_isExporting) ...<Widget>[
                      const SizedBox(height: AppSpacing.space16),
                      const Center(child: CircularProgressIndicator()),
                    ],
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.space12),
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            context.tr(
                              'Export Ready (${res.recordCount} records)',
                              'التصدير جاهز (${res.recordCount} سجل)',
                            ),
                            style: AppTextStyles.titleSmall.copyWith(
                              color: AppColors.primaryDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            res.savedPath != null
                                ? context.tr(
                                    'Saved to: ${res.savedPath}',
                                    'تم الحفظ في: ${res.savedPath}',
                                  )
                                : context.tr(
                                    'Ready to copy (${res.fileName})',
                                    'جاهز للنسخ (${res.fileName})',
                                  ),
                            style: AppTextStyles.bodySmall.copyWith(
                              color: colors.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space12),
                    Container(
                      height: 180,
                      padding: const EdgeInsets.all(AppSpacing.space12),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(color: colors.outline),
                      ),
                      child: SingleChildScrollView(
                        child: SelectableText(
                          res.content,
                          style: AppTextStyles.bodySmall.copyWith(
                            fontFamily: 'monospace',
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space12),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: CustomButton(
                            text: context.tr('Another Format', 'صيغة أخرى'),
                            variant: CustomButtonVariant.secondary,
                            onPressed: () => setState(() => _result = null),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.space8),
                        Expanded(
                          child: CustomButton(
                            text: context.tr('Copy Report', 'نسخ التقرير'),
                            leadingIcon: const Icon(Icons.copy_rounded, size: 18),
                            onPressed: _copyContent,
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

class _FormatTile extends StatelessWidget {
  const _FormatTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.disabled,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool disabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return ListTile(
      enabled: !disabled,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      tileColor: colors.surfaceContainerHighest.withValues(alpha: 0.55),
      leading: Icon(icon, color: iconColor),
      title: Text(
        title,
        style: AppTextStyles.titleSmall.copyWith(color: colors.onSurface),
      ),
      subtitle: Text(
        subtitle,
        style: AppTextStyles.bodySmall.copyWith(color: colors.onSurfaceVariant),
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}
