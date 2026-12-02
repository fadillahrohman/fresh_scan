import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/classify_fruit.dart';
import 'scan_event.dart';
import 'scan_state.dart';

/// Classifies one photo for the result page.
class ScanBloc extends Bloc<ScanEvent, ScanState> {
  final ClassifyFruit classifyFruit;

  ScanBloc({required this.classifyFruit}) : super(ScanInitial()) {
    on<ScanRequested>(_onScanRequested);
  }

  Future<void> _onScanRequested(
    ScanRequested event,
    Emitter<ScanState> emit,
  ) async {
    if (state is ScanInProgress) return;
    emit(ScanInProgress());
    final result = await classifyFruit(event.imagePath);
    result.fold(
      (failure) => emit(ScanFailure(failure.message)),
      (scan) => emit(ScanSuccess(scan)),
    );
  }
}
