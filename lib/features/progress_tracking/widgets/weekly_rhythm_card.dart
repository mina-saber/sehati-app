import 'package:flutter/material.dart';

import '../data/progress_mock_data.dart';
import 'pt_colors.dart';

/// "Weekly Rhythm" bar chart card.
class WeeklyRhythmCard extends StatelessWidget {
  const WeeklyRhythmCard({
    super.key,
    this.completedDays = 5,
    this.streakDays = 4,
  });

  final int completedDays;
  final int streakDays;

  static const double _maxBar = 81;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: PtColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Weekly Rhythm',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: PtColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$completedDays of 7 days completed target',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: PtColors.body,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3E4FB),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.stars_outlined,
                      size: 15,
                      color: PtColors.primary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Streak: ${streakDays}d',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: PtColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: _maxBar + 30,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < mockWeeklyRhythm.length; i++) ...[
                  if (i > 0) const SizedBox(width: 4),
                  Expanded(child: _bar(i)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bar(int i) {
    final b = mockWeeklyRhythm[i];
    final isToday = i == mockTodayIndex;
    final isFuture = i > mockTodayIndex;
    final color = isToday
        ? PtColors.primary
        : (isFuture ? PtColors.lavender : PtColors.mint);
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          height: _maxBar * b.fraction,
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          b.day,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
            color: isToday ? PtColors.primary : PtColors.body,
          ),
        ),
      ],
    );
  }
}
