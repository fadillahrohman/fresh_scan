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

class RecommendationPage extends StatefulWidget {
  final String fruitName;
  final String finalStatus;
  final String? recommendation;
  final List<String> triggeredRules;
  final String? reasoningNote;

  /// From `/api/fruits` data in the scan result; the built-in guide is used
  /// when null.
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

  Future<void> _submitFeedback(String status) async {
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

  void _backToHome() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  bool get _isFreshStatus =>
      widget.finalStatus.toLowerCase() == 'segar';

  bool get _isRottenStatus =>
      widget.finalStatus.toLowerCase() == 'busuk';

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
    if (traits != null && traits.isNotEmpty && tips != null && tips.isNotEmpty) {
      return (freshTraits: traits, storageTips: tips);
    }
    final normalized = widget.fruitName.toLowerCase();
    if (normalized.contains('pisang') || normalized.contains('banana')) {
      return (
        freshTraits:
            'Kulit kuning cerah merata tanpa bercak hitam luas, tangkai masih kokoh kehijauan, dan daging buah padat.',
        storageTips:
            'Simpan di suhu ruang yang sejuk dengan cara digantung agar tidak memar, serta jauhkan dari paparan sinar matahari langsung.',
      );
    }
    if (normalized.contains('jeruk') || normalized.contains('orange')) {
      return (
        freshTraits:
            'Kulit berwarna oranye cerah dengan pori-pori halus mengilap, terasa berat untuk ukurannya, dan tidak lembek saat ditekan.',
        storageTips:
            'Simpan di rak pendingin kulkas dalam wadah berlubang atau jaring terbuka agar sirkulasi udara tetap terjaga.',
      );
    }
    return (
      freshTraits:
          'Kulit merah atau hijau cerah mengilap, tekstur keras dan renyah saat ditekan ringan, serta bebas memar atau lubang.',
      storageTips:
          'Simpan di laci penyimpanan kulkas pada suhu 1–4°C dan pisahkan dari sayuran hijau agar tidak cepat layu.',
    );
  }

  Color _resolveStatusBadgeColor() {
    if (_isRottenStatus) return AppColors.rottenRed;
    if (!_isFreshStatus) return AppColors.warningAmber;
    return AppColors.primaryGreen;
  }

