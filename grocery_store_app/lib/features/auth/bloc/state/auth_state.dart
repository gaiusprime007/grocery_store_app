// MOdes
// Loading state (while fetching and checking currentUser)
// Once loaded(It navigates to the approprate sccreen)
// Basically checks if UserSigningIN/UserSignedINSuccessfully/UserSignINFailed

// Requires a block, because there is a stream of data
// Calls user/me, if user/me fails/ calls refreshtoken, then saves token

// SPlash(BloC),
// -AUthSingingsState
// -AuthSigned-In State
//  AithFailedTOSignIN state
//

//Login(Cubit), Register(Cubit), VerifyOTP(Cubit), Feed(BloC)

// GLobal State

import 'package:equatable/equatable.dart';
import 'package:grocery_store_app/models/auth_model/user_model.dart';

sealed class AuthState extends Equatable {
  @override
  List<Object?> get props => [];
}

// THe app is just opened and yet to check if a user exists in memory/from api
class AuthUnknown extends AuthState {}

// App checkk and user exists so it's gonna login
class Authenticated extends AuthState {
  final UserModel user;
  Authenticated(this.user);

  @override
  List<Object?> get props => [user];
}

// App checls and user does not exist
class Unauthenticated extends AuthState {}
