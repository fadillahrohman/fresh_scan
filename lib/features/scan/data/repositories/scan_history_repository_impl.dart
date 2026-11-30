import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/scan_record.dart';
import '../../domain/repositories/scan_history_repository.dart';
import '../datasources/scan_history_local_data_source.dart';
import '../models/scan_record_model.dart';

class ScanHistoryRepositoryImpl implements ScanHistoryRepository {
  final ScanHistoryLocalDataSource localDataSource;

  ScanHistoryRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<ScanRecord>>> getHistory(String userId) async {
    try {
      return Right(await localDataSource.getHistory(userId));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, ScanRecord>> saveScan(
    String userId,
    ScanRecord record,
  ) async {
    try {
      return Right(
        await localDataSource.saveScan(
          userId,
          ScanRecordModel.fromEntity(record),
        ),
      );
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deleteScan(
    String userId,
    String recordId,
  ) async {
    try {
      await localDataSource.deleteScan(userId, recordId);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }
}
