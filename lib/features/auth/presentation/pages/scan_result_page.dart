import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/services/app_sound_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../components/ai_process_cards.dart';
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

  final String? dominantColor;
  final double? darkSpotRatio;
  final String? svmClass;
  final int? svmConfidence;
  final String? rfClass;
  final int? rfConfidence;
  final List<String>? firedRules;

  const ScanResultPage({
    super.key,
    this.imagePath,
    this.fruitName = 'Apel',
    this.isFresh = true,
    this.freshPercentage = 95,
    this.rottenPercentage = 5,
    this.reason,
    this.triggeredRule = 'R1',
    this.dominantColor,
    this.darkSpotRatio,
    this.svmClass,
    this.svmConfidence,
    this.rfClass,
    this.rfConfidence,
    this.firedRules,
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

  bool _isScanning = true;
  bool _isSaved = false;
  int _scanStep = 0; // 0 = CV + SVM, 1 = Random Forest, 2 = Forward Chaining

  @override
  void initState() {
    super.initState();

    _scanLineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    );
    _bounceScale = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.elasticOut),
    );

    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _badgeScale = CurvedAnimation(
      parent: _revealController,
      curve: Curves.easeOutBack,
    );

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
    super.dispose();
  }

  Future<void> _playBubblePop() async {
    await AppSoundService.instance.play(AppAssets.bubblePop);
  }

  Future<void> _runResultSequence() async {
    // Stage 0: Computer Vision (HSV/GLCM Feature Extraction & SVM Classification)
    setState(() => _scanStep = 0);
    await Future.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;

    // Stage 1: Artificial Intelligence (Random Forest Classifier)
    setState(() => _scanStep = 1);
    await Future.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;

    // Stage 2: Expert System (Forward Chaining Rule-Based Reasoning)
    setState(() => _scanStep = 2);
    await Future.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;

    _scanLineController.stop();
    setState(() => _isScanning = false);
    _playBubblePop();

    await _bounceController.forward();
    if (!mounted) return;

    _revealController.forward();
    _metricsController.forward();
  }

  String _resolveDominantColor() {
    if (widget.dominantColor != null && widget.dominantColor!.isNotEmpty) {
      return widget.dominantColor!;
    }
    final normalized = widget.fruitName.toLowerCase();
    if (normalized.contains('pisang') || normalized.contains('banana')) {
      return widget.isFresh ? 'Kuning Cerah' : 'Cokelat';
    }
    if (normalized.contains('jeruk') || normalized.contains('orange')) {
      return 'Oranye Cerah';
    }
    return 'Merah Cerah';
  }

  double _resolveDarkSpotRatio() {
    return widget.darkSpotRatio ?? (widget.isFresh ? 3.2 : 14.8);
  }

  String _resolveSvmClass() {
    return widget.svmClass ?? (widget.isFresh ? 'Segar' : 'Kurang segar');
  }

  int _resolveSvmConfidence() {
    return widget.svmConfidence ?? widget.freshPercentage;
  }

  String _resolveRfClass() {
    return widget.rfClass ?? (widget.isFresh ? 'Segar' : 'Kurang segar');
  }

  int _resolveRfConfidence() {
    return widget.rfConfidence ?? widget.freshPercentage;
  }

  List<String> _resolveFiredRules() {
    if (widget.firedRules != null && widget.firedRules!.isNotEmpty) {
      return widget.firedRules!;
    }
    return ['R0-A', widget.triggeredRule, if (widget.isFresh) 'R6'];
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
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const ScannerPage()));
  }

  void _onSeeRecommendation() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RecommendationPage(
          fruitName: widget.fruitName,
          finalStatus: widget.isFresh ? 'Segar' : 'Kurang segar',
          triggeredRules: _resolveFiredRules(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final finalStatus = widget.isFresh ? 'Segar' : 'Kurang segar';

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
              if (_isScanning) ...[
                ScanPipelineStepper(activeStep: _scanStep),
              ] else ...[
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
                const SizedBox(height: 14),
                AiInferenceDetailCard(
                  dominantColor: _resolveDominantColor(),
                  darkSpotRatio: _resolveDarkSpotRatio(),
                  svmClass: _resolveSvmClass(),
                  svmConfidence: _resolveSvmConfidence(),
                  rfClass: _resolveRfClass(),
                  rfConfidence: _resolveRfConfidence(),
                  firedRules: _resolveFiredRules(),
                  finalStatus: finalStatus,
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
            ],
          ),
        ),
      ),
    );
  }
}
