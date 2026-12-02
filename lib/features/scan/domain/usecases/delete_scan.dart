import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/scan_history_repository.dart';

class DeleteScan implements UseCase<void, DeleteScanParams> {
  final ScanHistoryRepository repository;

  DeleteScan(this.repository);

  @override
  Future<Either<Failure, void>> call(DeleteScanParams params) {
    return repository.deleteScan(params.userId, params.recordId);
  }
}

class DeleteScanParams extends Equatable {
  final String userId;
  final String recordId;

  const DeleteScanParams({required this.userId, required this.recordId});

  @override
  List<Object?> get props => [userId, recordId];
}
