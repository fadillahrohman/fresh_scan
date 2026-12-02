import 'package:equatable/equatable.dart';

import '../../domain/entities/scan_record.dart';

sealed class SaveScanState extends Equatable {
  const SaveScanState();

  @override
  List<Object?> get props => [];
}

final class SaveScanIdle extends SaveScanState {}

final class SaveScanInProgress extends SaveScanState {}

final class SaveScanSuccess extends SaveScanState {
  final ScanRecord record;
  const SaveScanSuccess(this.record);

  @override
  List<Object?> get props => [record];
}

final class SaveScanFailure extends SaveScanState {
  final String message;
  const SaveScanFailure(this.message);

  @override
  List<Object?> get props => [message];
}
