import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';

class ScanSuccessBadge extends StatelessWidget {
  final Animation<double> scale;

  const ScanSuccessBadge({super.key, required this.scale});

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: scale,
      child: Transform.rotate(
        angle: -0.22,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: const ShapeDecoration(
            color: AppColors.primaryGreen,
            shape: StadiumBorder(
              side: BorderSide(color: Color(0xFF1A1A1A), width: 1.5),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 13,
                  color: AppColors.primaryGreen,
                ),
              ),
              const SizedBox(width: 7),
              Text(
                'Scan Berhasil!',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FruitNamePill extends StatelessWidget {
  final String fruitName;
  final Animation<double> scale;

  const FruitNamePill({
    super.key,
    required this.fruitName,
    required this.scale,
  });

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: scale,
      child: Transform.rotate(
        angle: -0.07,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 9),
          decoration: const ShapeDecoration(
            color: Colors.white,
            shape: StadiumBorder(
              side: BorderSide(color: Color(0xFF1A1A1A), width: 1.5),
            ),
          ),
          child: Text(
            'Buah $fruitName',
            style: GoogleFonts.poppins(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF1A1A1A),
            ),
          ),
        ),
      ),
    );
  }
}

// Illustration of fruit characters (fresh / not fresh), bottom right corner.
class FruitLabelIllustration extends StatelessWidget {
  final String assetPath;
  final Animation<double> scale;

  const FruitLabelIllustration({
    super.key,
    required this.assetPath,
    required this.scale,
  });

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: scale,
      child: Image.asset(assetPath, width: 96, height: 96, fit: BoxFit.contain),
    );
  }
}
