import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_image_urls.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../auth/presentation/components/bottom_nav_bar.dart';
import '../../../auth/presentation/pages/settings_page.dart';
import '../components/poker_fruit_carousel.dart';
import '../components/recent_activity_tile.dart';
import '../components/scan_hero_section.dart';
import 'history_page.dart';
import 'scan_result_page.dart';
import 'scanner_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  void _openScanner(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ScannerPage()));
  }

  void _openScanResult(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ScanResultPage()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildBerandaContent(context),
          const HistoryPage(),
          const SettingsPage(),
        ],
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }

  Widget _buildBerandaContent(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: 0,
          right: 0,
          child: Image.asset(
            AppAssets.greenWaveShape2,
            width: 155,
            fit: BoxFit.contain,
          ),
        ),
        SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    String firstName = 'Peeps!';
                    if (state is AuthAuthenticated &&
                        state.user.displayName != null &&
                        state.user.displayName!.trim().isNotEmpty) {
                      firstName = state.user.displayName!
                          .trim()
                          .split(' ')
                          .first;
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hai, $firstName 👋',
                          style: GoogleFonts.poppins(
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF1A1A1A),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Yuk, cek kesegaran buahmu.',
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF1A1A1A),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 18),
                ScanHeroSection(onStartScan: () => _openScanner(context)),
                const SizedBox(height: 20),
                Text.rich(
                  TextSpan(
                    text: 'Buah yang bisa di-',
                    style: GoogleFonts.poppins(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1A1A1A),
                    ),
                    children: const [
                      TextSpan(
                        text: 'scan',
                        style: TextStyle(fontStyle: FontStyle.italic),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const PokerFruitCarousel(),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Aktivitas terakhir',
                      style: GoogleFonts.poppins(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF1A1A1A),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => _currentIndex = 1),
                      child: Text(
                        'Lihat semua >',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF1A1A1A),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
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
      ],
    );
  }
}
