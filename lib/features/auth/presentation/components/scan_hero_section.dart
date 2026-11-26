import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';

class ScanHeroSection extends StatefulWidget {
  final VoidCallback onStartScan;

  const ScanHeroSection({super.key, required this.onStartScan});

  @override
  State<ScanHeroSection> createState() => _ScanHeroSectionState();
}

class _ScanHeroSectionState extends State<ScanHeroSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shineController;

  @override
  void initState() {
    super.initState();
  // Total 3.5 seconds: ~1.4 seconds for the glint sweep, the rest is a pause
    _shineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3500),
    )..repeat();
  }

  @override
  void dispose() {
    _shineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            top: 48,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.primaryGreen,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: const Color(0xFF1A1A1A), width: 2.5),
              ),
            ),
          ),

          // Shimmer effect from left to right (between the background and the image)
          Positioned(
            top: 48 + 2.5,
            left: 2.5,
            right: 2.5,
            bottom: 2.5,
            child: IgnorePointer(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(25.5),
                child: AnimatedBuilder(
                  animation: _shineController,
                  builder: (context, _) {
                    final sweep = const Interval(
                      0.0,
                      0.6,
                    ).transform(_shineController.value);
                    final t = Curves.easeInOut.transform(sweep);

                    return DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: const Alignment(-1.0, -0.6),
                          end: const Alignment(1.0, 0.6),
                          colors: [
                            Colors.white.withValues(alpha: 0.0),
                            Colors.white.withValues(alpha: 0.38),
                            Colors.white.withValues(alpha: 0.0),
                          ],
                          stops: const [0.38, 0.5, 0.62],
                          transform: _SlideGradientTransform(t * 2 - 1),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),

          // Ilustrasi
          Padding(
            padding: const EdgeInsets.only(left: 42, right: 12, bottom: 2),
            child: Image.asset(
              AppAssets.homePageIllustration,
              height: 270,
              fit: BoxFit.contain,
            ),
          ),

          Positioned(
            bottom: 16,
            child: Transform.translate(
              offset: const Offset(-8, 0),
              child: Material(
                color: AppColors.yellowBanana,
                borderRadius: BorderRadius.circular(32),
                child: InkWell(
                  onTap: widget.onStartScan,
                  borderRadius: BorderRadius.circular(32),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(
                        color: const Color(0xFF1A1A1A),
                        width: 2.2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.crop_free_rounded,
                          size: 22,
                          color: Color(0xFF1A1A1A),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Mulai Scan',
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF1A1A1A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shifts the gradient horizontally.
/// [slide] = -1 (shimmer off to the left) to 1 (shimmer off to the right).
class _SlideGradientTransform extends GradientTransform {
  final double slide;

  const _SlideGradientTransform(this.slide);

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * slide, 0.0, 0.4);
  }
}
