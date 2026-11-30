import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/scan_record.dart';
import '../repositories/scan_history_repository.dart';

class SaveScan implements UseCase<ScanRecord, SaveScanParams> {
  final ScanHistoryRepository repository;

  SaveScan(this.repository);

  @override
  Future<Either<Failure, ScanRecord>> call(SaveScanParams params) {
    return repository.saveScan(params.userId, params.record);
  }
}

class SaveScanParams extends Equatable {
  final String userId;
  final ScanRecord record;

  const SaveScanParams({required this.userId, required this.record});

  @override
  List<Object?> get props => [userId, record];
}