  void _showFeedbackBottomSheet() {
    String selectedStatus = _isFreshStatus ? 'Kurang segar' : 'Segar';
    final options = ['Segar', 'Kurang segar', 'Busuk'];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        side: BorderSide(color: Color(0xFF1A1A1A), width: 1.5),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD0D0D0),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Laporkan Hasil Keliru',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pilih kondisi Buah ${widget.fruitName} yang sebenarnya menurutmu:',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: options.map((status) {
                        final isSelected = selectedStatus == status;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: status == options.last ? 0 : 8,
                            ),
                            child: GestureDetector(
                              onTap: () =>
                                  setModalState(() => selectedStatus = status),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primaryGreen
                                      : const Color(0xFFFAFAFA),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: const Color(0xFF1A1A1A),
                                    width: 1.5,
                                  ),
                                ),
                                child: Text(
                                  status,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: isSelected
                                        ? Colors.white
                                        : const Color(0xFF1A1A1A),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    if (_scanId == null) ...[
                      const SizedBox(height: 14),
                      Text(
                        'Hasil scan ini akan disimpan ke riwayat supaya '
                        'koreksimu bisa dikirim.',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                          _submitFeedback(selectedStatus);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.yellowBanana,
                          foregroundColor: const Color(0xFF1A1A1A),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: const BorderSide(
                              color: Color(0xFF1A1A1A),
                              width: 1.5,
                            ),
                          ),
                        ),
                        child: Text(
                          _scanId == null
                              ? 'Simpan & Kirim Koreksi'
                              : 'Kirim Koreksi',
                          style: GoogleFonts.poppins(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF1A1A1A),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final guide = _resolveFruitGuide();

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: Stack(
        children: [
          // Shape dekoratif pojok kanan atas
          Positioned(
            top: 0,
            right: 0,
            child: Image.asset(
              AppAssets.greenWaveShape2,
              width: 145,
              fit: BoxFit.contain,
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Top Bar Kustom (Back & Home)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildNavCircleButton(
                        icon: Icons.arrow_back_rounded,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      Text(
                        'Rekomendasi',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF1A1A1A),
                        ),
                      ),
                      _buildNavCircleButton(
                        icon: Icons.home_rounded,
                        onTap: _backToHome,
                      ),
                    ],
                  ),
                ),

                // Konten Utama
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Kartu Hero Status Akhir & Saran Penanganan Utama
                        _buildMainRecommendationCard(),

                        const SizedBox(height: 16),

                        // 2. Kartu Ciri Buah Segar
                        _buildInfoSectionCard(
                          iconWidget: Image.asset(
                            AppAssets.icInformation,
                            width: 22,
                            height: 22,
                            fit: BoxFit.contain,
                          ),
                          title: 'Ciri ${widget.fruitName} Segar',
                          content: guide.freshTraits,
                        ),

                        const SizedBox(height: 14),

                        // 3. Kartu Tips Penyimpanan
                        _buildInfoSectionCard(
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

                        const SizedBox(height: 22),

                        // 4. Tombol Utama Kembali ke Beranda
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton.icon(
                            onPressed: _backToHome,
                            icon: const Icon(
                              Icons.home_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                            label: Text(
                              'Kembali ke Beranda',
                              style: GoogleFonts.poppins(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryGreen,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: const BorderSide(
                                  color: Color(0xFF1A1A1A),
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // 5. Tombol Umpan Balik / Laporkan Hasil Keliru (F-6)
                        if (_canSendFeedback)
                          BlocConsumer<FeedbackBloc, FeedbackState>(
                            bloc: _feedbackBloc,
                            listener: _onFeedbackStateChanged,
                            builder: (context, feedbackState) =>
                                _buildFeedbackButton(feedbackState),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackButton(FeedbackState feedbackState) {
    final sent = feedbackState is FeedbackSent;
    final busy = _isSavingScan || feedbackState is FeedbackSending;
    final color = sent ? AppColors.primaryGreen : const Color(0xFF1A1A1A);

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton.icon(
        onPressed: sent || busy ? null : _showFeedbackBottomSheet,
        icon: busy
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFF1A1A1A),
                ),
              )
            : Icon(
                sent ? Icons.check_circle_rounded : Icons.flag_outlined,
                size: 19,
                color: color,
              ),
        label: Text(
          sent
              ? 'Koreksi Terkirim'
              : busy
              ? 'Mengirim…'
              : 'Laporkan Hasil Keliru',
          style: GoogleFonts.poppins(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: const BorderSide(color: Color(0xFF1A1A1A), width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _buildNavCircleButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(
            color: const Color(0xFF1A1A1A),
            width: 1.5,
          ),
        ),
        child: Icon(
          icon,
          size: 21,
          color: const Color(0xFF1A1A1A),
        ),
      ),
    );
  }

  Widget _buildMainRecommendationCard() {
    final badgeColor = _resolveStatusBadgeColor();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFF1A1A1A),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Ilustrasi karakter buah sesuai hasil scan
              Container(
                width: 74,
                height: 74,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFD6F5E3),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFF1A1A1A),
                    width: 1.5,
                  ),
                ),
                child: Image.asset(
                  _resolveFruitIllustration(),
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Buah ${widget.fruitName}',
                      style: GoogleFonts.poppins(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      decoration: ShapeDecoration(
                        color: badgeColor,
                        shape: const StadiumBorder(
                          side: BorderSide(
                            color: Color(0xFF1A1A1A),
                            width: 1.3,
                          ),
                        ),
                      ),
                      child: Text(
                        widget.finalStatus.toUpperCase(),
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Kotak Saran Tindakan Utama (Yellow Banana Accent)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFDF7C3),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFF1A1A1A),
                width: 1.4,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.lightbulb_rounded,
                      size: 20,
                      color: Color(0xFF1A1A1A),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Saran Tindakan',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF1A1A1A),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _resolveRecommendationText(),
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    height: 1.45,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1A1A1A),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Daftar kode aturan Forward Chaining yang terpicu
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: widget.triggeredRules.map((rule) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: const ShapeDecoration(
                  color: AppColors.warningAmber,
                  shape: StadiumBorder(),
                ),
                child: Text(
                  'Aturan terpicu $rule',
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSectionCard({
    required Widget iconWidget,
    required String title,
    required String content,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF1A1A1A),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              iconWidget,
              const SizedBox(width: 10),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 32),
            child: Text(
              content,
              style: GoogleFonts.poppins(
                fontSize: 13,
                height: 1.5,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}