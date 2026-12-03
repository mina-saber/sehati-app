import 'package:flutter/material.dart';

import 'pt_colors.dart';

/// SEHATI top bar used by screen 18 (logo, bell, avatar).
class PtAppHeader extends StatelessWidget {
  const PtAppHeader({super.key, this.onNotificationsTap, this.onProfileTap});

  final VoidCallback? onNotificationsTap;
  final VoidCallback? onProfileTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: PtColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.spa, color: Colors.white, size: 19),
            ),
            const SizedBox(width: 10),
            const Text(
              'SEHATI',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: PtColors.ink,
                letterSpacing: 0.2,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: onNotificationsTap,
              behavior: HitTestBehavior.opaque,
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(Icons.notifications_none,
                    color: PtColors.ink, size: 22),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onProfileTap,
              child: Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: PtColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person, color: Colors.white, size: 17),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
