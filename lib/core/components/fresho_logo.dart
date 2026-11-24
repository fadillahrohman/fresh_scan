import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class FreshoLogo extends StatelessWidget {
  const FreshoLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 14,
          height: 28,
          decoration: const BoxDecoration(
            border: Border(
              left: BorderSide(color: AppColors.primaryGreen, width: 4),
              top: BorderSide(color: AppColors.primaryGreen, width: 4),
            ),
            borderRadius: BorderRadius.only(topLeft: Radius.circular(16)),
          ),
        ),
        const SizedBox(width: 2),
        const Text(
          'FRESHO',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
            color: AppColors.darkGreen,
          ),
        ),
        const SizedBox(width: 4),
        const Icon(Icons.auto_awesome, size: 18, color: AppColors.warningAmber),
      ],
    );
  }
}
