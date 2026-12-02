import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';

class ScanSecondaryActions extends StatelessWidget {
  final bool isSaved;
  final bool isSaving;
  final VoidCallback onSave;
  final VoidCallback onRescan;

  const ScanSecondaryActions({
    super.key,
    required this.isSaved,
    this.isSaving = false,
    required this.onSave,
    required this.onRescan,
  });

  Widget _saveIcon() {
    if (isSaving) {
      return const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
      );
    }
    return Icon(
      isSaved ? Icons.bookmark_added_rounded : Icons.bookmark_rounded,
      size: 24,
      color: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _PillActionButton(
            label: isSaving ? 'Menyimpan…' : (isSaved ? 'Tersimpan' : 'Simpan'),
            onPressed: isSaving || isSaved ? null : onSave,
            icon: _saveIcon(),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _PillActionButton(
            label: 'Scan Ulang',
            onPressed: onRescan,
            icon: Container(
              width: 20,
              height: 20,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.sync_rounded,
                size: 14,
                color: AppColors.primaryGreen,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PillActionButton extends StatelessWidget {
  final String label;
  final Widget icon;
  final VoidCallback? onPressed;

  const _PillActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: icon,
        label: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryGreen,
          foregroundColor: Colors.white,
          // Saving / saved: keep the green look but without the tap ripple.
          disabledBackgroundColor: AppColors.primaryGreen.withValues(
            alpha: 0.75,
          ),
          disabledForegroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFF1A1A1A), width: 1.5),
          ),
        ),
      ),
    );
  }
}

class ScanPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const ScanPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFF1A1A1A), width: 1.5),
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
