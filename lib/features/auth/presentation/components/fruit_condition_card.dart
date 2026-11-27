import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';

class FruitConditionCard extends StatelessWidget {
  final int freshPercentage;
  final int rottenPercentage;

  final Animation<double> progress;

  const FruitConditionCard({
    super.key,
    required this.freshPercentage,
    required this.rottenPercentage,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1A1A1A), width: 1.5),
      ),
      child: AnimatedBuilder(
        animation: progress,
        builder: (context, _) {
          final p = progress.value;
          final currentFresh = (freshPercentage * p).round();
          final currentRotten = (rottenPercentage * p).round();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Image.asset(
                    AppAssets.icCondition,
                    width: 22,
                    height: 22,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Kondisi Buah',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1A1A1A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ConditionBarRow(
                label: 'Segar',
                fraction: (freshPercentage / 100) * p,
                percentageText: '$currentFresh%',
                activeColor: AppColors.primaryGreen,
                trackColor: const Color(0xFFDFF7EA),
              ),
              const SizedBox(height: 10),
              ConditionBarRow(
                label: 'Busuk',
                fraction: (rottenPercentage / 100) * p,
                percentageText: '$currentRotten%',
                activeColor: AppColors.rottenRed,
                trackColor: const Color(0xFFFADBD8),
              ),
            ],
          );
        },
      ),
    );
  }
}

class ConditionBarRow extends StatelessWidget {
  final String label;
  final double fraction;
  final String percentageText;
  final Color activeColor;
  final Color trackColor;

  const ConditionBarRow({
    super.key,
    required this.label,
    required this.fraction,
    required this.percentageText,
    required this.activeColor,
    required this.trackColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 62,
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1A1A1A),
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 10,
            decoration: BoxDecoration(
              color: trackColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: fraction.clamp(0.0, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: activeColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 38,
          child: Text(
            percentageText,
            textAlign: TextAlign.right,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1A1A1A),
            ),
          ),
        ),
      ],
    );
  }
}
