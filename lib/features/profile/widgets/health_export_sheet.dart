import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../shared/repositories/auth_repository.dart';
import '../../../shared/repositories/user_profile_repository.dart';
import 'settings_components.dart';

/// Interactive modal sheet for exporting live health records (`pdf` or `csv`)
/// directly to the phone's `Downloads/SEHATI/` folder, with preview & copy.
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
  String? _errorMessage;
  String? _inlineNotice;

  Future<void> _runExport(String format) async {
    if (_isExporting) return;
    setState(() {
      _isExporting = true;
      _errorMessage = null;
      _inlineNotice = null;
    });
    try {
      final HealthExportResult res =
          await UserProfileRepository.exportPersonalHealthData(format: format);
      if (!mounted) return;
      if (res.savedPath == null) {
        setState(() {
          _result = res;
          _inlineNotice = context.tr(
            'Report prepared (${res.recordCount} records), but direct storage write was unavailable. Use Copy below.',
            'تم تجهيز التقرير (${res.recordCount} سجل)، لكن تعذر الحفظ المباشر على الذاكرة. استخدم زر النسخ بالأسفل.',
          );
        });
        return;
      }
      setState(() => _result = res);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = AuthRepository.friendlyErrorMessage(error);
      });
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _openExportedFile() async {
    final HealthExportResult? res = _result;
    final String? uri = res?.contentUri;
    if (res == null || uri == null) return;
    final bool opened = await UserProfileRepository.openExportedFile(
      contentUri: uri,
      format: res.format,
    );
    if (!mounted || opened) return;
    setState(() {
      _inlineNotice = context.tr(
        'Saved in ${res.savedPath ?? 'Downloads/SEHATI'} — open it via your Files app.',
        'تم الحفظ في ${res.savedPath ?? 'Downloads/SEHATI'} — افتحه من تطبيق الملفات.',
      );
    });
  }

  Future<void> _copyContent() async {
    final HealthExportResult? res = _result;
    if (res == null) return;
    await Clipboard.setData(ClipboardData(text: res.content));
    if (!mounted) return;
    setState(() {
      _inlineNotice = context.tr(
        'Copied to clipboard successfully!',
        'تم نسخ محتوى التقرير بنجاح!',
      );
    });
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
                      icon: Icons.picture_as_pdf_rounded,
                      iconColor: AppColors.accentAI,
                      title: context.tr(
                        'Clinical Health Report (PDF)',
                        'تقرير صحي متكامل (PDF)',
                      ),
                      subtitle: context.tr(
                        'Formatted report ready for your doctor or sharing',
                        'تقرير منسق جاهز للطبيب أو المشاركة والطباعة',
                      ),
                      disabled: _isExporting,
                      onTap: () => _runExport('pdf'),
                    ),
                    const SizedBox(height: AppSpacing.space8),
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
                    if (_errorMessage != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.space12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.space12),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          border: Border.all(
                            color: AppColors.error.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const Icon(
                              Icons.error_outline_rounded,
                              color: AppColors.error,
                              size: 20,
                            ),
                            const SizedBox(width: AppSpacing.space8),
                            Expanded(
                              child: Text(
                                context.tr(
                                  'Export failed: $_errorMessage',
                                  'فشل التصدير: $_errorMessage',
                                ),
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.error,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (_isExporting) ...<Widget>[
                      const SizedBox(height: AppSpacing.space16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          const SizedBox(width: AppSpacing.space8),
                          Text(
                            context.tr(
                              'Generating file & saving to Downloads...',
                              'جاري تجهيز الملف وحفظه في التنزيلات...',
                            ),
                            style: AppTextStyles.bodySmall.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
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
                        color: AppColors.primaryContainer.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.primary,
                            size: 22,
                          ),
                          const SizedBox(width: AppSpacing.space8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  context.tr(
                                    'Export Completed (${res.recordCount} records)',
                                    'تم التصدير بنجاح (${res.recordCount} سجل)',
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
                        ],
                      ),
                    ),
                    if (_inlineNotice != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.space8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space12,
                          vertical: AppSpacing.space8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppRadius.xs),
                        ),
                        child: Text(
                          _inlineNotice!,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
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
                          child: res.contentUri != null
                              ? CustomButton(
                                  text: context.tr('Open File', 'فتح الملف'),
                                  leadingIcon: const Icon(
                                    Icons.open_in_new_rounded,
                                    size: 18,
                                  ),
                                  onPressed: _openExportedFile,
                                )
                              : CustomButton(
                                  text: context.tr('Copy Report', 'نسخ التقرير'),
                                  leadingIcon: const Icon(
                                    Icons.copy_rounded,
                                    size: 18,
                                  ),
                                  onPressed: _copyContent,
                                ),
                        ),
                      ],
                    ),
                    if (res.contentUri != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.space8),
                      CustomButton(
                        text: context.tr('Copy Report Text', 'نسخ نص التقرير'),
                        variant: CustomButtonVariant.secondary,
                        leadingIcon: const Icon(Icons.copy_rounded, size: 18),
                        onPressed: _copyContent,
                      ),
                    ],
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
