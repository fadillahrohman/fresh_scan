import 'package:equatable/equatable.dart';

import '../../domain/entities/scan_record.dart';

sealed class SaveScanEvent extends Equatable {
  const SaveScanEvent();

  @override
  List<Object?> get props => [];
}

final class SaveScanRequested extends SaveScanEvent {
  final String userId;
  final ScanRecord record;

  const SaveScanRequested({required this.userId, required this.record});

  @override
  List<Object?> get props => [userId, record];
}
