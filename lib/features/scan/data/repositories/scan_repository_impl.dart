import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/scan_result.dart';
import '../../domain/repositories/scan_repository.dart';
import '../datasources/scan_remote_data_source.dart';

class ScanRepositoryImpl implements ScanRepository {
  final ScanRemoteDataSource remoteDataSource;

  ScanRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, ScanResult>> classify(String imagePath) async {
    try {
      return Right(await remoteDataSource.classify(imagePath));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> sendFeedback({
    required String userId,
    required String scanId,
    required String correctStatus,
    String? correctFruit,
    String? notes,
  }) async {
    try {
      await remoteDataSource.sendFeedback(
        userId: userId,
        scanId: scanId,
        correctStatus: correctStatus,
        correctFruit: correctFruit,
        notes: notes,
      );
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
