import 'package:equatable/equatable.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Sent once when the app starts, to restore a saved Firebase session.
final class AuthCheckRequested extends AuthEvent {}

final class GoogleSignInRequested extends AuthEvent {}

final class LogoutRequested extends AuthEvent {}
