import 'package:flutter/material.dart';

/// Represents the user's live daily caloric and protein balance shown in chat.
class DailyBalanceContext {
  const DailyBalanceContext({
    required this.consumedCalories,
    required this.targetCalories,
    required this.deficitKcal,
    required this.consumedProteinGrams,
    required this.targetProteinGrams,
    required this.waterLiters,
    required this.waterGoalLiters,
  });

  final int consumedCalories;
  final int targetCalories;
  final int deficitKcal;
  final int consumedProteinGrams;
  final int targetProteinGrams;
  final double waterLiters;
  final double waterGoalLiters;

  int get remainingCalories =>
      (targetCalories - consumedCalories).clamp(0, targetCalories);

  int get remainingProteinGrams =>
      (targetProteinGrams - consumedProteinGrams).clamp(0, targetProteinGrams);

  DailyBalanceContext copyWith({
    int? consumedCalories,
    int? targetCalories,
    int? deficitKcal,
    int? consumedProteinGrams,
    int? targetProteinGrams,
    double? waterLiters,
    double? waterGoalLiters,
  }) {
    return DailyBalanceContext(
      consumedCalories: consumedCalories ?? this.consumedCalories,
      targetCalories: targetCalories ?? this.targetCalories,
      deficitKcal: deficitKcal ?? this.deficitKcal,
      consumedProteinGrams: consumedProteinGrams ?? this.consumedProteinGrams,
      targetProteinGrams: targetProteinGrams ?? this.targetProteinGrams,
      waterLiters: waterLiters ?? this.waterLiters,
      waterGoalLiters: waterGoalLiters ?? this.waterGoalLiters,
    );
  }
}

/// Sender identity in the AI nutrition chat stream.
enum ChatSender { user, coach }

/// Structured metabolic breakdown rendered inside an AI Coach response.
class MetabolicBreakdown {
  const MetabolicBreakdown({
    required this.remainingCalories,
    required this.caloriesProgress,
    required this.remainingProteinGrams,
    required this.proteinProgress,
    required this.consumedProteinGrams,
    required this.targetProteinGrams,
    required this.suggestionText,
  });

  final int remainingCalories;
  final double caloriesProgress;
  final int remainingProteinGrams;
  final double proteinProgress;
  final int consumedProteinGrams;
  final int targetProteinGrams;
  final String suggestionText;
}

/// Meal recipe card embedded in an AI Coach recommendation message.
class RecipeRecommendation {
  const RecipeRecommendation({
    required this.id,
    required this.title,
    required this.ingredientsSummary,
    required this.prepTimeLabel,
    required this.imageAssetPath,
    required this.calories,
    required this.proteinGrams,
    required this.netBufferKcal,
    required this.summaryText,
    this.isAddedToDiary = false,
  });

  final String id;
  final String title;
  final String ingredientsSummary;
  final String prepTimeLabel;
  final String imageAssetPath;
  final int calories;
  final int proteinGrams;
  final int netBufferKcal;
  final String summaryText;
  final bool isAddedToDiary;

  RecipeRecommendation copyWith({bool? isAddedToDiary}) {
    return RecipeRecommendation(
      id: id,
      title: title,
      ingredientsSummary: ingredientsSummary,
      prepTimeLabel: prepTimeLabel,
      imageAssetPath: imageAssetPath,
      calories: calories,
      proteinGrams: proteinGrams,
      netBufferKcal: netBufferKcal,
      summaryText: summaryText,
      isAddedToDiary: isAddedToDiary ?? this.isAddedToDiary,
    );
  }
}

/// Single message bubble in the AI Nutrition Assistant conversation.
class AiChatMessage {
  const AiChatMessage({
    required this.id,
    required this.sender,
    required this.text,
    required this.timestampLabel,
    this.isRead = true,
    this.coachModeBadge,
    this.metabolicBreakdown,
    this.recipeRecommendation,
  });

  final String id;
  final ChatSender sender;
  final String text;
  final String timestampLabel;
  final bool isRead;
  final String? coachModeBadge;
  final MetabolicBreakdown? metabolicBreakdown;
  final RecipeRecommendation? recipeRecommendation;

  AiChatMessage copyWith({
    RecipeRecommendation? recipeRecommendation,
    bool? isRead,
  }) {
    return AiChatMessage(
      id: id,
      sender: sender,
      text: text,
      timestampLabel: timestampLabel,
      isRead: isRead ?? this.isRead,
      coachModeBadge: coachModeBadge,
      metabolicBreakdown: metabolicBreakdown,
      recipeRecommendation: recipeRecommendation ?? this.recipeRecommendation,
    );
  }
}

