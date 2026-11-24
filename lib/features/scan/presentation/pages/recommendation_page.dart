import 'package:flutter/material.dart';

import '../../../../core/components/freshness_status_badge.dart';
import '../../../../core/components/fresho_network_image.dart';
import '../../../../core/components/fresho_top_bar.dart';
import '../../../../core/components/primary_pill_button.dart';
import '../../../../core/constants/app_image_urls.dart';
import '../../../../core/theme/app_colors.dart';
import '../components/freshness_tips_card.dart';

class RecommendationPage extends StatelessWidget {
  const RecommendationPage({super.key});

  void _backToHome(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            FreshoTopBar(
              onBack: () => Navigator.of(context).pop(),
              onHome: () => _backToHome(context),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                child: Column(
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          color: AppColors.warningAmber,
                          size: 22,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Masih bisa\ndimanfaatkan!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 24,
                            height: 1.2,
                            fontWeight: FontWeight.w800,
                            color: AppColors.darkGreen,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const FreshnessStatusBadge(
                      label: 'Kurang Segar',
                      level: FreshnessLevel.lessFresh,
                      uppercase: false,
                    ),
                    const SizedBox(height: 16),
                    FreshoNetworkImage(
                      imageUrl: AppImageUrls.juiceRecommendation,
                      width: 185,
                      height: 155,
                      borderRadius: 22,
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Segera olah menjadi\njus atau campuran makanan.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.35,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const FreshnessTipsCard(
                      title: 'Tips mengenali apel segar:',
                      tips: [
                        'Kulit mengkilap dan warna merata.',
                        'Tidak ada bercak gelap berlebihan.',
                      ],
                    ),
                    const SizedBox(height: 20),
                    PrimaryPillButton(
                      label: 'Simpan ke Riwayat',
                      leadingIcon: const Icon(Icons.bookmark_rounded, size: 19),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Hasil pemindaian disimpan ke Riwayat.',
                            ),
                            backgroundColor: AppColors.primaryGreen,
                          ),
                        );
                        _backToHome(context);
                      },
                    ),
                    const SizedBox(height: 10),
                    PrimaryPillButton(
                      label: 'Laporkan hasil',
                      isOutlined: true,
                      leadingIcon: const Icon(
                        Icons.warning_amber_rounded,
                        size: 19,
                        color: AppColors.darkGreen,
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Terima kasih, masukan hasil telah dicatat.',
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
