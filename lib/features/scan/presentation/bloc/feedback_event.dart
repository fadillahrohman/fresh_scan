import 'package:equatable/equatable.dart';

sealed class FeedbackEvent extends Equatable {
  const FeedbackEvent();

  @override
  List<Object?> get props => [];
}

final class FeedbackSubmitted extends FeedbackEvent {
  final String userId;
  final String scanId;

  /// `segar`, `kurang_segar` or `busuk`.
  final String correctStatus;

  /// `apel`, `jeruk` or `pisang`.
  final String? correctFruit;

  const FeedbackSubmitted({
    required this.userId,
    required this.scanId,
    required this.correctStatus,
    this.correctFruit,
  });

  @override
  List<Object?> get props => [userId, scanId, correctStatus, correctFruit];
}
