import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/save_scan.dart';
import 'save_scan_event.dart';
import 'save_scan_state.dart';

/// Drives the "Simpan" button on the result page.
class SaveScanBloc extends Bloc<SaveScanEvent, SaveScanState> {
  final SaveScan saveScan;

  SaveScanBloc({required this.saveScan}) : super(SaveScanIdle()) {
    on<SaveScanRequested>(_onSaveRequested);
  }

  Future<void> _onSaveRequested(
    SaveScanRequested event,
    Emitter<SaveScanState> emit,
  ) async {
    if (state is SaveScanInProgress || state is SaveScanSuccess) return;
    emit(SaveScanInProgress());
    final result = await saveScan(
      SaveScanParams(userId: event.userId, scanToken: event.scanToken),
    );
    result.fold(
      (failure) => emit(SaveScanFailure(failure.message)),
      (record) => emit(SaveScanSuccess(record)),
    );
  }
}
