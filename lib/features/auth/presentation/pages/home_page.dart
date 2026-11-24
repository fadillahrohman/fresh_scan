import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_image_urls.dart';
import '../../../../core/theme/app_colors.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import 'login_page.dart';
import '../components/fruit_category_card.dart';
import '../components/recent_activity_tile.dart';
import '../components/scan_hero_banner.dart';
import 'scan_result_page.dart';
import 'scanner_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  void _openScanner() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ScannerPage()));
  }

  void _openSampleResult() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ScanResultPage()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _selectedIndex == 0
            ? _buildBerandaContent()
            : _buildPlaceholderTab(),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.surfaceWhite,
        selectedItemColor: AppColors.primaryGreen,
        unselectedItemColor: AppColors.textSecondary,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
        unselectedLabelStyle: const TextStyle(fontSize: 12),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_rounded),
            label: 'Riwayat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.info_outline_rounded),
            label: 'Info',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildBerandaContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hai, Fruit Lover! 👋',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Yuk, cek kesegaran buahmu.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(
                  Icons.notifications_rounded,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ScanHeroBanner(onStartScan: _openScanner),
          const SizedBox(height: 22),
          const Row(
            children: [
              Icon(Icons.eco_rounded, size: 18, color: AppColors.primaryGreen),
              SizedBox(width: 6),
              Text(
                'Buah yang bisa dipindai',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              FruitCategoryCard(
                name: 'Apel',
                imageUrl: AppImageUrls.apple,
                onTap: _openScanner,
              ),
              const SizedBox(width: 12),
              FruitCategoryCard(
                name: 'Jeruk',
                imageUrl: AppImageUrls.orange,
                onTap: _openScanner,
              ),
              const SizedBox(width: 12),
              FruitCategoryCard(
                name: 'Pisang',
                imageUrl: AppImageUrls.banana,
                onTap: _openScanner,
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Aktivitas terakhir',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _selectedIndex = 1),
                child: const Text(
                  'Lihat semua >',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          RecentActivityTile(
            title: 'Apel • Kurang Segar',
            timestamp: 'Hari ini, 14:32',
            imageUrl: AppImageUrls.apple,
            onTap: _openSampleResult,
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderTab() {
    if (_selectedIndex == 3) {
      return Center(
        child: ElevatedButton.icon(
          onPressed: () {
            context.read<AuthBloc>().add(LogoutRequested());
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const LoginPage()),
            );
          },
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Keluar Akun'),
        ),
      );
    }

    final titles = ['', 'Riwayat Pemindaian', 'Informasi & Aturan Pakar'];
    return Center(
      child: Text(
        titles[_selectedIndex],
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.darkGreen,
        ),
      ),
    );
  }
}
