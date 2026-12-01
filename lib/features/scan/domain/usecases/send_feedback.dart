import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/scan_repository.dart';

class SendFeedback implements UseCase<void, SendFeedbackParams> {
  final ScanRepository repository;

  SendFeedback(this.repository);

  @override
  Future<Either<Failure, void>> call(SendFeedbackParams params) {
    return repository.sendFeedback(
      userId: params.userId,
      scanId: params.scanId,
      correctStatus: params.correctStatus,
      notes: params.notes,
    );
  }
}

class SendFeedbackParams extends Equatable {
  final String userId;
  final String scanId;

  /// `segar`, `kurang_segar` or `busuk`.
  final String correctStatus;
  final String? notes;

  const SendFeedbackParams({
    required this.userId,
    required this.scanId,
    required this.correctStatus,
    this.notes,
  });

  @override
  List<Object?> get props => [userId, scanId, correctStatus, notes];
}
