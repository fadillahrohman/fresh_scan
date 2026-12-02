import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/scan_record.dart';
import '../repositories/scan_history_repository.dart';

class GetScanHistory implements UseCase<List<ScanRecord>, String> {
  final ScanHistoryRepository repository;

  GetScanHistory(this.repository);

  /// [userId] is the Firebase uid, so each account sees its own history.
  @override
  Future<Either<Failure, List<ScanRecord>>> call(String userId) {
    return repository.getHistory(userId);
  }
}
