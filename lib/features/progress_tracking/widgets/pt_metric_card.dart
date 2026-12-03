import 'package:flutter/material.dart';

import 'pt_colors.dart';

/// Small white stat card: coloured icon tile, title + value, trailing widget.
class PtMetricCard extends StatelessWidget {
  const PtMetricCard({
    super.key,
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.value,
    required this.trailing,
  });

  final IconData icon;
  final Color iconBg;
  final String title;
  final Widget value;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: PtColors.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 22, color: const Color(0xFF0B3D2E)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: PtColors.body)),
                const SizedBox(height: 2),
                value,
              ],
            ),
          ),
          const SizedBox(width: 8),
          trailing,
        ],
      ),
    );
  }
}
