// Session modes (only one is true at a time):
//   AuthUnknown      → app just opened, still resolving the stored token
//   Authenticated    → a user/admin is signed in (drives role-based routing)
//   Unauthenticated  → no valid session (optionally carries a reason message)

import 'package:equatable/equatable.dart';

import '../../../../models/auth_model/user_model.dart';

sealed class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthUnknown extends AuthState {
  const AuthUnknown();
}

class Authenticated extends AuthState {
  final UserModel user;
  const Authenticated(this.user);

  bool get isAdmin => user.isAdmin;

  @override
  List<Object?> get props => [user];
}

class Unauthenticated extends AuthState {
  /// Optional reason (e.g. "session expired") for a one-time UI message.
  final String? message;
  const Unauthenticated([this.message]);

  @override
  List<Object?> get props => [message];
}
