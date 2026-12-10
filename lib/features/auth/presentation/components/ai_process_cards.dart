import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';

class ScanPipelineStepper extends StatelessWidget {
  final int activeStep; // 0 = CV + SVM, 1 = Random Forest, 2 = Forward Chaining

  const ScanPipelineStepper({super.key, required this.activeStep});

  @override
  Widget build(BuildContext context) {
    const steps = [
      (
        title: 'Visi Komputer • Ekstraksi HSV/GLCM & SVM',
        subtitle: 'Mendeteksi jenis buah & prediksi awal...',
      ),
      (
        title: 'Kecerdasan Buatan • Random Forest',
        subtitle: 'Menguji vektor fitur untuk prediksi pembanding...',
      ),
      (
        title: 'Sistem Pakar • Forward Chaining',
        subtitle: 'Mencocokkan konsensus & aturan R0–R8...',
      ),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1A1A1A), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(steps.length, (index) {
          final step = steps[index];
          final isDone = index < activeStep;
          final isCurrent = index == activeStep;

          return Padding(
            padding: EdgeInsets.only(
              bottom: index == steps.length - 1 ? 0 : 12,
            ),
            child: Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: isDone
                        ? const Color(0xFF00BF63)
                        : (isCurrent
                              ? const Color(0xFFF8E314)
                              : const Color(0xFFF0F0F0)),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF1A1A1A),
                      width: 1.3,
                    ),
                  ),
                  child: isDone
                      ? const Icon(
                          Icons.check_rounded,
                          size: 15,
                          color: Colors.white,
                        )
                      : (isCurrent
                            ? const Padding(
                                padding: EdgeInsets.all(5),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFF1A1A1A),
                                ),
                              )
                            : Center(
                                child: Text(
                                  '${index + 1}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF6B7265),
                                  ),
                                ),
                              )),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step.title,
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: isCurrent
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: isDone || isCurrent
                              ? const Color(0xFF1A1A1A)
                              : const Color(0xFF8A8A8A),
                        ),
                      ),
                      if (isCurrent)
                        Text(
                          step.subtitle,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF6B7265),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class AiInferenceDetailCard extends StatefulWidget {
  final String dominantColor;
  final double darkSpotRatio;
  final String svmClass;
  final int svmConfidence;
  final String rfClass;
  final int rfConfidence;
  final List<String> firedRules;
  final String finalStatus;

  const AiInferenceDetailCard({
    super.key,
    this.dominantColor = 'Merah Cerah',
    this.darkSpotRatio = 3.2,
    this.svmClass = 'Segar',
    this.svmConfidence = 94,
    this.rfClass = 'Segar',
    this.rfConfidence = 96,
    this.firedRules = const ['R0-A', 'R2', 'R6'],
    this.finalStatus = 'Segar',
  });

  @override
  State<AiInferenceDetailCard> createState() => _AiInferenceDetailCardState();
}

class _AiInferenceDetailCardState extends State<AiInferenceDetailCard> {
  bool _isExpanded = false;

