import 'package:flutter/material.dart';

import '../data/progress_mock_data.dart';
import 'pt_colors.dart';

/// One row of "Today's Completed Workouts".
class WorkoutTile extends StatelessWidget {
  const WorkoutTile({super.key, required this.entry});

  final WorkoutEntry entry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: PtColors.cardShadow,
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(width: 56, height: 56, child: _thumb()),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: PtColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  entry.detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12.5, color: PtColors.body),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${entry.kcal}',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                  color: PtColors.primary,
                ),
              ),
              const Text(
                'kcal',
                style: TextStyle(fontSize: 12, color: PtColors.body),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _thumb() {
    Widget fallback() => Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [PtColors.mint, PtColors.teal],
        ),
      ),
      child: Icon(entry.icon, color: PtColors.primary, size: 26),
    );
    final asset = entry.thumbAsset;
    if (asset == null) return fallback();
    return Image.asset(
      asset,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => fallback(),
    );
  }
}
