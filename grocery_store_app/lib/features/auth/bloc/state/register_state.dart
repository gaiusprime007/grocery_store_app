import 'package:equatable/equatable.dart';

sealed class RegisterState  extends Equatable{
    @override
  List<Object?> get props => [];
}

// Idle state
class RegisterIdle extends RegisterState {}

// Processing state
class RegistrationSubmitted extends RegisterState {}

// Result State
// Failed because Auth state will handle successState globally
class RegistrationFailed extends RegisterState {
  final String message;
  RegistrationFailed(this.message);

    @override
  List<Object?> get props => [message];
}
