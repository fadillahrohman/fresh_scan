import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/scan_record.dart';
import '../../domain/usecases/delete_scan.dart';
import '../../domain/usecases/get_scan_history.dart';
import 'history_event.dart';
import 'history_state.dart';

class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  final GetScanHistory getScanHistory;
  final DeleteScan deleteScan;

  HistoryBloc({required this.getScanHistory, required this.deleteScan})
    : super(HistoryInitial()) {
    on<HistoryRequested>(_onHistoryRequested);
    on<HistoryRecordDeleted>(_onRecordDeleted);
  }

  Future<void> _onHistoryRequested(
    HistoryRequested event,
    Emitter<HistoryState> emit,
  ) async {
    if (!event.silent || state is! HistoryLoaded) emit(HistoryLoading());
    final result = await getScanHistory(event.userId);
    result.fold(
      (failure) => emit(HistoryError(failure.message)),
      (records) => emit(HistoryLoaded(records)),
    );
  }

  Future<void> _onRecordDeleted(
    HistoryRecordDeleted event,
    Emitter<HistoryState> emit,
  ) async {
    final current = state;
    if (current is! HistoryLoaded) return;

    // Remove right away so the swiped tile does not come back while saving.
    final before = current.records;
    final after = List<ScanRecord>.of(before)
      ..removeWhere((r) => r.id == event.recordId);
    emit(HistoryLoaded(after));

    final result = await deleteScan(
      DeleteScanParams(userId: event.userId, recordId: event.recordId),
    );
    result.fold(
      (failure) => emit(HistoryLoaded(before, notice: failure.message)),
      (_) {},
    );
  }
}
