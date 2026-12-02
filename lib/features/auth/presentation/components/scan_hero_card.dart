import 'package:flutter/material.dart';

import 'mini_corner_brackets_painter.dart';
import 'scan_badges.dart';
import 'scan_fruit_photo.dart';
import 'scan_line_overlay.dart';

class ScanHeroCard extends StatelessWidget {
  /// Local file path of a new photo, or the photo URL of a saved scan.
  final String? imagePath;
  final String fallbackImageUrl;
  final String fruitName;
  final String fruitLabelAsset;
  final bool isScanning;

  final Animation<double> cardScale;

  final Animation<double> badgeScale;

  final Animation<double> scanLineAnimation;

  const ScanHeroCard({
    super.key,
    required this.imagePath,
    required this.fallbackImageUrl,
    required this.fruitName,
    required this.fruitLabelAsset,
    required this.isScanning,
    required this.cardScale,
    required this.badgeScale,
    required this.scanLineAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 278,
      width: double.infinity,
      child: ScaleTransition(
        scale: cardScale,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            _buildPhotoFrame(),
            Positioned(
              top: 14,
              left: 6,
              child: ScanSuccessBadge(scale: badgeScale),
            ),
            Positioned(
              bottom: 12,
              child: FruitNamePill(fruitName: fruitName, scale: badgeScale),
            ),
            Positioned(
              right: 2,
              bottom: 18,
              child: FruitLabelIllustration(
                assetPath: fruitLabelAsset,
                scale: badgeScale,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoFrame() {
    return Transform.rotate(
      angle: -0.055,
      child: Container(
        width: 300,
        height: 215,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFF1A1A1A), width: 1.5),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ScanFruitPhoto(
                imagePath: imagePath,
                fallbackImageUrl: fallbackImageUrl,
              ),
              const Padding(
                padding: EdgeInsets.all(14),
                child: CustomPaint(painter: MiniCornerBracketsPainter()),
              ),
              if (isScanning) ScanLineOverlay(animation: scanLineAnimation),
              if (isScanning) const ScanningStatusPill(),
            ],
          ),
        ),
      ),
    );
  }
}
