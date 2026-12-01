import 'package:equatable/equatable.dart';

sealed class ScanEvent extends Equatable {
  const ScanEvent();

  @override
  List<Object?> get props => [];
}

/// Sends the photo at [imagePath] to the backend. Also used for "Coba Lagi".
final class ScanRequested extends ScanEvent {
  final String imagePath;

  const ScanRequested(this.imagePath);

  @override
  List<Object?> get props => [imagePath];
}
