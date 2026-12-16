import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase/supabase_service.dart';
import '../../features/dashboard/data/dashboard_mock_data.dart';
import '../../features/food_diary/data/food_diary_mock_data.dart';
import '../../features/food_diary/data/food_diary_models.dart';
import 'daily_sync_notifier.dart';
import 'user_profile_repository.dart';

/// Repository powering Screen 09 (Home Dashboard), Screen 13 (Food Diary),
/// and Screen 12 (Add Food / Catalog Search / Barcode / Missing Product Request).
abstract final class DailyTrackingRepository {
  static String isoDate(DateTime date) =>
      DateTime(date.year, date.month, date.day)
          .toIso8601String()
          .split('T')
          .first;

  static String formatFriendlyDate(DateTime date) {
    const List<String> weekdays = <String>[
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const List<String> months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
  }

  static String greetingForHour(int hour, String firstName) {
    if (hour < 12) return 'Good morning, $firstName';
    if (hour < 17) return 'Good afternoon, $firstName';
    return 'Good evening, $firstName';
  }

  /// Loads today's live dashboard state from Supabase for the active user.
  ///
  /// Returns `DashboardMockData.initialDashboard` when Supabase is offline or
  /// uninitialized (e.g. during widget tests).
  static Future<HomeDashboardState> fetchDashboardState() async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) {
      return DashboardMockData.initialDashboard;
    }

    final DateTime now = DateTime.now();
    final String todayIso = isoDate(now);

