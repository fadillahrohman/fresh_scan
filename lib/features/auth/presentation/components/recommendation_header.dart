import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RecommendationHeader extends StatelessWidget {
  final String title;
  final VoidCallback onBack;

  const RecommendationHeader({
    super.key,
    this.title = 'Rekomendasi',
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: onBack,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF1A1A1A), width: 1.5),
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                size: 21,
                color: Color(0xFF1A1A1A),
              ),
            ),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF1A1A1A),
              ),
            ),
          ),
          const SizedBox(width: 42),
        ],
      ),
    );
  }
}
