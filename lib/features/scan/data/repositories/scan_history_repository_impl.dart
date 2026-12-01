import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/scan_record.dart';
import '../../domain/repositories/scan_history_repository.dart';
import '../datasources/scan_remote_data_source.dart';

class ScanHistoryRepositoryImpl implements ScanHistoryRepository {
  final ScanRemoteDataSource remoteDataSource;

  ScanHistoryRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<ScanRecord>>> getHistory(String userId) async {
    try {
      return Right(await remoteDataSource.getHistory(userId));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, ScanRecord>> saveScan(
    String userId,
    String scanToken,
  ) async {
    try {
      return Right(await remoteDataSource.saveScan(userId, scanToken));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deleteScan(
    String userId,
    String recordId,
  ) async {
    try {
      await remoteDataSource.deleteScan(userId, recordId);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
