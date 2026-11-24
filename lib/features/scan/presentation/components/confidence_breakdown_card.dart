import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class ConfidenceBreakdownCard extends StatelessWidget {
  final double freshRatio;
  final double lessFreshRatio;
  final double rottenRatio;

  const ConfidenceBreakdownCard({
    super.key,
    required this.freshRatio,
    required this.lessFreshRatio,
    required this.rottenRatio,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          _buildProgressRow(
            label: 'Segar',
            ratio: freshRatio,
            color: AppColors.freshGreen,
          ),
          const SizedBox(height: 12),
          _buildProgressRow(
            label: 'Kurang segar',
            ratio: lessFreshRatio,
            color: AppColors.warningAmber,
          ),
          const SizedBox(height: 12),
          _buildProgressRow(
            label: 'Busuk',
            ratio: rottenRatio,
            color: AppColors.rottenRed,
          ),
        ],
      ),
    );
  }

  Widget _buildProgressRow({
    required String label,
    required double ratio,
    required Color color,
  }) {
    final percentage = '${(ratio * 100).round()}%';
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 92,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 7,
              backgroundColor: AppColors.surfaceCream,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 36,
          child: Text(
            percentage,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
