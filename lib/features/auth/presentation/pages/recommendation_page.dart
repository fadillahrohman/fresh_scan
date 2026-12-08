import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/freshness_label.dart';
import '../../../../injection_container.dart';
import '../../../scan/presentation/bloc/feedback_bloc.dart';
import '../../../scan/presentation/bloc/feedback_event.dart';
import '../../../scan/presentation/bloc/feedback_state.dart';
import '../utils/current_user_id.dart';
import '../../../auth/presentation/components/feedback_bottom_sheet.dart';
import '../../../auth/presentation/components/fruit_guide_card.dart';
import '../../../auth/presentation/components/recommendation_action_buttons.dart';
import '../../../auth/presentation/components/recommendation_header.dart';
import '../../../auth/presentation/components/recommendation_hero_card.dart';
import 'home_page.dart';

class RecommendationPage extends StatefulWidget {
  final String fruitName;
  final String finalStatus;
  final String? recommendation;
  final List<String> triggeredRules;
  final String? reasoningNote;

  /// Fruit guide from the backend; the built-in guide is used when null.
  final String? freshTraits;
  final String? storageTips;

  /// Server id of the saved scan, needed to send a correction.
  final String? scanId;

  /// Saves the scan when the user reports a wrong result before pressing
  /// "Simpan". Returns the new scan id, or null if saving failed.
  final Future<String?> Function()? ensureSaved;

  const RecommendationPage({
    super.key,
    this.fruitName = 'Apel',
    this.finalStatus = 'Segar',
    this.recommendation,
    this.triggeredRules = const ['R2', 'R6'],
    this.reasoningNote,
    this.freshTraits,
    this.storageTips,
    this.scanId,
    this.ensureSaved,
  });

  @override
  State<RecommendationPage> createState() => _RecommendationPageState();
}

class _RecommendationPageState extends State<RecommendationPage> {
  final FeedbackBloc _feedbackBloc = sl<FeedbackBloc>();
  late String? _scanId = widget.scanId;

  /// True while the scan is being saved before sending a correction.
  bool _isSavingScan = false;

  @override
  void dispose() {
    _feedbackBloc.close();
    super.dispose();
  }

  bool get _canSendFeedback => _scanId != null || widget.ensureSaved != null;

  bool get _isFreshStatus => widget.finalStatus.toLowerCase() == 'segar';

  bool get _isRottenStatus => widget.finalStatus.toLowerCase() == 'busuk';

