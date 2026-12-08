import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/send_feedback.dart';
import 'feedback_event.dart';
import 'feedback_state.dart';

/// Drives "Laporkan Hasil Keliru" on the recommendation page.
class FeedbackBloc extends Bloc<FeedbackEvent, FeedbackState> {
  final SendFeedback sendFeedback;

  FeedbackBloc({required this.sendFeedback}) : super(FeedbackIdle()) {
    on<FeedbackSubmitted>(_onSubmitted);
  }

  Future<void> _onSubmitted(
    FeedbackSubmitted event,
    Emitter<FeedbackState> emit,
  ) async {
    if (state is FeedbackSending || state is FeedbackSent) return;
    emit(FeedbackSending());
    final result = await sendFeedback(
      SendFeedbackParams(
        userId: event.userId,
        scanId: event.scanId,
        correctStatus: event.correctStatus,
        correctFruit: event.correctFruit,
      ),
    );
    result.fold(
      (failure) => emit(FeedbackFailure(failure.message)),
      (_) => emit(FeedbackSent()),
    );
  }
}
