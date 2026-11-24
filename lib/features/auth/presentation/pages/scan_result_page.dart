import 'package:flutter/material.dart';

import '../../../../core/components/freshness_status_badge.dart';
import '../../../../core/components/fresho_network_image.dart';
import '../../../../core/components/fresho_top_bar.dart';
import '../../../../core/components/primary_pill_button.dart';
import '../../../../core/constants/app_image_urls.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../scan/presentation/components/confidence_breakdown_card.dart';
import '../../../scan/presentation/components/rule_explanation_card.dart';
import '../../../scan/presentation/pages/recommendation_page.dart';

class ScanResultPage extends StatelessWidget {
  const ScanResultPage({super.key});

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
                    FreshoNetworkImage(
                      imageUrl: AppImageUrls.apple,
                      width: 165,
                      height: 165,
                      borderRadius: 24,
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Apel terdeteksi',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkGreen,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const FreshnessStatusBadge(
                      label: 'KURANG SEGAR',
                      level: FreshnessLevel.lessFresh,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Keyakinan: 87%',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const ConfidenceBreakdownCard(
                      freshRatio: 0.08,
                      lessFreshRatio: 0.87,
                      rottenRatio: 0.05,
                    ),
                    const SizedBox(height: 14),
                    const RuleExplanationCard(
                      reason: 'Terdapat bercak gelap pada permukaan buah.',
                      triggeredRule: 'R3',
                    ),
                    const SizedBox(height: 20),
                    PrimaryPillButton(
                      label: 'Lihat rekomendasi',
                      trailingIcon: Icons.arrow_forward_rounded,
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const RecommendationPage(),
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
