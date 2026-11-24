import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum FreshnessLevel { fresh, lessFresh, rotten }

class FreshnessStatusBadge extends StatelessWidget {
  final String label;
  final FreshnessLevel level;
  final bool uppercase;

  const FreshnessStatusBadge({
    super.key,
    required this.label,
    this.level = FreshnessLevel.lessFresh,
    this.uppercase = true,
  });

  @override
  Widget build(BuildContext context) {
    final (bgColor, fgColor, icon) = switch (level) {
      FreshnessLevel.fresh => (
        const Color(0xFFDFF3E1),
        AppColors.darkGreen,
        Icons.check_circle_rounded,
      ),
      FreshnessLevel.lessFresh => (
        AppColors.warningAmber,
        AppColors.warningText,
        Icons.error_rounded,
      ),
      FreshnessLevel.rotten => (
        const Color(0xFFFCE0E0),
        AppColors.rottenRed,
        Icons.cancel_rounded,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: fgColor),
          const SizedBox(width: 6),
          Text(
            uppercase ? label.toUpperCase() : label,
            style: TextStyle(
              color: fgColor,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}