/// Quick suggestion chip above the chat input bar.
class QuickPromptChip {
  const QuickPromptChip({
    required this.label,
    required this.icon,
    required this.iconColor,
  });

  final String label;
  final IconData icon;
  final Color iconColor;
}

/// Past conversation summary shown in the conversation history bottom sheet.
class ConversationHistoryItem {
  const ConversationHistoryItem({
    required this.id,
    required this.title,
    required this.preview,
    required this.dateLabel,
    required this.modeBadge,
  });

  final String id;
  final String title;
  final String preview;
  final String dateLabel;
  final String modeBadge;
}

/// Day status dot in the 7-day health streak tracker.
class StreakDayStatus {
  const StreakDayStatus({
    required this.dayLabel,
    this.isCompleted = false,
    this.isToday = false,
    this.isLocked = false,
  });

  final String dayLabel;
  final bool isCompleted;
  final bool isToday;
  final bool isLocked;
}

/// Visual type of a notification card.
enum NotificationCategory { mealReminder, hydration, aiInsight }

/// Notification item rendered on the Notifications & Reminders screen.
class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.title,
    required this.timestampLabel,
    required this.category,
    this.isToday = true,
    this.isUnread = true,
    this.isSnoozed = false,
    this.isActionCompleted = false,
    this.imageAssetPath,
    this.badgeLabel,
    this.targetKcal,
    this.consumedKcal,
    this.remainingKcal,
    this.streakDays,
    this.waterCurrentLiters,
    this.waterGoalLiters,
    this.insightSummary,
    this.insightPredictedDate,
    this.insightExpenditureNote,
  });

  final String id;
  final String title;
  final String timestampLabel;
  final NotificationCategory category;
  final bool isToday;
  final bool isUnread;
  final bool isSnoozed;
  final bool isActionCompleted;
  final String? imageAssetPath;
  final String? badgeLabel;
  final int? targetKcal;
  final int? consumedKcal;
  final int? remainingKcal;
  final int? streakDays;
  final double? waterCurrentLiters;
  final double? waterGoalLiters;
  final String? insightSummary;
  final String? insightPredictedDate;
  final String? insightExpenditureNote;

  double get waterProgress {
    if (waterCurrentLiters == null ||
        waterGoalLiters == null ||
        waterGoalLiters == 0) {
      return 0;
    }
    return (waterCurrentLiters! / waterGoalLiters!).clamp(0.0, 1.0);
  }

  NotificationItem copyWith({
    bool? isUnread,
    bool? isSnoozed,
    bool? isActionCompleted,
    double? waterCurrentLiters,
  }) {
    return NotificationItem(
      id: id,
      title: title,
      timestampLabel: timestampLabel,
      category: category,
      isToday: isToday,
      isUnread: isUnread ?? this.isUnread,
      isSnoozed: isSnoozed ?? this.isSnoozed,
      isActionCompleted: isActionCompleted ?? this.isActionCompleted,
      imageAssetPath: imageAssetPath,
      badgeLabel: badgeLabel,
      targetKcal: targetKcal,
      consumedKcal: consumedKcal,
      remainingKcal: remainingKcal,
      streakDays: streakDays,
      waterCurrentLiters: waterCurrentLiters ?? this.waterCurrentLiters,
      waterGoalLiters: waterGoalLiters,
      insightSummary: insightSummary,
      insightPredictedDate: insightPredictedDate,
      insightExpenditureNote: insightExpenditureNote,
    );
  }
}

/// Notification preference row inside Preference Schedule.
class NotificationPreference {
  const NotificationPreference({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.tagLabel,
    required this.icon,
    required this.iconColor,
    required this.iconBackgroundColor,
    required this.isEnabled,
    this.tagBackgroundColor,
    this.tagTextColor,
    this.actionLabel,
  });

  final String id;
  final String title;
  final String subtitle;
  final String tagLabel;
  final IconData icon;
  final Color iconColor;
  final Color iconBackgroundColor;
  final bool isEnabled;
  final Color? tagBackgroundColor;
  final Color? tagTextColor;
  final String? actionLabel;

  NotificationPreference copyWith({
    String? subtitle,
    bool? isEnabled,
  }) {
    return NotificationPreference(
      id: id,
      title: title,
      subtitle: subtitle ?? this.subtitle,
      tagLabel: tagLabel,
      icon: icon,
      iconColor: iconColor,
      iconBackgroundColor: iconBackgroundColor,
      isEnabled: isEnabled ?? this.isEnabled,
      tagBackgroundColor: tagBackgroundColor,
      tagTextColor: tagTextColor,
      actionLabel: actionLabel,
    );
  }
}
