import 'package:equatable/equatable.dart';

import '../../domain/entities/scan_result.dart';

sealed class ScanState extends Equatable {
  const ScanState();

  @override
  List<Object?> get props => [];
}

final class ScanInitial extends ScanState {}

final class ScanInProgress extends ScanState {}

final class ScanSuccess extends ScanState {
  final ScanResult result;
  const ScanSuccess(this.result);

  @override
  List<Object?> get props => [result];
}

final class ScanFailure extends ScanState {
  final String message;
  const ScanFailure(this.message);

  @override
  List<Object?> get props => [message];
}
