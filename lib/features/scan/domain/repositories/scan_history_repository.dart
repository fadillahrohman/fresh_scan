import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/scan_record.dart';

abstract class ScanHistoryRepository {
  /// Newest first.
  Future<Either<Failure, List<ScanRecord>>> getHistory(String userId);

  /// Saves the classify result behind [scanToken] ("Simpan" button).
  Future<Either<Failure, ScanRecord>> saveScan(String userId, String scanToken);

  Future<Either<Failure, void>> deleteScan(String userId, String recordId);
}
