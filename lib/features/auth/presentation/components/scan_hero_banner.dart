import 'package:flutter/material.dart';

import '../../../../core/components/fresho_network_image.dart';
import '../../../../core/constants/app_image_urls.dart';
import '../../../../core/theme/app_colors.dart';

class ScanHeroBanner extends StatelessWidget {
  final VoidCallback onStartScan;

  const ScanHeroBanner({super.key, required this.onStartScan});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: BoxDecoration(
        color: AppColors.bannerGreen,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x264D7E2A),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.lightGreenAccent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const FreshoNetworkImage(
                  imageUrl: AppImageUrls.homeBannerScan,
                  width: 140,
                  height: 120,
                  borderRadius: 15,
                ),
              ),
              Positioned(
                right: 12,
                top: 8,
                child: Icon(
                  Icons.auto_awesome,
                  color: AppColors.warningAmber,
                  size: 24,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 44,
            child: ElevatedButton.icon(
              onPressed: onStartScan,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.surfaceWhite,
                foregroundColor: AppColors.darkGreen,
                elevation: 2,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              icon: const Icon(Icons.qr_code_scanner_rounded, size: 20),
              label: const Text(
                'Mulai Pindai',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
