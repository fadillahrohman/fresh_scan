import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/components/state_views.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../scan/domain/entities/scan_record.dart';
import '../../../scan/presentation/bloc/history_bloc.dart';
import '../../../scan/presentation/bloc/history_event.dart';
import '../../../scan/presentation/bloc/history_state.dart';
import '../../../scan/presentation/components/history_record_tile.dart';
import '../utils/current_user_id.dart';
import 'scanner_page.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  void _reload(BuildContext context, {bool silent = false}) {
    context.read<HistoryBloc>().add(
      HistoryRequested(context.currentUserId, silent: silent),
    );
  }

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<HistoryBloc>();
    _reload(context, silent: true);
    await bloc.stream.firstWhere(
      (s) => s is HistoryLoaded || s is HistoryError,
    );
  }

  void _openScanner(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ScannerPage()));
  }

  Future<bool> _confirmDelete(BuildContext context, ScanRecord record) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFF1A1A1A), width: 1.5),
        ),
        title: Text(
          'Hapus riwayat?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Hasil scan ${record.fruitName} • ${record.finalStatus} akan '
          'dihapus dari perangkat ini.',
          style: GoogleFonts.poppins(fontSize: 13.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              'Batal',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              'Hapus',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                color: AppColors.rottenRed,
              ),
            ),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocConsumer<HistoryBloc, HistoryState>(
          listenWhen: (_, state) =>
              state is HistoryLoaded && state.notice != null,
          listener: (context, state) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text((state as HistoryLoaded).notice!),
                backgroundColor: AppColors.rottenRed,
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
          builder: (context, state) {
            return RefreshIndicator(
              color: AppColors.primaryGreen,
              onRefresh: () => _refresh(context),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(22, 24, 22, 110),
                children: [
                  Text(
                    'Riwayat Scan',
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    state is HistoryLoaded && state.records.isNotEmpty
                        ? '${state.records.length} hasil tersimpan. '
                              'Geser ke kiri untuk menghapus.'
                        : 'Daftar hasil pengecekan kesegaran buahmu.',
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF6B7265),
                    ),
                  ),
                  const SizedBox(height: 18),
                  ..._buildBody(context, state),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildBody(BuildContext context, HistoryState state) {
    if (state is HistoryError) {
      return [
        StateMessageCard.error(
          title: 'Riwayat gagal dimuat',
          message: state.message,
          onAction: () => _reload(context),
        ),
      ];
    }

    if (state is! HistoryLoaded) {
      return [
        for (var i = 0; i < 4; i++) ...[
          const SkeletonTile(),
          const SizedBox(height: 12),
        ],
      ];
    }

    if (state.records.isEmpty) {
      return [
        StateMessageCard(
          icon: Icons.history_rounded,
          title: 'Belum ada riwayat',
          message:
              'Scan buah, lalu tekan "Simpan" di halaman hasil. '
              'Hasilnya akan muncul di sini.',
          actionLabel: 'Mulai Scan',
          onAction: () => _openScanner(context),
        ),
      ];
    }

    return [
      for (final record in state.records) ...[
        Dismissible(
          key: ValueKey(record.id),
          direction: DismissDirection.endToStart,
          confirmDismiss: (_) => _confirmDelete(context, record),
          onDismissed: (_) => context.read<HistoryBloc>().add(
            HistoryRecordDeleted(
              userId: context.currentUserId,
              recordId: record.id,
            ),
          ),
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 22),
            decoration: BoxDecoration(
              color: AppColors.rottenRed,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.delete_outline_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          child: HistoryRecordTile(record: record),
        ),
        const SizedBox(height: 12),
      ],
    ];
  }
}
