import 'package:equatable/equatable.dart';

sealed class LoginState extends Equatable{
 @override
  List<Object?> get props => [];
}

// Before state
class LoginIdle extends LoginState {
  
}

// During/Processing
class LoginSubmitted extends LoginState {}

// Failed
class LoginFailed extends LoginState {
  final String message;

  LoginFailed(this.message);

   @override
  List<Object?> get props => [message];
}
