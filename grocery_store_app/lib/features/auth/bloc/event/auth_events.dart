// Events that can occur
// App is started --> UserLoggedI, --> UserLoggedOut --> SessionExpired

import 'package:equatable/equatable.dart';
import 'package:grocery_store_app/models/auth_model/user_model.dart';

sealed class AuthEvents extends Equatable {
  @override
  List<Object?> get props => [];
}

// app is starting
class AppStarted extends AuthEvents {}

// User logges in
class UserLoggedIn extends AuthEvents {
  final UserModel user;
  final String? message;

  UserLoggedIn(this.user, this.message);



   @override
  List<Object?> get props => [user, message];


}

// User loggedOut
class UserLoggedOut extends AuthEvents {}

// Session expired
class SessionExpired extends AuthEvents {
  final String message;

  SessionExpired(this.message);

   @override
  List<Object?> get props => [message];
}
