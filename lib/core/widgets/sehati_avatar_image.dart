import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Displays a remote avatar [avatarUrl] with graceful fallback to a bundled
/// [assetPath] and finally a generic person icon.
class SehatiAvatarImage extends StatelessWidget {
  const SehatiAvatarImage({
    super.key,
    required this.assetPath,
    this.avatarUrl,
    this.fallbackIconSize = 40,
  });

  final String? avatarUrl;
  final String assetPath;
  final double fallbackIconSize;

  @override
  Widget build(BuildContext context) {
    final Widget assetFallback = Image.asset(
      assetPath,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Icon(
        Icons.person_rounded,
        size: fallbackIconSize,
        color: AppColors.textMuted,
      ),
    );

    final String? url = avatarUrl?.trim();
    if (url != null && url.isNotEmpty) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => assetFallback,
      );
    }
    return assetFallback;
  }
}
