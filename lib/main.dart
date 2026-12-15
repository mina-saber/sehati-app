import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/localization/app_localizations.dart';
import 'core/supabase/supabase_service.dart';
import 'core/theme/app_theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppLocaleController.loadSavedLocale();
  await AppThemeController.loadSavedThemeMode();
  await SupabaseService.initialize();
  runApp(const ProviderScope(child: SehatiApp()));
}
