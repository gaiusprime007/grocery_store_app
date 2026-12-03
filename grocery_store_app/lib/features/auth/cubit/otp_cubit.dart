import 'package:equatable/equatable.dart';
import 'package:flutter_api_services/flutter_api_services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../models/auth_model/user_model.dart';
import '../data/auth_repository.dart';

// Modes: idle → verifying → verified(user) / failure ; plus resend feedback.
sealed class OtpState extends Equatable {
  const OtpState();
  @override
  List<Object?> get props => [];
}

class OtpIdle extends OtpState {
  const OtpIdle();
}

class OtpVerifying extends OtpState {
  const OtpVerifying();
}

/// Verified — carries the authenticated user. The screen tells [AuthBloc].
class OtpVerified extends OtpState {
  final UserModel user;
  const OtpVerified(this.user);
  @override
  List<Object?> get props => [user];
}

class OtpFailure extends OtpState {
  final String message;
  const OtpFailure(this.message);
  @override
  List<Object?> get props => [message];
}

class OtpResent extends OtpState {
  final String? devOtp;
  const OtpResent({this.devOtp});
  @override
  List<Object?> get props => [devOtp];
}

/// Profile fields collected on the registration screen, persisted after the
/// phone number is verified. [role] is the chosen account type (User vs Farm)
/// and drives which home the app routes to.
class ProfileDraft {
  final String firstName;
  final String lastName;
  final String? email;
  final UserRole role;

  /// Business name for seller sign-ups ([role] == [UserRole.admin]); null for
  /// shoppers. Sent to the backend as `farm_name`.
  final String? farmName;

  /// The person who runs the farm — one field, not first/last. Required for
  /// a farm sign-up; null for shoppers.
  final String? ownerName;

  /// Where the farm operates from — required for a farm sign-up.
  final String? location;

  /// True when this farm is one site of a larger operation. The branch name
  /// is what distinguishes it: "Green Acres - East Legon".
  final bool isBranch;
  final String? branchName;

  const ProfileDraft({
    required this.firstName,
    required this.lastName,
    this.email,
    this.role = UserRole.customer,
    this.farmName,
    this.ownerName,
    this.location,
    this.isBranch = false,
    this.branchName,
  });
}

class OtpCubit extends Cubit<OtpState> {
  OtpCubit({
    required this.repo,
    required this.phoneNumber,
    this.emailLogin,
    this.draft,
  }) : super(const OtpIdle());

  final AuthRepository repo;
  final String phoneNumber;

  /// Set when the code was requested by email instead of by phone.
  final String? emailLogin;

  /// Present when the user came from the registration screen.
  final ProfileDraft? draft;

  Future<void> verify(String otp) async {
    final code = otp.trim();
    if (code.length < 4) {
      emit(const OtpFailure('Enter the full code.'));
      return;
    }
    emit(const OtpVerifying());
    try {
      // New sign-up → send the account type + profile so the backend sets the
      // right role and returns it. Also remember the role locally for instant,
      // restart-safe routing.
      if (draft != null) await repo.setLocalRole(draft!.role);
      final user = await repo.verifyOtp(
        phoneNumber: phoneNumber,
        emailLogin: emailLogin,
        otp: code,
        accountRole: draft?.role,
        firstName: draft?.firstName,
        lastName: draft?.lastName,
        email: draft?.email,
        farmName: draft?.farmName,
        ownerName: draft?.ownerName,
        location: draft?.location,
        isBranch: draft?.isBranch ?? false,
        branchName: draft?.branchName,
      );
      emit(OtpVerified(user));
    } on ApiException catch (e) {
      emit(OtpFailure(e.message));
    } catch (_) {
      emit(const OtpFailure('Verification failed. Please try again.'));
    }
  }

  Future<void> resend() async {
    try {
      // Resend down the same channel it was first requested on.
      final result = await repo.requestOtp(phoneNumber, email: emailLogin);
      emit(OtpResent(devOtp: result.devOtp));
    } on ApiException catch (e) {
      emit(OtpFailure(e.message));
    }
  }
}
