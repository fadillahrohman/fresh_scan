import 'package:equatable/equatable.dart';

import '../../domain/entities/scan_record.dart';

sealed class HistoryState extends Equatable {
  const HistoryState();

  @override
  List<Object?> get props => [];
}

final class HistoryInitial extends HistoryState {}

final class HistoryLoading extends HistoryState {}

final class HistoryLoaded extends HistoryState {
  final List<ScanRecord> records;

  /// One-time message for a failed action (e.g. delete), shown as a snackbar.
  final String? notice;

  const HistoryLoaded(this.records, {this.notice});

  @override
  List<Object?> get props => [records, notice];
}

final class HistoryError extends HistoryState {
  final String message;
  const HistoryError(this.message);

  @override
  List<Object?> get props => [message];
}
