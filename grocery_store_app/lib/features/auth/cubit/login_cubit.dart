import 'package:equatable/equatable.dart';
import 'package:flutter_api_services/flutter_api_services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/auth_repository.dart';

// Modes: idle → submitting → otpSent / failure
sealed class LoginState extends Equatable {
  const LoginState();
  @override
  List<Object?> get props => [];
}

class LoginIdle extends LoginState {
  const LoginIdle();
}

class LoginSubmitting extends LoginState {
  const LoginSubmitting();
}

/// OTP successfully requested — UI navigates to the verify screen.
class LoginOtpSent extends LoginState {
  final String phoneNumber;

  /// Dev OTP echoed by the backend (no live SMS gateway) — handy for the demo.
  final String? devOtp;
  const LoginOtpSent(this.phoneNumber, {this.devOtp});
  @override
  List<Object?> get props => [phoneNumber, devOtp];
}

class LoginFailure extends LoginState {
  final String message;
  const LoginFailure(this.message);
  @override
  List<Object?> get props => [message];
}

/// One button tap → one request, so a Cubit is the right tool.
class LoginCubit extends Cubit<LoginState> {
  LoginCubit({required this.repo}) : super(const LoginIdle());

  final AuthRepository repo;

  Future<void> requestOtp(String phoneNumber) async {
    final phone = phoneNumber.trim();
    if (phone.isEmpty) {
      emit(const LoginFailure('Please enter your phone number.'));
      return;
    }
    emit(const LoginSubmitting());
    try {
      final result = await repo.requestOtp(phone);
      emit(LoginOtpSent(phone, devOtp: result.devOtp));
    } on ApiException catch (e) {
      emit(LoginFailure(e.message));
    } catch (_) {
      emit(const LoginFailure('Something went wrong. Please try again.'));
    }
  }

  void reset() => emit(const LoginIdle());
}
