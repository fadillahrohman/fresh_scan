import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_assets.dart';

class RecentActivityTile extends StatelessWidget {
  final String title;
  final String timestamp;
  final String? imageUrl;

  /// Local photo saved with the scan; used before [imageUrl].
  final String? imagePath;

  /// Shown when there is no photo or it cannot be loaded.
  final String fallbackAsset;
  final VoidCallback onTap;

  const RecentActivityTile({
    super.key,
    required this.title,
    required this.timestamp,
    this.imageUrl,
    this.imagePath,
    this.fallbackAsset = AppAssets.cardOrang,
    required this.onTap,
  });

  Widget _fallback() =>
      Image.asset(fallbackAsset, width: 64, height: 52, fit: BoxFit.contain);

  Widget _thumbnail() {
    final path = imagePath;
    if (path != null && path.isNotEmpty && !kIsWeb) {
      return Image.file(
        File(path),
        width: 64,
        height: 52,
        fit: BoxFit.cover,
        cacheWidth: 192,
        errorBuilder: (_, _, _) => _fallback(),
      );
    }
    if (imageUrl != null) {
      return Image.network(
        imageUrl!,
        width: 64,
        height: 52,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _fallback(),
      );
    }
    return _fallback();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF1A1A1A), width: 1.6),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: _thumbnail(),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      timestamp,
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF6B7265),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 32,
                color: Color(0xFF1A1A1A),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
