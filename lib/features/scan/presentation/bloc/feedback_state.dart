import 'package:equatable/equatable.dart';

sealed class FeedbackState extends Equatable {
  const FeedbackState();

  @override
  List<Object?> get props => [];
}

final class FeedbackIdle extends FeedbackState {}

final class FeedbackSending extends FeedbackState {}

final class FeedbackSent extends FeedbackState {}

final class FeedbackFailure extends FeedbackState {
  final String message;
  const FeedbackFailure(this.message);

  @override
  List<Object?> get props => [message];
}