  void _backToHome() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const HomePage()),
      (route) => false,
    );
  }

  String _resolveFruitIllustration() {
    final normalized = widget.fruitName.toLowerCase();
    if (normalized.contains('pisang') || normalized.contains('banana')) {
      return _isFreshStatus
          ? AppAssets.labelBananaFresh
          : AppAssets.labelBananaUnFresh;
    }
    if (normalized.contains('jeruk') || normalized.contains('orange')) {
      return _isFreshStatus
          ? AppAssets.labelOrangeFresh
          : AppAssets.labelOrangeUnFresh;
    }
    return _isFreshStatus
        ? AppAssets.labelAppleFresh
        : AppAssets.labelAppleUnFresh;
  }

  String _resolveRecommendationText() {
    if (widget.recommendation != null &&
        widget.recommendation!.trim().isNotEmpty) {
      return widget.recommendation!;
    }
    if (_isRottenStatus) {
      return 'Tidak layak dikonsumsi; segera buang atau pisahkan agar tidak memengaruhi buah lain.';
    }
    if (!_isFreshStatus) {
      final isBanana = widget.fruitName.toLowerCase().contains('pisang');
      return isBanana
          ? 'Segera diolah menjadi smoothie, bolu pisang, atau camilan hangat sebelum terlalu matang.'
          : 'Segera dikonsumsi dalam 1–2 hari ke depan atau diolah menjadi jus dan selai.';
    }
    return 'Layak dikonsumsi langsung; simpan di tempat sejuk dan kering agar kesegarannya bertahan lebih lama.';
  }

  ({String freshTraits, String storageTips}) _resolveFruitGuide() {
    final traits = widget.freshTraits;
    final tips = widget.storageTips;
    if (traits != null &&
        traits.isNotEmpty &&
        tips != null &&
        tips.isNotEmpty) {
      return (freshTraits: traits, storageTips: tips);
    }
    final normalized = widget.fruitName.toLowerCase();
    if (normalized.contains('pisang') || normalized.contains('banana')) {
      return (
        freshTraits: 'Kulit kuning cerah merata tanpa bercak hitam luas, tangkai masih kokoh kehijauan, dan daging buah padat.',
        storageTips: 'Simpan di suhu ruang yang sejuk dengan cara digantung agar tidak memar, serta jauhkan dari paparan sinar matahari langsung.',
      );
    }
    if (normalized.contains('jeruk') || normalized.contains('orange')) {
      return (
        freshTraits: 'Kulit berwarna oranye cerah dengan pori-pori halus mengilap, terasa berat untuk ukurannya, dan tidak lembek saat ditekan.',
        storageTips: 'Simpan di rak pendingin kulkas dalam wadah berlubang atau jaring terbuka agar sirkulasi udara tetap terjaga.',
      );
    }
    return (
      freshTraits: 'Kulit merah atau hijau cerah mengilap, tekstur keras dan renyah saat ditekan ringan, serta bebas memar atau lubang.',
      storageTips: 'Simpan di laci penyimpanan kulkas pada suhu 1–4°C dan pisahkan dari sayuran hijau agar tidak cepat layu.',
    );
  }

  Color _resolveStatusBadgeColor() {
    if (_isRottenStatus) return AppColors.rottenRed;
    if (!_isFreshStatus) return AppColors.warningAmber;
    return AppColors.primaryGreen;
  }

  Color _resolveIllustrationTint() {
    if (_isRottenStatus) return const Color(0xFFFADBD8);
    if (!_isFreshStatus) return const Color(0xFFFFF3D6);
    return const Color(0xFFD6F5E3);
  }

  void _openFeedbackSheet() {
    FeedbackBottomSheet.show(
      context,
      fruitName: widget.fruitName,
      initialStatus: _isFreshStatus
          ? 'Segar'
          : (_isRottenStatus ? 'Busuk' : null),
      submitLabel: _scanId == null ? 'Simpan & Kirim Koreksi' : 'Kirim Koreksi',
      note: _scanId == null
          ? 'Hasil scan ini akan disimpan ke riwayat supaya koreksimu bisa '
                'dikirim.'
          : null,
      onSubmit: _submitFeedback,
    );
  }

  Future<void> _submitFeedback(String status, String? fruit) async {
    final userId = context.currentUserId;
    var scanId = _scanId;
    if (scanId == null) {
      setState(() => _isSavingScan = true);
      scanId = await widget.ensureSaved?.call();
      if (!mounted) return;
      setState(() => _isSavingScan = false);
      // A failed save already shows its own message with "Coba lagi".
      if (scanId == null) return;
      _scanId = scanId;
    }
    _feedbackBloc.add(
      FeedbackSubmitted(
        userId: userId,
        scanId: scanId,
        correctStatus: FreshnessLabel.classForStatus(status),
        correctFruit: fruit?.toLowerCase(),
      ),
    );
  }

  void _onFeedbackStateChanged(BuildContext context, FeedbackState state) {
    if (state is! FeedbackSent && state is! FeedbackFailure) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          state is FeedbackFailure
              ? state.message
              : 'Terima kasih! Koreksimu sudah dikirim.',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
        ),
        backgroundColor: state is FeedbackFailure
            ? AppColors.rottenRed
            : AppColors.primaryGreen,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final guide = _resolveFruitGuide();

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: SafeArea(
        child: Column(
          children: [
            RecommendationHeader(onBack: () => Navigator.of(context).pop()),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 10, 22, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RecommendationHeroCard(
                      fruitName: widget.fruitName,
                      finalStatus: widget.finalStatus,
                      fruitIllustrationAsset: _resolveFruitIllustration(),
                      illustrationTint: _resolveIllustrationTint(),
                      statusBadgeColor: _resolveStatusBadgeColor(),
                      recommendationText: _resolveRecommendationText(),
                      triggeredRules: widget.triggeredRules,
                    ),
                    const SizedBox(height: 16),
                    FruitGuideCard(
                      iconWidget: Image.asset(
                        AppAssets.icInformation,
                        width: 24,
                        height: 24,
                        fit: BoxFit.contain,
                      ),
                      title: 'Ciri ${widget.fruitName} Segar',
                      content: guide.freshTraits,
                    ),
                    const SizedBox(height: 14),
                    FruitGuideCard(
                      iconWidget: Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                          color: AppColors.primaryGreen,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.kitchen_rounded,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                      title: 'Tips Penyimpanan',
                      content: guide.storageTips,
                    ),
                    const SizedBox(height: 24),
                    BlocConsumer<FeedbackBloc, FeedbackState>(
                      bloc: _feedbackBloc,
                      listener: _onFeedbackStateChanged,
                      builder: (context, feedbackState) =>
                          RecommendationActionButtons(
                            feedbackSubmitted: feedbackState is FeedbackSent,
                            feedbackSending:
                                _isSavingScan ||
                                feedbackState is FeedbackSending,
                            showFeedback: _canSendFeedback,
                            onBackToHome: _backToHome,
                            onReportFeedback: _openFeedbackSheet,
                          ),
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
