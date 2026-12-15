import 'dart:io';

import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Reactive EN/AR locale controller with lightweight file persistence
/// (avoids `shared_preferences_android` JNI/Pigeon dependencies).
abstract final class AppLocaleController {
  static final ValueNotifier<Locale> notifier =
      ValueNotifier<Locale>(const Locale('ar'));

  static Locale get locale => notifier.value;

  static bool get isArabic => notifier.value.languageCode == 'ar';

  static TextDirection get textDirection =>
      isArabic ? TextDirection.rtl : TextDirection.ltr;

  static String get currentLanguageLabel =>
      isArabic ? 'العربية (Arabic)' : 'English (US)';

  static File _storageFile() =>
      File('${Directory.systemTemp.path}${Platform.pathSeparator}sehati_locale.txt');

  /// Loads the persisted language (`en` or `ar`) at app startup.
  static Future<void> loadSavedLocale() async {
    try {
      final File file = _storageFile();
      if (!await file.exists()) return;
      final String code = (await file.readAsString()).trim().toLowerCase();
      if (code == 'ar') {
        notifier.value = const Locale('ar');
      } else if (code == 'en') {
        notifier.value = const Locale('en');
      }
    } catch (_) {
      // Fall back to the default Arabic locale if temp storage is unavailable.
    }
  }

  /// Updates active locale and persists it locally.
  static Future<void> setLocale(Locale next) async {
    final Locale normalized =
        next.languageCode == 'ar' ? const Locale('ar') : const Locale('en');
    if (notifier.value != normalized) {
      notifier.value = normalized;
    }
    try {
      _storageFile().writeAsStringSync(normalized.languageCode, flush: true);
    } catch (_) {}
  }

  /// Convenience toggle between English and Arabic.
  static Future<void> toggle() =>
      setLocale(isArabic ? const Locale('en') : const Locale('ar'));

  /// Maps display labels from Settings (`English (US)` / `العربية (Arabic)`).
  static Future<void> setLanguageLabel(String label) {
    final bool arabic = label.contains('العربية') || label.toLowerCase() == 'ar';
    return setLocale(arabic ? const Locale('ar') : const Locale('en'));
  }

  /// Static translation helper for non-BuildContext call sites.
  static String tr(String en, String ar) => isArabic ? ar : en;
}

/// Concise translation helper on [BuildContext].
extension SehatiContextLocalization on BuildContext {
  bool get isArabic {
    final Locale? inherited = Localizations.maybeLocaleOf(this);
    if (inherited != null) {
      return inherited.languageCode == 'ar';
    }
    return AppLocaleController.isArabic;
  }

  String tr(String en, String ar) => isArabic ? ar : en;
}

/// Compact `EN / عربي` pill toggle for auth, onboarding, and header bars.
class LanguageToggleChip extends StatelessWidget {
  const LanguageToggleChip({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLocaleController.notifier,
      builder: (BuildContext context, Locale locale, _) {
        final bool isAr = locale.languageCode == 'ar';
        return Material(
          color: colors.surface,
          borderRadius: AppRadius.pillBorderRadius,
          child: InkWell(
            onTap: () => AppLocaleController.toggle(),
            borderRadius: AppRadius.pillBorderRadius,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                borderRadius: AppRadius.pillBorderRadius,
                border: Border.all(color: colors.outline),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.translate_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isAr ? 'EN' : 'عربي',
                    style: AppTextStyles.labelChip.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
