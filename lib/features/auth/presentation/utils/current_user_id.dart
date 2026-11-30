import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';

extension CurrentUserId on BuildContext {
  /// Firebase uid of the signed-in user, used to keep each account's
  /// scan history separate.
  String get currentUserId {
    final state = read<AuthBloc>().state;
    return state is AuthAuthenticated ? state.user.uid : 'guest';
  }
}