    try {
      final List<dynamic> fetched = await Future.wait<dynamic>(<Future<dynamic>>[
        client
            .from('user_profiles')
            .select('full_name, streak_days, current_weight_kg, avatar_url')
            .eq('id', user.id)
            .maybeSingle(),
        client
            .from('user_goals')
            .select(
              'daily_calorie_target, protein_target_g, carbs_target_g, fats_target_g, water_target_liters, target_weight_kg',
            )
            .eq('user_id', user.id)
            .eq('is_active', true)
            .order('created_at', ascending: false)
            .limit(1)
            .maybeSingle(),
        client
            .from('daily_nutrition_summaries')
            .select('water_ml, burned_calories')
            .eq('user_id', user.id)
            .eq('summary_date', todayIso)
            .maybeSingle(),
        client
            .from('food_logs')
            .select(
              'id, meal_type, custom_name, calories, protein_g, carbs_g, fat_g, source_type, logged_at, food_products(name), meals(title)',
            )
            .eq('user_id', user.id)
            .eq('logged_date', todayIso)
            .order('logged_at', ascending: true),
        client
            .from('weight_records')
            .select('weight_kg, recorded_date')
            .eq('user_id', user.id)
            .order('recorded_date', ascending: false)
            .order('created_at', ascending: false)
            .limit(1)
            .maybeSingle(),
      ]);

      final Map<String, dynamic>? profileRow =
          fetched[0] as Map<String, dynamic>?;
      final Map<String, dynamic>? goalRow = fetched[1] as Map<String, dynamic>?;
      final Map<String, dynamic>? summaryRow =
          fetched[2] as Map<String, dynamic>?;
      final List<dynamic> foodRows = fetched[3] as List<dynamic>;
      final Map<String, dynamic>? latestWeightRow =
          fetched[4] as Map<String, dynamic>?;

      final String firstName = UserProfileRepository.firstNameFromProfile(
        dbFullName: profileRow?['full_name'] as String?,
        user: user,
        fallback: 'Member',
      );

      final int calorieGoal = _asInt(goalRow?['daily_calorie_target']) ?? 2000;
      final int proteinGoal = _asInt(goalRow?['protein_target_g']) ?? 130;
      final int carbsGoal = _asInt(goalRow?['carbs_target_g']) ?? 210;
      final int fatsGoal = _asInt(goalRow?['fats_target_g']) ?? 65;
      final double waterGoal = _asDouble(goalRow?['water_target_liters']) ?? 2.4;

      final double waterLoggedLiters =
          ((_asInt(summaryRow?['water_ml']) ?? 0) / 1000.0);
      final int caloriesBurned = _asInt(summaryRow?['burned_calories']) ?? 0;

      final double lastWeightKg =
          _asDouble(latestWeightRow?['weight_kg']) ??
              _asDouble(profileRow?['current_weight_kg']) ??
              65.0;
      final double targetWeightKg =
          _asDouble(goalRow?['target_weight_kg']) ?? lastWeightKg;
      final double deltaStep = (targetWeightKg - lastWeightKg).abs() < 0.1
          ? 0.0
          : (targetWeightKg < lastWeightKg ? -0.2 : 0.2);
      final double suggestedWeightKg =
          double.parse((lastWeightKg + deltaStep).toStringAsFixed(1));

      final String lastWeightNote;
      if (latestWeightRow != null) {
        lastWeightNote =
            'Last recorded: ${lastWeightKg.toStringAsFixed(1)} kg (${latestWeightRow['recorded_date']})';
      } else {
        lastWeightNote =
            'Starting weight: ${lastWeightKg.toStringAsFixed(1)} kg';
      }

      final List<DashboardMealEntry> meals = foodRows
          .whereType<Map<String, dynamic>>()
          .map(_mapDashboardMeal)
          .toList(growable: false);

      final String? avatarUrl = (profileRow?['avatar_url'] as String?) ??
          (user.userMetadata?['avatar_url'] as String?) ??
          (user.userMetadata?['picture'] as String?);

      return HomeDashboardState(
        userName: firstName,
        greeting: greetingForHour(now.hour, firstName),
        dateLabel: formatFriendlyDate(now),
        streakDays: _asInt(profileRow?['streak_days']) ?? 0,
        avatarAssetPath: DashboardMockData.avatarSarahPath,
        avatarUrl: avatarUrl,
        calorieGoal: calorieGoal,
        caloriesBurned: caloriesBurned,
        proteinGoalGrams: proteinGoal,
        carbsGoalGrams: carbsGoal,
        fatsGoalGrams: fatsGoal,
        waterLoggedLiters: double.parse(waterLoggedLiters.toStringAsFixed(2)),
        waterGoalLiters: waterGoal,
        lastWeightKg: lastWeightKg,
        suggestedWeightKg: suggestedWeightKg,
        lastWeightNote: lastWeightNote,
        meals: meals,
        baselineCarbsOffsetGrams: 0,
      );
    } catch (error) {
      debugPrint('Failed to fetch dashboard state: $error');
      return DashboardMockData.initialDashboard;
    }
  }

  /// Adds or subtracts [deltaMl] to the user's hydration total for [date].
  static Future<int> addWaterMl(int deltaMl, {DateTime? date}) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) return 0;

    final String dateIso = isoDate(date ?? DateTime.now());
    final Map<String, dynamic>? existing = await client
        .from('daily_nutrition_summaries')
        .select('id, water_ml')
        .eq('user_id', user.id)
        .eq('summary_date', dateIso)
        .maybeSingle();

    final int currentMl = _asInt(existing?['water_ml']) ?? 0;
    final int nextMl = (currentMl + deltaMl).clamp(0, 6000);

    if (existing != null) {
      await client
          .from('daily_nutrition_summaries')
          .update(<String, dynamic>{'water_ml': nextMl})
          .eq('id', existing['id']);
    } else {
      await client.from('daily_nutrition_summaries').insert(<String, dynamic>{
        'user_id': user.id,
        'summary_date': dateIso,
        'water_ml': nextMl,
      });
    }

    DailySyncNotifier.instance.notifyHydrationChanged();
    return nextMl;
  }

  /// Loads 3 days (`Yesterday`, `Today`, `Tomorrow`) of live Food Diary data.
  static Future<List<DayDiaryData>> fetchFoodDiaryDays() async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) {
      return FoodDiaryMockData.createInitialDays();
    }

    final DateTime today = DateTime.now();
    final List<DateTime> windowDates = <DateTime>[
      DateTime(today.year, today.month, today.day - 1),
      DateTime(today.year, today.month, today.day),
      DateTime(today.year, today.month, today.day + 1),
    ];

    try {
      final String startIso = isoDate(windowDates.first);
      final String endIso = isoDate(windowDates.last);

      final List<dynamic> fetched = await Future.wait<dynamic>(<Future<dynamic>>[
        client
            .from('user_goals')
            .select(
              'daily_calorie_target, protein_target_g, carbs_target_g, fats_target_g, water_target_liters',
            )
            .eq('user_id', user.id)
            .eq('is_active', true)
            .order('created_at', ascending: false)
            .limit(1)
            .maybeSingle(),
        client
            .from('daily_nutrition_summaries')
            .select('summary_date, water_ml')
            .eq('user_id', user.id)
            .gte('summary_date', startIso)
            .lte('summary_date', endIso),
        client
            .from('food_logs')
            .select(
              'id, logged_date, meal_type, source_type, food_product_id, meal_id, custom_name, portion_factor, grams, calories, protein_g, carbs_g, fat_g, food_products(name, serving_description, serving_grams), meals(title)',
            )
            .eq('user_id', user.id)
            .gte('logged_date', startIso)
            .lte('logged_date', endIso)
            .order('logged_at', ascending: true),
      ]);

      final Map<String, dynamic>? goalRow = fetched[0] as Map<String, dynamic>?;
      final List<dynamic> summaryRows = fetched[1] as List<dynamic>;
      final List<dynamic> logRows = fetched[2] as List<dynamic>;

      final int calorieBudget = _asInt(goalRow?['daily_calorie_target']) ??
          FoodDiaryMockData.defaultCalorieBudget;
      final int proteinGoal = _asInt(goalRow?['protein_target_g']) ?? 130;
      final int carbsGoal = _asInt(goalRow?['carbs_target_g']) ?? 210;
      final int fatGoal = _asInt(goalRow?['fats_target_g']) ?? 65;
      final int hydrationGoalMl =
          ((_asDouble(goalRow?['water_target_liters']) ?? 2.4) * 1000).round();

      final Map<String, int> waterByDate = <String, int>{};
      for (final dynamic item in summaryRows) {
        if (item is Map<String, dynamic>) {
          final String? d = item['summary_date'] as String?;
          if (d != null) {
            waterByDate[d] = _asInt(item['water_ml']) ?? 0;
          }
        }
      }

      final Map<String, List<LoggedFoodEntry>> entriesByDate =
          <String, List<LoggedFoodEntry>>{};
      for (final dynamic item in logRows) {
        if (item is Map<String, dynamic>) {
          final String dateKey = (item['logged_date'] as String?) ?? startIso;
          entriesByDate
              .putIfAbsent(dateKey, () => <LoggedFoodEntry>[])
              .add(_mapLoggedFoodEntry(item));
        }
      }

      return List<DayDiaryData>.generate(windowDates.length, (int i) {
        final DateTime d = windowDates[i];
        final String key = isoDate(d);
        final String dayLabel = switch (i) {
          0 => 'Yesterday',
          1 => 'Today',
          _ => 'Tomorrow',
        };
        return DayDiaryData(
          id: key,
          dayLabel: dayLabel,
          dateBadge: _shortMonthDay(d),
          weekdayLabel: _weekdayName(d.weekday),
          calorieBudget: calorieBudget,
          proteinGoal: proteinGoal,
          carbsGoal: carbsGoal,
          fatGoal: fatGoal,
          hydrationMl: waterByDate[key] ?? 0,
          hydrationGoalMl: hydrationGoalMl,
          entries: entriesByDate[key] ?? const <LoggedFoodEntry>[],
        );
      });
    } catch (error) {
      debugPrint('Failed to fetch food diary days: $error');
      return FoodDiaryMockData.createInitialDays();
    }
  }

  /// Inserts a food entry into `public.food_logs` and notifies synced screens.
  static Future<LoggedFoodEntry> addFoodLog(
    LoggedFoodEntry entry, {
    DateTime? date,
  }) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) return entry;

    final String dateIso = isoDate(date ?? DateTime.now());
    final Map<String, dynamic> inserted = await client
        .from('food_logs')
        .insert(<String, dynamic>{
          'user_id': user.id,
          'logged_date': dateIso,
          'meal_type': _mealTypeToDb(entry.mealType),
          'source_type': _sourceToDb(entry.source, hasMealId: entry.mealId != null),
          if (entry.foodProductId != null)
            'food_product_id': entry.foodProductId,
          if (entry.mealId != null) 'meal_id': entry.mealId,
          'custom_name': entry.name,
          'portion_factor':
              double.parse(entry.portionFactor.toStringAsFixed(2)),
          'grams': double.parse(entry.scaledGrams.toDouble().toStringAsFixed(1)),
          'calories': entry.calories,
          'protein_g': double.parse(entry.proteinGrams.toStringAsFixed(1)),
          'carbs_g': double.parse(entry.carbsGrams.toStringAsFixed(1)),
          'fat_g': double.parse(entry.fatGrams.toStringAsFixed(1)),
        })
        .select('id')
        .single();

    DailySyncNotifier.instance.notifyFoodChanged();
    return entry.copyWith(id: inserted['id'].toString());
  }

  /// Updates an existing `public.food_logs` row (portion factor or meal slot).
  static Future<void> updateFoodLog(LoggedFoodEntry entry) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final int? dbId = int.tryParse(entry.id);
    if (client == null || dbId == null) return;

    await client.from('food_logs').update(<String, dynamic>{
      'meal_type': _mealTypeToDb(entry.mealType),
      'portion_factor': double.parse(entry.portionFactor.toStringAsFixed(2)),
      'grams': double.parse(entry.scaledGrams.toDouble().toStringAsFixed(1)),
      'calories': entry.calories,
      'protein_g': double.parse(entry.proteinGrams.toStringAsFixed(1)),
      'carbs_g': double.parse(entry.carbsGrams.toStringAsFixed(1)),
      'fat_g': double.parse(entry.fatGrams.toStringAsFixed(1)),
    }).eq('id', dbId);

    DailySyncNotifier.instance.notifyFoodChanged();
  }

  /// Deletes a `public.food_logs` row by ID.
  static Future<void> deleteFoodLog(String entryId) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final int? dbId = int.tryParse(entryId);
    if (client == null || dbId == null) return;

    await client.from('food_logs').delete().eq('id', dbId);
    DailySyncNotifier.instance.notifyFoodChanged();
  }

  /// Queries `food_products` and `meals` in Supabase, returning catalog items.
  static Future<List<FoodCatalogItem>> fetchSupabaseCatalog({
    String query = '',
  }) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    if (client == null) return const <FoodCatalogItem>[];

    final String q = query.trim();
    try {
      final PostgrestFilterBuilder<List<Map<String, dynamic>>> productsReq =
          client.from('food_products').select().eq('is_active', true);
      final List<dynamic> productRows = q.isEmpty
          ? await productsReq.order('name').limit(30)
          : await productsReq.ilike('name', '%$q%').order('name').limit(30);

      final PostgrestFilterBuilder<List<Map<String, dynamic>>> mealsReq =
          client.from('meals').select().eq('is_public', true);
      final List<dynamic> mealRows = q.isEmpty
          ? await mealsReq.order('title').limit(20)
          : await mealsReq.ilike('title', '%$q%').order('title').limit(20);

      final List<FoodCatalogItem> results = <FoodCatalogItem>[];
      for (final dynamic item in productRows) {
        if (item is Map<String, dynamic>) {
          results.add(_catalogFromProduct(item));
        }
      }
      for (final dynamic item in mealRows) {
        if (item is Map<String, dynamic>) {
          results.add(_catalogFromMeal(item));
        }
      }
      return results;
    } catch (error) {
      debugPrint('Supabase catalog fetch skipped: $error');
      return const <FoodCatalogItem>[];
    }
  }

  /// Looks up a packaged product by exact barcode in `public.food_products`.
  /// When online, returns `null` if not found so the user can submit it.
  static Future<BarcodeProductItem?> lookupBarcode(String barcode) async {
    final String cleanCode = barcode.trim();
    if (cleanCode.isEmpty) return null;

    final SupabaseClient? client = SupabaseService.clientOrNull;
    if (client != null) {
      try {
        final Map<String, dynamic>? row = await client
            .from('food_products')
            .select()
            .eq('barcode', cleanCode)
            .eq('is_active', true)
            .limit(1)
            .maybeSingle();
        if (row != null) {
          final String brand = (row['brand'] as String?)?.trim() ?? '';
          final String subtitle = brand.isEmpty
              ? 'Verified SEHATI Product'
              : '$brand • Verified';
          return BarcodeProductItem(
            upc: cleanCode,
            subtitle: subtitle,
            item: _catalogFromProduct(row),
          );
        }
        return null;
      } catch (error) {
        debugPrint('Barcode lookup error: $error');
        return null;
      }
    }

    for (final BarcodeProductItem item in FoodDiaryMockData.barcodeProducts) {
      if (item.upc == cleanCode) return item;
    }
    return null;
  }

  /// Uploads an optional product/nutrition label photo to the public
  /// `product-images` bucket and returns its public URL, or `null`.
  static Future<String?> uploadProductSubmissionImage(
    Uint8List imageBytes,
  ) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null || imageBytes.isEmpty) return null;

    try {
      final String path =
          'submissions/${user.id}/${DateTime.now().millisecondsSinceEpoch}.jpg';
      await client.storage.from('product-images').uploadBinary(
            path,
            imageBytes,
            fileOptions: const FileOptions(
              contentType: 'image/jpeg',
              upsert: true,
            ),
          );
      return client.storage.from('product-images').getPublicUrl(path);
    } catch (error) {
      debugPrint('Product image upload skipped: $error');
      return null;
    }
  }

  /// Submits a missing product request to `public.product_submissions` for admin review.
  static Future<void> submitProductRequest({
    required String productName,
    String? barcode,
    String? brand,
    int? calories,
    double? proteinG,
    double? carbsG,
    double? fatG,
    String? servingDescription,
    double? servingGrams,
    String? imageUrl,
  }) async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) {
      throw StateError('Please sign in to submit a product request.');
    }

    await client.from('product_submissions').insert(<String, dynamic>{
      'submitted_by': user.id,
      'product_name': productName.trim(),
      if (barcode != null && barcode.trim().isNotEmpty)
        'barcode': barcode.trim(),
      if (brand != null && brand.trim().isNotEmpty) 'brand': brand.trim(),
      if (servingDescription != null && servingDescription.trim().isNotEmpty)
        'serving_description': servingDescription.trim(),
      'serving_grams': ?servingGrams,
      'calories': ?calories,
      'protein_g': ?proteinG,
      'carbs_g': ?carbsG,
      'fat_g': ?fatG,
      if (imageUrl != null && imageUrl.trim().isNotEmpty)
        'image_url': imageUrl.trim(),
      'status': 'pending',
    });
  }

  /// Fetches the signed-in user's submitted products and review statuses.
  static Future<List<UserProductSubmissionSummary>>
      fetchMyProductSubmissions() async {
    final SupabaseClient? client = SupabaseService.clientOrNull;
    final User? user = client?.auth.currentUser;
    if (client == null || user == null) {
      return const <UserProductSubmissionSummary>[];
    }

    try {
      final List<dynamic> rows = await client
          .from('product_submissions')
          .select(
            'id, product_name, barcode, brand, calories, status, review_notes, created_at',
          )
          .eq('submitted_by', user.id)
          .order('created_at', ascending: false)
          .limit(20);
      return rows
          .whereType<Map<String, dynamic>>()
          .map(
            (Map<String, dynamic> row) => UserProductSubmissionSummary(
              id: row['id'].toString(),
              productName: (row['product_name'] as String?) ?? 'Product',
              status: (row['status'] as String?) ?? 'pending',
              calories: _asInt(row['calories']) ?? 0,
              createdAt:
                  DateTime.tryParse((row['created_at'] as String?) ?? '') ??
                      DateTime.now(),
              barcode: row['barcode'] as String?,
              brand: row['brand'] as String?,
              reviewNotes: row['review_notes'] as String?,
            ),
          )
          .toList(growable: false);
    } catch (error) {
      debugPrint('Failed to fetch user submissions: $error');
      return const <UserProductSubmissionSummary>[];
    }
  }

  static FoodCatalogItem _catalogFromProduct(Map<String, dynamic> row) {
    final double protein = _asDouble(row['protein_g']) ?? 0.0;
    final double carbs = _asDouble(row['carbs_g']) ?? 0.0;
    final double fat = _asDouble(row['fat_g']) ?? 0.0;
    final String? rawImageUrl = (row['image_url'] as String?)?.trim();
    return FoodCatalogItem(
      id: 'prod_${row['id']}',
      foodProductId: _asInt(row['id']),
      name: (row['name'] as String?) ?? 'Food Product',
      servingDescription:
          (row['serving_description'] as String?) ?? '1 serving',
      servingGrams: _asDouble(row['serving_grams']) ?? 100.0,
      calories: _asInt(row['calories']) ?? 0,
      proteinGrams: protein,
      carbsGrams: carbs,
      fatGrams: fat,
      emoji: '🥗',
      imageAssetPath:
          (rawImageUrl != null && rawImageUrl.isNotEmpty) ? rawImageUrl : null,
      isVerified: (row['is_verified'] as bool?) ?? false,
      isHighProtein: protein >= 15.0,
      isLowCarb: carbs <= 12.0,
      macroHighlight: protein >= 15.0
          ? MacroHighlight.protein
          : (carbs <= 12.0 ? MacroHighlight.carbs : MacroHighlight.none),
    );
  }

  static FoodCatalogItem _catalogFromMeal(Map<String, dynamic> row) {
    final double protein = _asDouble(row['protein_g']) ?? 0.0;
    final double carbs = _asDouble(row['carbs_g']) ?? 0.0;
    final double fat = _asDouble(row['fat_g']) ?? 0.0;
    final int prepMins = _asInt(row['prep_time_minutes']) ?? 15;
    return FoodCatalogItem(
      id: 'meal_${row['id']}',
      mealId: _asInt(row['id']),
      name: (row['title'] as String?) ?? 'SEHATI Meal',
      servingDescription: '1 meal ($prepMins min prep)',
      servingGrams: 300.0,
      calories: _asInt(row['calories']) ?? 0,
      proteinGrams: protein,
      carbsGrams: carbs,
      fatGrams: fat,
      emoji: '🍲',
      isVerified: true,
      isHighProtein: protein >= 20.0,
      isLowCarb: carbs <= 25.0,
      macroHighlight:
          protein >= 20.0 ? MacroHighlight.protein : MacroHighlight.none,
    );
  }

  static DashboardMealEntry _mapDashboardMeal(Map<String, dynamic> row) {
    final Map<String, dynamic>? prod =
        row['food_products'] as Map<String, dynamic>?;
    final Map<String, dynamic>? meal = row['meals'] as Map<String, dynamic>?;
    final String title = (row['custom_name'] as String?)?.trim() ??
        (prod?['name'] as String?) ??
        (meal?['title'] as String?) ??
        'Logged Meal';
    final MealType slot = _mealTypeFromDb(row['meal_type'] as String?);
    final DateTime? loggedAt =
        DateTime.tryParse((row['logged_at'] as String?) ?? '')?.toLocal();
    final String timeLabel = loggedAt != null
        ? _formatTime(loggedAt)
        : slot.label;

    return DashboardMealEntry(
      id: row['id'].toString(),
      mealType: slot.label,
      title: title,
      timeLabel: timeLabel,
      calories: _asInt(row['calories']) ?? 0,
      proteinGrams: (_asDouble(row['protein_g']) ?? 0).round(),
      carbsGrams: (_asDouble(row['carbs_g']) ?? 0).round(),
      fatsGrams: (_asDouble(row['fat_g']) ?? 0).round(),
      isAiScanned: (row['source_type'] as String?) == 'ai_scan',
    );
  }

  static LoggedFoodEntry _mapLoggedFoodEntry(Map<String, dynamic> row) {
    final Map<String, dynamic>? prod =
        row['food_products'] as Map<String, dynamic>?;
    final Map<String, dynamic>? meal = row['meals'] as Map<String, dynamic>?;
    final String name = (row['custom_name'] as String?)?.trim() ??
        (prod?['name'] as String?) ??
        (meal?['title'] as String?) ??
        'Logged Food';
    final double factor = (_asDouble(row['portion_factor']) ?? 1.0).clamp(0.25, 10.0);
    final double grams = _asDouble(row['grams']) ?? 100.0;
    final int totalCals = _asInt(row['calories']) ?? 0;
    final double totalP = _asDouble(row['protein_g']) ?? 0.0;
    final double totalC = _asDouble(row['carbs_g']) ?? 0.0;
    final double totalF = _asDouble(row['fat_g']) ?? 0.0;

    final int baseCals = (totalCals / factor).round();
    final double baseGrams = grams / factor;
    final String servingText =
        (prod?['serving_description'] as String?) ?? '${baseGrams.round()}g';

    return LoggedFoodEntry(
      id: row['id'].toString(),
      name: name,
      servingText: servingText,
      servingGrams: baseGrams,
      baseCalories: baseCals,
      baseProteinGrams: totalP / factor,
      baseCarbsGrams: totalC / factor,
      baseFatGrams: totalF / factor,
      portionFactor: factor,
      mealType: _mealTypeFromDb(row['meal_type'] as String?),
      source: _sourceFromDb(row['source_type'] as String?),
      foodProductId: _asInt(row['food_product_id']),
      mealId: _asInt(row['meal_id']),
    );
  }

  static String _mealTypeToDb(MealType type) => switch (type) {
        MealType.breakfast => 'breakfast',
        MealType.lunch => 'lunch',
        MealType.snack => 'snack',
        MealType.dinner => 'dinner',
      };

  static MealType _mealTypeFromDb(String? value) => switch (value) {
        'breakfast' => MealType.breakfast,
        'snack' => MealType.snack,
        'dinner' => MealType.dinner,
        _ => MealType.lunch,
      };

  static String _sourceToDb(
    FoodEntrySource source, {
    bool hasMealId = false,
  }) =>
      switch (source) {
        FoodEntrySource.search => hasMealId ? 'meal_plan' : 'manual',
        FoodEntrySource.barcode => 'barcode',
        FoodEntrySource.custom => 'manual',
        FoodEntrySource.aiScan => 'ai_scan',
      };

  static FoodEntrySource _sourceFromDb(String? value) => switch (value) {
        'barcode' => FoodEntrySource.barcode,
        'manual' || 'custom' => FoodEntrySource.custom,
        'ai_scan' => FoodEntrySource.aiScan,
        _ => FoodEntrySource.search,
      };

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static double? _asDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static String _shortMonthDay(DateTime date) {
    const List<String> months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }

  static String _weekdayName(int weekday) {
    const List<String> names = <String>[
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return names[weekday - 1];
  }

  static String _formatTime(DateTime dt) {
    final int h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final String m = dt.minute.toString().padLeft(2, '0');
    final String suffix = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $suffix';
  }
}
