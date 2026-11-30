import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/components/state_views.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../auth/presentation/components/bottom_nav_bar.dart';
import '../../../auth/presentation/pages/settings_page.dart';
import '../../../scan/presentation/bloc/history_bloc.dart';
import '../../../scan/presentation/bloc/history_event.dart';
import '../../../scan/presentation/bloc/history_state.dart';
import '../../../scan/presentation/components/history_record_tile.dart';
import '../components/poker_fruit_carousel.dart';
import '../components/scan_hero_section.dart';
import '../utils/current_user_id.dart';
import 'history_page.dart';
import 'scanner_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  /// How many saved scans the home page shows under "Aktivitas terakhir".
  static const int _recentCount = 3;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  void _loadHistory() {
    context.read<HistoryBloc>().add(HistoryRequested(context.currentUserId));
  }

  void _openScanner(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ScannerPage()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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

  Widget _buildRecentActivity(HistoryState state) {
    if (state is HistoryError) {
      return StateMessageCard.error(
        title: 'Aktivitas gagal dimuat',
        message: state.message,
        onAction: _loadHistory,
      );
    }
    if (state is! HistoryLoaded) return const SkeletonTile();

    if (state.records.isEmpty) {
      return const StateMessageCard(
        icon: Icons.eco_rounded,
        title: 'Belum ada aktivitas',
        message:
            'Scan buah pertamamu, lalu simpan hasilnya agar muncul di sini.',
      );
    }

    final recent = state.records.take(_recentCount).toList();
    return Column(
      children: [
        for (var i = 0; i < recent.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          HistoryRecordTile(record: recent[i]),
        ],
      ],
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
                BlocBuilder<HistoryBloc, HistoryState>(
                  builder: (context, state) => _buildRecentActivity(state),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
