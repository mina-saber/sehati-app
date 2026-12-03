import 'package:flutter/material.dart';

import '../data/progress_mock_data.dart';
import 'pt_colors.dart';

/// Section header + horizontally scrolling preset chips.
class QuickActivityLog extends StatelessWidget {
  const QuickActivityLog({super.key, required this.onPresetTap});

  final ValueChanged<ActivityPreset> onPresetTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Quick Activity Log',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                color: PtColors.ink,
              ),
            ),
            Text(
              'Instant Preset',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: PtColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 88,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.hardEdge,
            padding: const EdgeInsets.only(bottom: 8),
            itemCount: mockActivityPresets.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final p = mockActivityPresets[i];
              return GestureDetector(
                onTap: () => onPresetTap(p),
                child: Container(
                  width: 72,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: PtColors.cardShadow,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: PtColors.lavender,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(p.icon, size: 21, color: PtColors.primary),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        p.name,
                        style: const TextStyle(
                          fontSize: 13,
                          color: PtColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
