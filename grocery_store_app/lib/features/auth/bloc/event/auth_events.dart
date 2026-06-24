// Session-level events. (Naming follows "something that happened".)
// App started ──► UserLoggedIn / UserLoggedOut / SessionExpired

import 'package:equatable/equatable.dart';

import '../../../../models/auth_model/user_model.dart';

sealed class AuthEvents extends Equatable {
  const AuthEvents();
  @override
  List<Object?> get props => [];
}

/// App boot — check stored token and resolve the session.
class AppStarted extends AuthEvents {
  const AppStarted();
}

/// A user just authenticated (after OTP verification).
class UserLoggedIn extends AuthEvents {
  final UserModel user;
  const UserLoggedIn(this.user);
  @override
  List<Object?> get props => [user];
}

/// The user tapped log out.
class UserLoggedOut extends AuthEvents {
  const UserLoggedOut();
}

/// Token rejected and unrecoverable (raised by the network layer via SessionBus).
class SessionExpired extends AuthEvents {
  final String message;
  const SessionExpired(this.message);
  @override
  List<Object?> get props => [message];
}
