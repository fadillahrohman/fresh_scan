import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/components/state_views.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/services/app_sound_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/freshness_label.dart';
import '../../../../injection_container.dart';
import '../../../scan/domain/entities/fired_rule.dart';
import '../../../scan/domain/entities/scan_record.dart';
import '../../../scan/domain/entities/scan_result.dart';
import '../../../scan/presentation/bloc/history_bloc.dart';
import '../../../scan/presentation/bloc/history_event.dart';
import '../../../scan/presentation/bloc/save_scan_bloc.dart';
import '../../../scan/presentation/bloc/save_scan_event.dart';
import '../../../scan/presentation/bloc/save_scan_state.dart';
import '../../../scan/presentation/bloc/scan_bloc.dart';
import '../../../scan/presentation/bloc/scan_event.dart';
import '../../../scan/presentation/bloc/scan_state.dart';
import '../../../scan/presentation/components/retake_notice_card.dart';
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
  /// Photo just taken or picked; it is sent to `POST /api/classify`.
  final String? imagePath;

  /// Set when the page is opened from history: the result is shown at once
  /// and is already saved.
  final ScanRecord? savedRecord;

  const ScanResultPage({super.key, required String this.imagePath})
    : savedRecord = null;

  const ScanResultPage.fromRecord(ScanRecord this.savedRecord, {super.key})
    : imagePath = null;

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

  final ScanBloc _scanBloc = sl<ScanBloc>();
  final SaveScanBloc _saveBloc = sl<SaveScanBloc>();

  /// What is on screen; null while scanning or after a failed scan.
  _ResultView? _view;
  String? _error;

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

    final record = widget.savedRecord;
    if (record != null) {
      _showRecord(record);
    } else {
      _runScan();
    }
  }

  void _showRecord(ScanRecord record) {
    _view = _ResultView.fromRecord(record);
    _scanLineController.stop();
    _isScanning = false;
    _bounceController.value = 1;
    _revealController.value = _view!.requiresRetake ? 0 : 1;
    _metricsController.value = 1;
  }

  @override
  void dispose() {
    _scanLineController.dispose();
    _bounceController.dispose();
    _revealController.dispose();
    _metricsController.dispose();
    _scanBloc.close();
    _saveBloc.close();
    super.dispose();
  }

  Future<void> _playBubblePop() async {
    await AppSoundService.instance.play(AppAssets.bubblePop);
  }

  /// Sends the photo to the backend while the pipeline steps play, then
  /// reveals the result (or the error card).
  Future<void> _runScan() async {
    setState(() {
      _error = null;
      _isScanning = true;
      _scanStep = 0;
    });
    if (!_scanLineController.isAnimating) {
      _scanLineController.repeat(reverse: true);
    }

    final outcome = _scanBloc.stream.firstWhere(
      (s) => s is ScanSuccess || s is ScanFailure,
      orElse: () => const ScanFailure('Scan dibatalkan.'),
    );
    _scanBloc.add(ScanRequested(widget.imagePath!));

    // Stage 1: Random Forest, stage 2: forward chaining. The last stage
    // stays active until the server answers.
    for (var step = 1; step <= 2; step++) {
      await Future.delayed(const Duration(milliseconds: 450));
      if (!mounted) return;
      setState(() => _scanStep = step);
    }

    final state = await outcome;
    if (!mounted) return;
    _scanLineController.stop();

    if (state is ScanFailure) {
      setState(() {
        _isScanning = false;
        _error = state.message;
      });
      return;
    }

    final view = _ResultView.fromResult(
      (state as ScanSuccess).result,
      localPhoto: widget.imagePath,
    );
    setState(() {
      _isScanning = false;
      _view = view;
    });
    _playBubblePop();

    await _bounceController.forward();
    if (!mounted) return;

    // No "Scan Berhasil!" badge or fruit label when a new photo is needed.
    if (!view.requiresRetake) _revealController.forward();
    _metricsController.forward();
  }

  /// Server id of the saved scan, if it has been saved.
  String? get _savedId {
    final saveState = _saveBloc.state;
    if (saveState is SaveScanSuccess) return saveState.record.id;
    return widget.savedRecord?.id;
  }

  void _onSaveResult() {
    final token = _view?.scanToken;
    if (token == null) return;
    _saveBloc.add(
      SaveScanRequested(userId: context.currentUserId, scanToken: token),
    );
  }

  /// Saves the scan if needed (for sending a correction) and returns its id.
  Future<String?> _ensureSaved() async {
    final saved = _savedId;
    if (saved != null) return saved;
    final outcome = _saveBloc.stream.firstWhere(
      (s) => s is SaveScanSuccess || s is SaveScanFailure,
      orElse: () => const SaveScanFailure('Gagal menyimpan.'),
    );
    _onSaveResult();
    final state = await outcome;
    return state is SaveScanSuccess ? state.record.id : null;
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
            'Hasil scan Buah ${_view?.fruitName ?? ''} berhasil disimpan '
            'ke riwayat.',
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

  void _onSeeRecommendation(_ResultView view) {
    final alreadySaved = widget.savedRecord != null;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RecommendationPage(
          fruitName: view.fruitName,
          finalStatus: view.finalStatus,
          recommendation: view.recommendation,
          triggeredRules: view.firedRules,
          freshTraits: view.freshTraits,
          storageTips: view.storageTips,
          scanId: _savedId,
          ensureSaved: alreadySaved ? null : _ensureSaved,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final view = _view;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 28),
          child: Column(
            children: [
              ScanHeroCard(
                imagePath: view?.photo ?? widget.imagePath,
                fallbackImageUrl: ScanFruitResolver.defaultNetworkImage(
                  view?.fruitName ?? '',
                ),
                fruitName: view?.fruitName ?? '',
                fruitLabelAsset: ScanFruitResolver.labelAsset(
                  view?.fruitName ?? '',
                  isFresh: view?.isFresh ?? true,
                ),
                isScanning: _isScanning,
                cardScale: _isScanning || view == null
                    ? const AlwaysStoppedAnimation(0.95)
                    : _bounceScale,
                badgeScale: _badgeScale,
                scanLineAnimation: _scanLineController,
              ),
              const SizedBox(height: 18),
              if (_isScanning)
                ScanPipelineStepper(activeStep: _scanStep)
              else if (view == null)
                ..._buildError()
              else if (view.requiresRetake)
                ..._buildRetake(view)
              else
                ..._buildResult(view),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildError() {
    return [
      StateMessageCard.error(
        title: 'Scan gagal',
        message: _error ?? 'Terjadi kesalahan.',
        onAction: _runScan,
      ),
      const SizedBox(height: 8),
      TextButton.icon(
        onPressed: _onRescan,
        icon: const Icon(Icons.camera_alt_outlined, color: Color(0xFF1A1A1A)),
        label: Text(
          'Ambil Foto Lain',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1A1A1A),
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildRetake(_ResultView view) {
    return [
      RetakeNoticeCard(
        status: view.finalStatus,
        message: view.recommendation,
        onRetake: _onRescan,
      ),
      const SizedBox(height: 14),
      ScanExplanationCard(reason: view.reason, triggeredRule: view.statusRule),
      // R0-C means the photo did not look like a fruit, so the model
      // outputs are meaningless.
      if (view.statusRule != 'R0-C') ...[
        const SizedBox(height: 14),
        _buildInferenceCard(view),
      ],
    ];
  }

  List<Widget> _buildResult(_ResultView view) {
    return [
      FruitConditionCard(
        freshPercentage: view.freshPercentage,
        rottenPercentage: view.rottenPercentage,
        progress: _metricsProgress,
      ),
      const SizedBox(height: 14),
      ScanExplanationCard(
        reason: view.reason.isNotEmpty
            ? view.reason
            : ScanFruitResolver.reasonText(view.fruitName),
        triggeredRule: view.statusRule,
      ),
      const SizedBox(height: 14),
      _buildInferenceCard(view),
      const SizedBox(height: 18),
      BlocConsumer<SaveScanBloc, SaveScanState>(
        bloc: _saveBloc,
        listener: _onSaveStateChanged,
        builder: (context, saveState) => ScanSecondaryActions(
          isSaved: widget.savedRecord != null || saveState is SaveScanSuccess,
          isSaving: saveState is SaveScanInProgress,
          onSave: _onSaveResult,
          onRescan: _onRescan,
        ),
      ),
      const SizedBox(height: 14),
      ScanPrimaryButton(
        label: 'Lihat Rekomendasi',
        onPressed: () => _onSeeRecommendation(view),
      ),
    ];
  }

  Widget _buildInferenceCard(_ResultView view) {
    return AiInferenceDetailCard(
      dominantColor: view.dominantColor,
      darkSpotRatio: view.darkSpotRatio,
      svmClass: view.svmClass,
      svmConfidence: view.svmConfidence,
      rfClass: view.rfClass,
      rfConfidence: view.rfConfidence,
      firedRules: view.firedRules,
      finalStatus: view.finalStatus,
    );
  }
}

/// The values the result page shows, from a new scan or a saved one.
class _ResultView {
  final String fruitName;
  final String finalStatus;
  final String recommendation;
  final bool requiresRetake;
  final int freshPercentage;
  final int rottenPercentage;

  /// Rule that decided the status, and its description.
  final String statusRule;
  final String reason;
  final List<String> firedRules;
  final String dominantColor;
  final double darkSpotRatio;
  final String svmClass;
  final int svmConfidence;
  final String rfClass;
  final int rfConfidence;
  final String? freshTraits;
  final String? storageTips;

  /// Local file of a new scan or the URL of a saved one.
  final String? photo;

  /// Set for a new scan; sent to `POST /api/history` by "Simpan".
  final String? scanToken;

  const _ResultView({
    required this.fruitName,
    required this.finalStatus,
    required this.recommendation,
    required this.requiresRetake,
    required this.freshPercentage,
    required this.rottenPercentage,
    required this.statusRule,
    required this.reason,
    required this.firedRules,
    required this.dominantColor,
    required this.darkSpotRatio,
    required this.svmClass,
    required this.svmConfidence,
    required this.rfClass,
    required this.rfConfidence,
    this.freshTraits,
    this.storageTips,
    this.photo,
    this.scanToken,
  });

  static const _retakeStatuses = {'tidak pasti', 'tidak dapat ditentukan'};

  bool get isFresh => finalStatus.toLowerCase() == 'segar';

  factory _ResultView.fromResult(ScanResult r, {String? localPhoto}) {
    final statusRule = r.statusRule;
    return _ResultView(
      fruitName: r.fruitName,
      finalStatus: r.finalStatus,
      recommendation: r.recommendation,
      requiresRetake: r.requiresRetake,
      freshPercentage: r.freshPercentage,
      rottenPercentage: r.rottenPercentage,
      statusRule: statusRule?.code ?? '-',
      reason: statusRule?.description ?? '',
      firedRules: [for (final rule in r.firedRules) rule.code],
      dominantColor: FreshnessLabel.capitalize(r.dominantColor),
      darkSpotRatio: r.darkSpotRatio,
      svmClass: FreshnessLabel.modelClass(r.svmClass),
      svmConfidence: r.svmConfidence,
      rfClass: FreshnessLabel.modelClass(r.rfClass),
      rfConfidence: r.rfConfidence,
      freshTraits: r.freshTraits,
      storageTips: r.storageTips,
      photo: localPhoto ?? r.imageUrl,
      scanToken: r.scanToken,
    );
  }

  factory _ResultView.fromRecord(ScanRecord r) {
    final statusRule = r.firedRules.lastWhere(
      FiredRule.statusRuleCodes.contains,
      orElse: () => '-',
    );
    return _ResultView(
      fruitName: r.fruitName,
      finalStatus: r.finalStatus,
      recommendation: r.recommendation ?? '',
      requiresRetake: _retakeStatuses.contains(r.finalStatus.toLowerCase()),
      freshPercentage: r.freshPercentage,
      rottenPercentage: r.rottenPercentage,
      statusRule: statusRule,
      reason: r.reason ?? '',
      firedRules: r.firedRules,
      dominantColor: FreshnessLabel.capitalize(r.dominantColor ?? '-'),
      darkSpotRatio: r.darkSpotRatio ?? 0,
      svmClass: FreshnessLabel.modelClass(r.svmClass ?? '-'),
      svmConfidence: r.svmConfidence ?? 0,
      rfClass: FreshnessLabel.modelClass(r.rfClass ?? '-'),
      rfConfidence: r.rfConfidence ?? 0,
      freshTraits: r.freshTraits,
      storageTips: r.storageTips,
      photo: r.imageUrl,
    );
  }
}
