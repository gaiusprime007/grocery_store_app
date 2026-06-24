import 'package:grocery_store_app/models/auth_model/user_model.dart';

/// Auth responses. REWRITTEN to the live contract:
///   `/auth/request-otp`  -> { success, message, expires_at, dev_otp? }
///   `/auth/verify-otp`   -> { success, message, token, user }
/// (Old `accessToken`/`refreshToken` model in git — this API issues a single
/// JWT `token` and has no refresh token.)
class OtpRequestResult {
  final bool success;
  final String? message;
  final String? expiresAt;

  /// Dev-only OTP echoed by the backend (useful for the demo / no SMS gateway).
  final String? devOtp;

  const OtpRequestResult({
    required this.success,
    this.message,
    this.expiresAt,
    this.devOtp,
  });

  factory OtpRequestResult.fromJson(Map<String, dynamic> json) {
    return OtpRequestResult(
      success: json['success'] == true,
      message: json['message'] as String?,
      expiresAt: json['expires_at'] as String?,
      devOtp: json['dev_otp']?.toString(),
    );
  }
}

class AuthResponseModel {
  final bool success;
  final String? message;
  final String? token;
  final UserModel? user;

  const AuthResponseModel({
    required this.success,
    this.message,
    this.token,
    this.user,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      success: json['success'] == true,
      message: json['message'] as String?,
      token: json['token'] as String?,
      user: json['user'] is Map<String, dynamic>
          ? UserModel.fromJson(json['user'] as Map<String, dynamic>)
          : null,
    );
  }
}
