import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_image_urls.dart';
import '../components/recent_activity_tile.dart';
import 'scan_result_page.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  void _openScanResult(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ScanResultPage()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Riwayat Scan',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Daftar hasil pengecekan kesegaran buahmu.',
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF6B7265),
                ),
              ),
              const SizedBox(height: 18),
              RecentActivityTile(
                title: 'Jeruk • Kurang Segar',
                timestamp: 'Hari ini, 14:32',
                imageUrl: AppImageUrls.orange,
                onTap: () => _openScanResult(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
