import 'package:flutter/material.dart';

/// 12,345 -> "12,345"
String formatNumber(int n) => n
    .toString()
    .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');

String formatTime(TimeOfDay t) {
  final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
  final m = t.minute.toString().padLeft(2, '0');
  return '$h:$m ${t.period == DayPeriod.am ? 'AM' : 'PM'}';
}

// ───────────────────────── Screen 18 ─────────────────────────

/// Chart geometry is stored as fractions (x: 0..1 of width, y: 0..1 of height).
class WeightRangeData {
  const WeightRangeData({
    required this.label,
    required this.pastLabel,
    required this.actual,
    required this.forecastEnd,
    this.forecastBend = 0.03,
  });

  final String label;
  final String pastLabel;
  final List<Offset> actual;
  final Offset forecastEnd;
  final double forecastBend;
}

const List<WeightRangeData> mockWeightRanges = [
  WeightRangeData(
    label: '1M',
    pastLabel: 'Past 7d',
    actual: [
      Offset(0.06, 0.20),
      Offset(0.28, 0.32),
      Offset(0.50, 0.46),
      Offset(0.66, 0.58),
    ],
    forecastEnd: Offset(0.97, 0.928),
  ),
  WeightRangeData(
    label: '3M',
    pastLabel: 'Past 21d',
    actual: [
      Offset(0.09, 0.144),
      Offset(0.264, 0.36),
      Offset(0.442, 0.608),
    ],
    forecastEnd: Offset(0.97, 0.928),
  ),
  WeightRangeData(
    label: '6M',
    pastLabel: 'Past 42d',
    actual: [
      Offset(0.04, 0.10),
      Offset(0.18, 0.22),
      Offset(0.32, 0.34),
      Offset(0.45, 0.47),
      Offset(0.56, 0.60),
    ],
    forecastEnd: Offset(0.97, 0.928),
  ),
  WeightRangeData(
    label: '1Y',
    pastLabel: 'Past 90d',
    actual: [
      Offset(0.03, 0.09),
      Offset(0.14, 0.16),
      Offset(0.25, 0.30),
      Offset(0.36, 0.38),
      Offset(0.46, 0.50),
      Offset(0.54, 0.61),
    ],
    forecastEnd: Offset(0.97, 0.928),
  ),
];

class WeightSummary {
  const WeightSummary({
    required this.current,
    required this.target,
    required this.defaultDeficit,
    required this.adherencePercent,
    required this.baseDate,
  });

  final double current;
  final double target;
  final int defaultDeficit;
  final int adherencePercent;

  /// Date the countdown starts from (so "7 weeks" lands on Dec 12, 2024).
  final DateTime baseDate;
}

final WeightSummary mockWeightSummary = WeightSummary(
  current: 61.2,
  target: 58.0,
  defaultDeficit: 400,
  adherencePercent: 94,
  baseDate: DateTime(2024, 10, 24),
);

// ───────────────────────── Screen 19 ─────────────────────────

class ActivityPreset {
  const ActivityPreset({
    required this.id,
    required this.name,
    required this.icon,
    required this.kcalPerMin,
    required this.stepsPerMin,
    required this.effort,
  });

  final String id;
  final String name;
  final IconData icon;
  final double kcalPerMin;
  final int stepsPerMin;
  final String effort;
}

const List<ActivityPreset> mockActivityPresets = [
  ActivityPreset(
      id: 'walk',
      name: 'Walk',
      icon: Icons.directions_walk,
      kcalPerMin: 4.4,
      stepsPerMin: 112,
      effort: 'Light exertion'),
  ActivityPreset(
      id: 'run',
      name: 'Run',
      icon: Icons.directions_run,
      kcalPerMin: 10,
      stepsPerMin: 160,
      effort: 'High exertion'),
  ActivityPreset(
      id: 'gym',
      name: 'Gym',
      icon: Icons.fitness_center,
      kcalPerMin: 3.7,
      stepsPerMin: 0,
      effort: 'Moderate exertion'),
  ActivityPreset(
      id: 'cycle',
      name: 'Cycle',
      icon: Icons.directions_bike,
      kcalPerMin: 8,
      stepsPerMin: 0,
      effort: 'Moderate exertion'),
  ActivityPreset(
      id: 'yoga',
      name: 'Yoga',
      icon: Icons.self_improvement,
      kcalPerMin: 3,
      stepsPerMin: 0,
      effort: 'Light exertion'),
];

class WorkoutEntry {
  const WorkoutEntry({
    required this.id,
    required this.title,
    required this.detail,
    required this.kcal,
    required this.minutes,
    this.steps = 0,
    this.thumbAsset,
    this.icon = Icons.fitness_center,
  });

  final String id;
  final String title;
  final String detail;
  final int kcal;
  final int minutes;
  final int steps;
  final String? thumbAsset;
  final IconData icon;
}

class WeeklyBar {
  const WeeklyBar(this.day, this.fraction);
  final String day;
  final double fraction; // 0..1 of max bar height
}

/// Index of "today" inside [mockWeeklyRhythm] (Saturday).
const int mockTodayIndex = 5;

const List<WeeklyBar> mockWeeklyRhythm = [
  WeeklyBar('M', 0.825),
  WeeklyBar('T', 1.0),
  WeeklyBar('W', 0.567),
  WeeklyBar('T', 1.0),
  WeeklyBar('F', 0.95),
  WeeklyBar('S', 0.608),
  WeeklyBar('S', 0.192),
];

const List<WorkoutEntry> mockTodayWorkouts = [
  WorkoutEntry(
    id: 'w1',
    title: 'Morning Brisk Walk',
    detail: '25 mins • 2,800 steps • 8:30 AM',
    kcal: 110,
    minutes: 25,
    steps: 2800,
    thumbAsset: 'assets/images/progress_tracking/morning_walk.png',
    icon: Icons.directions_walk,
  ),
  WorkoutEntry(
    id: 'w2',
    title: 'Upper Body Strength',
    detail: '35 mins • Moderate exertion • 5:30 PM',
    kcal: 130,
    minutes: 35,
    thumbAsset: 'assets/images/progress_tracking/upper_body.png',
    icon: Icons.fitness_center,
  ),
];

const int mockBaseActiveMinutes = 42;
const int mockBaseSteps = 6420;
const int mockStepsGoal = 10000;
const int mockBurnGoal = 500;
