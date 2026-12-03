import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import 'ai_assistant_models.dart';

/// Local mock data and deterministic simulated AI responses for `ai_assistant`.
abstract final class AiAssistantMockData {
  static const String salmonRecipeAsset =
      'assets/images/ai_assistant/lemon_herb_salmon.jpg';
  static const String dinnerBowlAsset =
      'assets/images/ai_assistant/dinner_bowl_thumb.jpg';

  static const DailyBalanceContext initialDailyBalance = DailyBalanceContext(
    consumedCalories: 1470,
    targetCalories: 2100,
    deficitKcal: -400,
    consumedProteinGrams: 72,
    targetProteinGrams: 110,
    waterLiters: 1.8,
    waterGoalLiters: 2.4,
  );

  static const List<QuickPromptChip> quickPromptChips = <QuickPromptChip>[
    QuickPromptChip(
      label: 'Suggest a high-protein snack',
      icon: Icons.restaurant_rounded,
      iconColor: AppColors.accentAI,
    ),
    QuickPromptChip(
      label: 'Analyze my weekly deficit',
      icon: Icons.trending_down_rounded,
      iconColor: AppColors.primary,
    ),
    QuickPromptChip(
      label: 'Log 1 glass of water',
      icon: Icons.water_drop_rounded,
      iconColor: AppColors.secondary,
    ),
  ];

  static List<AiChatMessage> initialMessages() {
    return <AiChatMessage>[
      const AiChatMessage(
        id: 'msg_1',
        sender: ChatSender.user,
        text: 'How many calories and protein do I have left for dinner tonight?',
        timestampLabel: '6:42 PM',
      ),
      const AiChatMessage(
        id: 'msg_2',
        sender: ChatSender.coach,
        text: 'Good afternoon Sarah! Here is your current metabolic breakdown:',
        timestampLabel: '6:42 PM',
        coachModeBadge: 'Precision Mode',
        metabolicBreakdown: MetabolicBreakdown(
          remainingCalories: 630,
          caloriesProgress: 0.70,
          remainingProteinGrams: 38,
          proteinProgress: 0.65,
          consumedProteinGrams: 72,
          targetProteinGrams: 110,
          suggestionText:
              'To maximize recovery and stay within your 400 kcal deficit, a 150g grilled salmon fillet with asparagus or a high-protein quinoa bowl would be optimal.',
        ),
      ),
      const AiChatMessage(
        id: 'msg_3',
        sender: ChatSender.user,
        text: 'Can you recommend a quick 15-minute recipe for that?',
        timestampLabel: '6:44 PM',
      ),
      const AiChatMessage(
        id: 'msg_4',
        sender: ChatSender.coach,
        text: 'Certainly! Here is a metabolic-aligned rapid meal:',
        timestampLabel: '6:44 PM',
        coachModeBadge: 'Chef AI',
        recipeRecommendation: RecipeRecommendation(
          id: 'recipe_salmon',
          title: 'Lemon Herb Pan-Seared Salmon',
          ingredientsSummary:
              '150g wild salmon, 1 tsp olive oil, steamed zucchini.',
          prepTimeLabel: '15 min prep',
          imageAssetPath: salmonRecipeAsset,
          calories: 380,
          proteinGrams: 36,
          netBufferKcal: 250,
          summaryText:
              'Delivers 36g lean protein and leaves 250 kcal for a light evening snack or chamomile tea.',
        ),
      ),
    ];
  }

  static const List<ConversationHistoryItem> conversationHistory =
      <ConversationHistoryItem>[
    ConversationHistoryItem(
      id: 'hist_1',
      title: 'Dinner Calorie & Protein Check',
      preview: 'Lemon Herb Pan-Seared Salmon (380 kcal, 36g protein)',
      dateLabel: 'Today, 6:44 PM',
      modeBadge: 'Chef AI',
    ),
    ConversationHistoryItem(
      id: 'hist_2',
      title: 'Weekly Metabolic Deficit Review',
      preview: 'Average -420 kcal/day • Projected goal date Nov 18',
      dateLabel: 'Yesterday',
      modeBadge: 'Precision Mode',
    ),
    ConversationHistoryItem(
      id: 'hist_3',
      title: 'Pre-Workout Snack Timing',
      preview: 'Greek yogurt + 1 tbsp chia & berries 45 min prior',
      dateLabel: 'Oct 22',
      modeBadge: 'Coach AI',
    ),
  ];

