import 'package:equatable/equatable.dart';

sealed class VerifyOtpState extends Equatable{

    @override
  List<Object?> get props => [];
}

// Idle State
class VerifyOtpIdleState extends VerifyOtpState {}

// class VErifyOtpLoadingState extends
class VerifyOtpLoadingState extends VerifyOtpState {}

// Result state
class VefiryOtpFailedState extends VerifyOtpState {
  final String message;
  VefiryOtpFailedState(this.message);

    @override
  List<Object?> get props => [message];
}
