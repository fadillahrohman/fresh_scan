import 'package:equatable/equatable.dart';

sealed class HistoryEvent extends Equatable {
  const HistoryEvent();

  @override
  List<Object?> get props => [];
}

/// Loads the history of [userId]. With [silent], the current list stays on
/// screen while reloading (used by pull-to-refresh and after saving).
final class HistoryRequested extends HistoryEvent {
  final String userId;
  final bool silent;

  const HistoryRequested(this.userId, {this.silent = false});

  @override
  List<Object?> get props => [userId, silent];
}

final class HistoryRecordDeleted extends HistoryEvent {
  final String userId;
  final String recordId;

  const HistoryRecordDeleted({required this.userId, required this.recordId});

  @override
  List<Object?> get props => [userId, recordId];
}