  /// Generates a contextual local mock AI coach response based on user prompt.
  static AiChatMessage buildCoachReply({
    required String userQuery,
    required DailyBalanceContext balance,
  }) {
    final String q = userQuery.toLowerCase();
    final String id = 'msg_${DateTime.now().microsecondsSinceEpoch}';

    if (q.contains('snack') || q.contains('protein')) {
      return AiChatMessage(
        id: id,
        sender: ChatSender.coach,
        text:
            'Here is a balanced high-protein snack tailored to your remaining ${balance.remainingCalories} kcal budget:',
        timestampLabel: 'Just now',
        coachModeBadge: 'Active Response',
        metabolicBreakdown: MetabolicBreakdown(
          remainingCalories: balance.remainingCalories,
          caloriesProgress:
              (balance.consumedCalories / balance.targetCalories).clamp(0.0, 1.0),
          remainingProteinGrams: balance.remainingProteinGrams,
          proteinProgress:
              (balance.consumedProteinGrams / balance.targetProteinGrams)
                  .clamp(0.0, 1.0),
          consumedProteinGrams: balance.consumedProteinGrams,
          targetProteinGrams: balance.targetProteinGrams,
          suggestionText:
              '170g 0% Greek Yogurt with 15g toasted almonds and cinnamon gives 21g protein for only 165 kcal.',
        ),
      );
    }

    if (q.contains('deficit') || q.contains('weekly') || q.contains('analyze')) {
      return AiChatMessage(
        id: id,
        sender: ChatSender.coach,
        text:
            'Your 7-day metabolic deficit is averaging -415 kcal/day with 92% macro adherence. Keep your evening protein steady to preserve lean mass while staying ahead of your Nov 18 goal!',
        timestampLabel: 'Just now',
        coachModeBadge: 'Precision Mode',
      );
    }

    if (q.contains('water') || q.contains('hydrat')) {
      final double updatedWater = (balance.waterLiters + 0.25).clamp(0.0, 4.0);
      return AiChatMessage(
        id: id,
        sender: ChatSender.coach,
        text:
            'Logged +250ml of water! You are now at ${updatedWater.toStringAsFixed(2)}L of your ${balance.waterGoalLiters.toStringAsFixed(1)}L daily hydration goal. Staying hydrated supports satiety before dinner.',
        timestampLabel: 'Just now',
        coachModeBadge: 'Hydration Sync',
      );
    }

    return AiChatMessage(
      id: id,
      sender: ChatSender.coach,
      text:
          'With ${balance.remainingCalories} kcal and ${balance.remainingProteinGrams}g protein remaining today, prioritizing lean protein and fiber-rich greens will keep you comfortably inside your ${balance.deficitKcal} kcal deficit.',
      timestampLabel: 'Just now',
      coachModeBadge: 'Active Response',
    );
  }

  static const List<StreakDayStatus> weeklyStreakDays = <StreakDayStatus>[
    StreakDayStatus(dayLabel: 'M', isCompleted: true),
    StreakDayStatus(dayLabel: 'T', isCompleted: true),
    StreakDayStatus(dayLabel: 'W', isCompleted: true),
    StreakDayStatus(dayLabel: 'T', isCompleted: true),
    StreakDayStatus(dayLabel: 'F', isCompleted: true),
    StreakDayStatus(dayLabel: 'TODAY', isToday: true),
    StreakDayStatus(dayLabel: 'S', isLocked: true),
  ];

  static List<NotificationItem> initialNotifications() {
    return <NotificationItem>[
      const NotificationItem(
        id: 'notif_dinner',
        title: 'Dinner Logging Reminder',
        timestampLabel: '6:30 PM',
        category: NotificationCategory.mealReminder,
        isToday: true,
        isUnread: true,
        imageAssetPath: dinnerBowlAsset,
        targetKcal: 2100,
        consumedKcal: 1470,
        remainingKcal: 630,
        streakDays: 12,
      ),
      const NotificationItem(
        id: 'notif_hydration',
        title: 'Water Hydration Prompt',
        timestampLabel: '3:00 PM',
        category: NotificationCategory.hydration,
        isToday: true,
        isUnread: true,
        waterCurrentLiters: 1.8,
        waterGoalLiters: 2.4,
      ),
      const NotificationItem(
        id: 'notif_weekly_report',
        title: 'AI Weekly Metabolic Report',
        timestampLabel: 'Yesterday',
        category: NotificationCategory.aiInsight,
        isToday: false,
        isUnread: false,
        badgeLabel: 'INSIGHT',
        insightSummary:
            'Your weekly metabolic projection is ready. You lost 0.5 kg ahead of target pace!',
        insightPredictedDate: 'Predicted Goal Date: Nov 18',
        insightExpenditureNote:
            'Metabolic expenditure +120 kcal/day vs last week',
      ),
    ];
  }

  static List<NotificationPreference> initialPreferences() {
    return <NotificationPreference>[
      NotificationPreference(
        id: 'pref_meal',
        title: 'Meal Logging Reminders',
        subtitle: 'Breakfast 8:00 AM • Lunch 1:00 PM • Dinner 7:30 PM',
        tagLabel: '3 alerts daily',
        actionLabel: 'Edit schedule',
        icon: Icons.restaurant_menu_rounded,
        iconColor: AppColors.primary,
        iconBackgroundColor: AppColors.primaryContainer.withValues(alpha: 0.65),
        isEnabled: true,
      ),
      NotificationPreference(
        id: 'pref_hydration',
        title: 'Daily Hydration Nudges',
        subtitle: 'Hourly prompts between 9:00 AM – 8:00 PM',
        tagLabel: 'Dynamic frequency',
        icon: Icons.water_drop_outlined,
        iconColor: AppColors.secondary,
        iconBackgroundColor: AppColors.secondaryContainer.withValues(alpha: 0.65),
        isEnabled: true,
      ),
      const NotificationPreference(
        id: 'pref_weekly_ai',
        title: 'Weekly AI Progress Reports',
        subtitle: 'Delivered Sundays at 9:00 AM',
        tagLabel: 'Predictive analysis',
        tagBackgroundColor: AppColors.accentAIContainer,
        tagTextColor: AppColors.accentAI,
        icon: Icons.auto_awesome_rounded,
        iconColor: AppColors.accentAI,
        iconBackgroundColor: AppColors.accentAIContainer,
        isEnabled: true,
      ),
      const NotificationPreference(
        id: 'pref_streaks',
        title: 'Smart Motivational Streaks',
        subtitle: 'Cheer alerts when nearing major personal milestones',
        tagLabel: 'Gentle & uplifting',
        icon: Icons.star_rounded,
        iconColor: AppColors.warning,
        iconBackgroundColor: AppColors.warningContainer,
        isEnabled: true,
      ),
    ];
  }
}
