import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/services/app_sound_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../injection_container.dart';
import '../../../scan/domain/entities/scan_record.dart';
import '../../../scan/presentation/bloc/history_bloc.dart';
import '../../../scan/presentation/bloc/history_event.dart';
import '../../../scan/presentation/bloc/save_scan_bloc.dart';
import '../../../scan/presentation/bloc/save_scan_event.dart';
import '../../../scan/presentation/bloc/save_scan_state.dart';
import '../components/ai_process_cards.dart';
import '../components/fruit_condition_card.dart';
import '../components/scan_action_buttons.dart';
import '../components/scan_explanation_card.dart';
import '../components/scan_hero_card.dart';
import '../utils/current_user_id.dart';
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

  /// Rule that set the status (R2/R3/R4/R5). Derived from [finalStatus]
  /// when null.
  final String? triggeredRule;

  /// `Segar`, `Kurang segar`, or `Busuk` from forward chaining. When null it
  /// follows [isFresh]: Segar or Busuk.
  final String? finalStatus;

  /// Set when the page is opened from history: the result is shown at once
  /// and is already saved.
  final ScanRecord? savedRecord;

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
    this.triggeredRule,
    this.finalStatus,
    this.savedRecord,
    this.dominantColor,
    this.darkSpotRatio,
    this.svmClass,
    this.svmConfidence,
    this.rfClass,
    this.rfConfidence,
    this.firedRules,
  });

  factory ScanResultPage.fromRecord(ScanRecord record, {Key? key}) {
    return ScanResultPage(
      key: key,
      imagePath: record.imagePath,
      fruitName: record.fruitName,
      isFresh: record.isFresh,
      freshPercentage: record.freshPercentage,
      rottenPercentage: record.rottenPercentage,
      reason: record.reason,
      finalStatus: record.finalStatus,
      dominantColor: record.dominantColor,
      darkSpotRatio: record.darkSpotRatio,
      svmClass: record.svmClass,
      svmConfidence: record.svmConfidence,
      rfClass: record.rfClass,
      rfConfidence: record.rfConfidence,
      firedRules: record.firedRules,
      savedRecord: record,
    );
  }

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

  final SaveScanBloc _saveBloc = sl<SaveScanBloc>();

  bool _isScanning = true;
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

    if (widget.savedRecord != null) {
      _showResultImmediately();
    } else {
      _runResultSequence();
    }
  }

  void _showResultImmediately() {
    _scanLineController.stop();
    _isScanning = false;
    _bounceController.value = 1;
    _revealController.value = 1;
    _metricsController.value = 1;
  }

  @override
  void dispose() {
    _scanLineController.dispose();
    _bounceController.dispose();
    _revealController.dispose();
    _metricsController.dispose();
    _saveBloc.close();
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

  String get _finalStatus =>
      widget.finalStatus ?? (widget.isFresh ? 'Segar' : 'Busuk');

  bool get _isBanana {
    final n = widget.fruitName.toLowerCase();
    return n.contains('pisang') || n.contains('banana');
  }

  /// Status rule from the system design: R2 Segar, R3 Kurang segar
  /// (high spot ratio), R5 Busuk.
  String _resolveTriggeredRule() {
    if (widget.triggeredRule != null) return widget.triggeredRule!;
    switch (_finalStatus.toLowerCase()) {
      case 'busuk':
        return 'R5';
      case 'kurang segar':
        return 'R3';
      default:
        return 'R2';
    }
  }

  /// Recommendation rule: R6 Segar, R7 overripe banana, R8 Busuk.
  String? _recommendationRule() {
    switch (_finalStatus.toLowerCase()) {
      case 'segar':
        return 'R6';
      case 'busuk':
        return 'R8';
      default:
        return _isBanana ? 'R7' : null;
    }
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
    return widget.svmClass ?? (widget.isFresh ? 'Segar' : 'Busuk');
  }

  int _resolveSvmConfidence() {
    return widget.svmConfidence ?? widget.freshPercentage;
  }

  String _resolveRfClass() {
    return widget.rfClass ?? (widget.isFresh ? 'Segar' : 'Busuk');
  }

  int _resolveRfConfidence() {
    return widget.rfConfidence ?? widget.freshPercentage;
  }

  List<String> _resolveFiredRules() {
    if (widget.firedRules != null && widget.firedRules!.isNotEmpty) {
      return widget.firedRules!;
    }
    final recommendationRule = _recommendationRule();
    return [
      'R0-A',
      _resolveTriggeredRule(),
      ?recommendationRule,
    ];
  }

  void _onSaveResult() {
    final now = DateTime.now();
    _saveBloc.add(
      SaveScanRequested(
        userId: context.currentUserId,
        record: ScanRecord(
          id: now.microsecondsSinceEpoch.toString(),
          fruitName: widget.fruitName,
          finalStatus: _finalStatus,
          freshPercentage: widget.freshPercentage,
          rottenPercentage: widget.rottenPercentage,
          reason: widget.reason,
          firedRules: _resolveFiredRules(),
          dominantColor: _resolveDominantColor(),
          darkSpotRatio: _resolveDarkSpotRatio(),
          svmClass: _resolveSvmClass(),
          svmConfidence: _resolveSvmConfidence(),
          rfClass: _resolveRfClass(),
          rfConfidence: _resolveRfConfidence(),
          imagePath: widget.imagePath,
          scannedAt: now,
        ),
      ),
    );
  }

  void _onSaveStateChanged(BuildContext context, SaveScanState state) {
    final messenger = ScaffoldMessenger.of(context);
    if (state is SaveScanSuccess) {
      context.read<HistoryBloc>().add(
        HistoryRequested(context.currentUserId, silent: true),
      );
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Hasil scan Buah ${widget.fruitName} berhasil disimpan ke riwayat.',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
          ),
          backgroundColor: AppColors.primaryGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else if (state is SaveScanFailure) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            state.message,
            style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
          ),
          backgroundColor: AppColors.rottenRed,
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'Coba lagi',
            textColor: Colors.white,
            onPressed: _onSaveResult,
          ),
        ),
      );
    }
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
          finalStatus: _finalStatus,
          triggeredRules: _resolveFiredRules(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final finalStatus = _finalStatus;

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
                  triggeredRule: _resolveTriggeredRule(),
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
                BlocConsumer<SaveScanBloc, SaveScanState>(
                  bloc: _saveBloc,
                  listener: _onSaveStateChanged,
                  builder: (context, saveState) => ScanSecondaryActions(
                    isSaved:
                        widget.savedRecord != null ||
                        saveState is SaveScanSuccess,
                    isSaving: saveState is SaveScanInProgress,
                    onSave: _onSaveResult,
                    onRescan: _onRescan,
                  ),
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