  bool get _isConsensus =>
      widget.svmClass.toLowerCase() == widget.rfClass.toLowerCase();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1A1A1A), width: 1.5),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 16, 14),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD6F5E3),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0xFF1A1A1A),
                        width: 1.2,
                      ),
                    ),
                    child: const Icon(
                      Icons.account_tree_rounded,
                      size: 16,
                      color: Color(0xFF00BF63),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Proses SVM, Random Forest & Rules',
                      style: GoogleFonts.poppins(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1A1A1A),
                      ),
                    ),
                  ),
                  Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: const Color(0xFF1A1A1A),
                  ),
                ],
              ),
            ),
          ),

          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity, height: 0),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(color: Color(0xFFE5E5E5), height: 1),
                  const SizedBox(height: 14),

                  _buildStageHeader(
                    badge: 'Visi Komputer',
                    badgeColor: const Color(0xFFD6F5E3),
                    title: '1. Ekstraksi Fitur & Klasifikasi SVM',
                  ),
                  const SizedBox(height: 8),
                  _buildInfoBox(
                    children: [
                      _buildKeyValueRow(
                        'Warna Dominan (HSV)',
                        widget.dominantColor,
                      ),
                      const SizedBox(height: 4),
                      _buildKeyValueRow(
                        'Rasio Bercak Gelap',
                        '${widget.darkSpotRatio.toStringAsFixed(1)}% (${widget.darkSpotRatio < 10 ? "Rendah" : "Tinggi"})',
                      ),
                      const SizedBox(height: 4),
                      _buildKeyValueRow(
                        'Prediksi SVM (RBF)',
                        '${widget.svmClass} (${widget.svmConfidence}%)',
                        highlight: true,
                        status: widget.svmClass,
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  _buildStageHeader(
                    badge: 'Kecerdasan Buatan',
                    badgeColor: const Color(0xFFFDF7C3),
                    title: '2. Klasifikasi Pembanding Random Forest',
                  ),
                  const SizedBox(height: 8),
                  _buildInfoBox(
                    children: [
                      _buildKeyValueRow(
                        'Prediksi Random Forest',
                        '${widget.rfClass} (${widget.rfConfidence}%)',
                        highlight: true,
                        status: widget.rfClass,
                      ),
                      const SizedBox(height: 4),
                      _buildKeyValueRow(
                        'Konsensus Model',
                        _isConsensus
                            ? 'Sepakat (SVM == RF)'
                            : 'Berbeda (Tidak Pasti)',
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  _buildStageHeader(
                    badge: 'Sistem Pakar',
                    badgeColor: const Color(0xFFE8EEFF),
                    title: '3. Penalaran Forward Chaining',
                  ),
                  const SizedBox(height: 8),
                  _buildInfoBox(
                    children: [
                      Text(
                        'IF SVM = ${widget.svmClass} AND RF = ${widget.rfClass} AND Bercak = ${widget.darkSpotRatio < 10 ? "Rendah" : "Tinggi"}',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF4A4A4A),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            'THEN Status = ',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF1A1A1A),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 2,
                            ),
                            decoration: ShapeDecoration(
                              color: _statusColor(widget.finalStatus),
                              shape: const StadiumBorder(),
                            ),
                            child: Text(
                              widget.finalStatus,
                              style: GoogleFonts.poppins(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: _isUncertain(widget.finalStatus)
                                    ? AppColors.warningText
                                    : Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: widget.firedRules.map((code) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5A623),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              code,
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
                ],
              ),
            ),
            crossFadeState: _isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 240),
          ),
        ],
      ),
    );
  }

  Widget _buildStageHeader({
    required String badge,
    required Color badgeColor,
    required String title,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: ShapeDecoration(
            color: badgeColor,
            shape: const StadiumBorder(
              side: BorderSide(color: Color(0xFF1A1A1A), width: 1),
            ),
          ),
          child: Text(
            badge,
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1A1A1A),
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1A1A1A),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoBox({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0E0E0), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  // Segar is green and Busuk red, as in the condition bars; anything else
  // (Tidak pasti, Tidak dapat ditentukan) is amber.
  static bool _isUncertain(String status) {
    final s = status.toLowerCase();
    return s != 'segar' && s != 'busuk';
  }

  static Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'segar':
        return AppColors.primaryGreen;
      case 'busuk':
        return AppColors.rottenRed;
      default:
        return AppColors.warningAmber;
    }
  }

  static Color _statusTextColor(String status) =>
      _isUncertain(status) ? AppColors.warningText : _statusColor(status);

  Widget _buildKeyValueRow(
    String label,
    String value, {
    bool highlight = false,
    String? status,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF6B7265),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: highlight ? FontWeight.w700 : FontWeight.w600,
            color: !highlight
                ? const Color(0xFF1A1A1A)
                : (status == null
                      ? AppColors.primaryGreen
                      : _statusTextColor(status)),
          ),
        ),
      ],
    );
  }
}
