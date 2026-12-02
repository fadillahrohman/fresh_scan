import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';

class RecommendationActionButtons extends StatelessWidget {
  final bool feedbackSubmitted;
  final VoidCallback onBackToHome;
  final VoidCallback onReportFeedback;

  const RecommendationActionButtons({
    super.key,
    required this.feedbackSubmitted,
    required this.onBackToHome,
    required this.onReportFeedback,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: onBackToHome,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFF1A1A1A), width: 1.5),
              ),
            ),
            child: Text(
              'Kembali ke Beranda',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton(
            onPressed: feedbackSubmitted ? null : onReportFeedback,
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              side: const BorderSide(color: Color(0xFF1A1A1A), width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text(
              feedbackSubmitted ? 'Koreksi Terkirim' : 'Laporkan Hasil Keliru',
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: feedbackSubmitted
                    ? AppColors.primaryGreen
                    : const Color(0xFF1A1A1A),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
