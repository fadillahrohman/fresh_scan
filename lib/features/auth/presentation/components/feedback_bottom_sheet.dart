import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';

/// Called with the condition (`Segar`/`Busuk`) and fruit (`Apel`, `Jeruk`,
/// `Pisang` or null) the user picked.
typedef FeedbackSubmit = void Function(String status, String? fruit);

class FeedbackBottomSheet extends StatefulWidget {
  /// Fruit the app detected; pre-selected in the "Jenis buah" row.
  final String fruitName;

  /// Condition the app gave (`Segar`/`Busuk`), or null when it was neither.
  final String? initialStatus;
  final FeedbackSubmit onSubmit;
  final String submitLabel;

  /// Extra line above the button, e.g. that the scan will be saved first.
  final String? note;

  const FeedbackBottomSheet({
    super.key,
    required this.fruitName,
    required this.initialStatus,
    required this.onSubmit,
    this.submitLabel = 'Kirim Koreksi',
    this.note,
  });

  static Future<void> show(
    BuildContext context, {
    required String fruitName,
    required String? initialStatus,
    required FeedbackSubmit onSubmit,
    String submitLabel = 'Kirim Koreksi',
    String? note,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      // Lets the sheet grow past half the screen; the content scrolls on
      // short phones.
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        side: BorderSide(color: Color(0xFF1A1A1A), width: 1.5),
      ),
      builder: (_) => FeedbackBottomSheet(
        fruitName: fruitName,
        initialStatus: initialStatus,
        onSubmit: onSubmit,
        submitLabel: submitLabel,
        note: note,
      ),
    );
  }

  @override
  State<FeedbackBottomSheet> createState() => _FeedbackBottomSheetState();
}

class _FeedbackBottomSheetState extends State<FeedbackBottomSheet> {
  static const _fruits = ['Apel', 'Jeruk', 'Pisang'];
  static const _statuses = ['Segar', 'Busuk'];

  late final String? _initialFruit;
  String? _selectedFruit;
  String? _selectedStatus;

  @override
  void initState() {
    super.initState();
    final detected = widget.fruitName.toLowerCase();
    _initialFruit = _fruits
        .where((fruit) => detected.contains(fruit.toLowerCase()))
        .firstOrNull;
    _selectedFruit = _initialFruit;
    _selectedStatus = widget.initialStatus;
  }

  /// A report only makes sense once something differs from the app's answer.
  bool get _canSubmit =>
      _selectedStatus != null &&
      (_selectedStatus != widget.initialStatus ||
          _selectedFruit != _initialFruit);

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF1A1A1A),
        ),
      ),
    );
  }

  Widget _choiceRow(
    List<String> options,
    String? selected,
    ValueChanged<String> onTap,
  ) {
    return Row(
      children: options.map((option) {
        final isSelected = selected == option;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: option == options.last ? 0 : 8),
            child: GestureDetector(
              onTap: () => onTap(option),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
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
                  option,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? Colors.white : const Color(0xFF1A1A1A),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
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
            const SizedBox(height: 18),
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
                final isSelected = _selectedStatus == status;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: status == options.last ? 0 : 8,
                    ),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedStatus = status),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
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
            if (widget.note != null) ...[
              const SizedBox(height: 14),
              Text(
                widget.note!,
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
                  Navigator.of(context).pop();
                  widget.onSubmit(_selectedStatus);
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
                  widget.submitLabel,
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
  }
}
