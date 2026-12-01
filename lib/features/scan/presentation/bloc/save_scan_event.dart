import 'package:equatable/equatable.dart';

sealed class SaveScanEvent extends Equatable {
  const SaveScanEvent();

  @override
  List<Object?> get props => [];
}

final class SaveScanRequested extends SaveScanEvent {
  final String userId;
  final String scanToken;

  const SaveScanRequested({required this.userId, required this.scanToken});

  @override
  List<Object?> get props => [userId, scanToken];
}
