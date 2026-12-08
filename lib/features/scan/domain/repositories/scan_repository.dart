import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/scan_result.dart';

abstract class ScanRepository {
  /// Sends the photo to the model and the forward-chaining rules.
  Future<Either<Failure, ScanResult>> classify(String imagePath);

  /// Reports the real condition of a saved scan.
  Future<Either<Failure, void>> sendFeedback({
    required String userId,
    required String scanId,
    required String correctStatus,
    String? correctFruit,
    String? notes,
  });
}
