import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../components/fruit_condition_card.dart';
import '../components/scan_action_buttons.dart';
import '../components/scan_explanation_card.dart';
import '../components/scan_hero_card.dart';
import '../utils/scan_fruit_resolver.dart';
import 'recommendation_page.dart';
import 'scanner_page.dart';

class ScanResultPage extends StatefulWidget {
  final String? imagePath;
  final String fruitName;
  final bool isFresh;
  final int freshPercentage;
  final int rottenPercentage;
  final String? reason;
  final String triggeredRule;

  const ScanResultPage({
    super.key,
    this.imagePath,
    this.fruitName = 'Apel',
    this.isFresh = true,
    this.freshPercentage = 95,
    this.rottenPercentage = 5,
    this.reason,
    this.triggeredRule = 'R1',
  });

  @override
  State<ScanResultPage> createState() => _ScanResultPageState();
}

class _ScanResultPageState extends State<ScanResultPage>
    with TickerProviderStateMixin {
  late final AnimationController _scanLineController;
  late final AnimationController _bounceController;
  late final AnimationController _revealController;
  late final AnimationController _metricsController;

  late final Animation<double> _bounceScale;
  late final Animation<double> _badgeScale;
  late final Animation<double> _metricsProgress;

  final AudioPlayer _audioPlayer = AudioPlayer();

  bool _isScanning = true;
  bool _isSaved = false;

  @override
  void initState() {
    super.initState();

    // Garis scan naik-turun saat pemindaian
    _scanLineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    // Bounce kartu foto
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    );
    _bounceScale = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.elasticOut),
    );

    // Pop-in badge, nama buah, ilustrasi label
    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _badgeScale = CurvedAnimation(
      parent: _revealController,
      curve: Curves.easeOutBack,
    );

    // Bar kondisi & hitungan persentase
    _metricsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _metricsProgress = CurvedAnimation(
      parent: _metricsController,
      curve: Curves.easeOutCubic,
    );

    _runResultSequence();
  }

  @override
  void dispose() {
    _scanLineController.dispose();
    _bounceController.dispose();
    _revealController.dispose();
    _metricsController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playBubblePop() async {
    try {
      final assetPath = AppAssets.bubblePop.replaceFirst('assets/', '');
      await _audioPlayer.play(AssetSource(assetPath));
    } catch (_) {
      // Abaikan error audio agar animasi UI tetap berjalan
    }
  }

  Future<void> _runResultSequence() async {
    await Future.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;

    _scanLineController.stop();
    setState(() => _isScanning = false);
    _playBubblePop();

    await _bounceController.forward();
    if (!mounted) return;

    _revealController.forward();
    _metricsController.forward();
  }

  void _onSaveResult() {
    if (_isSaved) return;
    setState(() => _isSaved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Hasil scan Buah ${widget.fruitName} berhasil disimpan ke riwayat.',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
        ),
        backgroundColor: AppColors.primaryGreen,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _onRescan() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const ScannerPage()),
    );
  }

  void _onSeeRecommendation() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RecommendationPage(
          fruitName: widget.fruitName,
          finalStatus: widget.isFresh ? 'Segar' : 'Kurang segar',
          triggeredRules: [widget.triggeredRule, if (widget.isFresh) 'R6'],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 28),
          child: Column(
            children: [
              ScanHeroCard(
                imagePath: widget.imagePath,
                fallbackImageUrl: ScanFruitResolver.defaultNetworkImage(
                  widget.fruitName,
                ),
                fruitName: widget.fruitName,
                fruitLabelAsset: ScanFruitResolver.labelAsset(
                  widget.fruitName,
                  isFresh: widget.isFresh,
                ),
                isScanning: _isScanning,
                cardScale: _isScanning
                    ? const AlwaysStoppedAnimation(0.95)
                    : _bounceScale,
                badgeScale: _badgeScale,
                scanLineAnimation: _scanLineController,
              ),
              const SizedBox(height: 18),
              FruitConditionCard(
                freshPercentage: widget.freshPercentage,
                rottenPercentage: widget.rottenPercentage,
                progress: _metricsProgress,
              ),
              const SizedBox(height: 14),
              ScanExplanationCard(
                reason: ScanFruitResolver.reasonText(
                  widget.fruitName,
                  reason: widget.reason,
                ),
                triggeredRule: widget.triggeredRule,
              ),
              const SizedBox(height: 18),
              ScanSecondaryActions(
                isSaved: _isSaved,
                onSave: _onSaveResult,
                onRescan: _onRescan,
              ),
              const SizedBox(height: 14),
              ScanPrimaryButton(
                label: 'Lihat Rekomendasi',
                onPressed: _onSeeRecommendation,
              ),
            ],
          ),
        ),
      ),
    );
  }
}