import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/scan_result.dart';
import '../repositories/scan_repository.dart';

class ClassifyFruit implements UseCase<ScanResult, String> {
  final ScanRepository repository;

  ClassifyFruit(this.repository);

  /// [imagePath] is the photo from the camera or gallery.
  @override
  Future<Either<Failure, ScanResult>> call(String imagePath) {
    return repository.classify(imagePath);
  }
}
