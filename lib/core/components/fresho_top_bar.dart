import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class FreshoTopBar extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback? onHome;

  const FreshoTopBar({super.key, required this.onBack, this.onHome});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded, size: 24),
            color: AppColors.textPrimary,
          ),
          if (onHome != null)
            IconButton(
              onPressed: onHome,
              icon: const Icon(Icons.home_rounded, size: 24),
              color: AppColors.darkGreen,
            ),
        ],
      ),
    );
  }
}
