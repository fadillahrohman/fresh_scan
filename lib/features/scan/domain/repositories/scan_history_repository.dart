import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/scan_record.dart';

abstract class ScanHistoryRepository {
  /// Newest first.
  Future<Either<Failure, List<ScanRecord>>> getHistory(String userId);

  /// Returns the stored record (its image is copied to app storage).
  Future<Either<Failure, ScanRecord>> saveScan(
    String userId,
    ScanRecord record,
  );

  Future<Either<Failure, void>> deleteScan(String userId, String recordId);
}
