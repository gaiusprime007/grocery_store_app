import 'package:grocery_store_app/models/auth_model/auth_model.dart';
import 'package:grocery_store_app/models/auth_model/user_model.dart';
import 'package:grocery_store_app/services/auth_services.dart';

class AuthRepo {
  final AuthServices services;

  AuthRepo({required this.services});

  // Check if user is New
  Future<bool> checkUserStatus(String phone) async {
    final response = await services.checkUserStatus(phone);
    return response;
  }

  // Send OTP
  Future<void> sendOTP(String phone) async {
    final response = await services.sendOtp(phone);
    return response;
  }

  // Verify AuthModel
  Future<AuthModel?> verifyOTP({
    required String phone,
    required String otp,
  }) async {
    final response = await services.verifyOtp(phone: phone, otp: otp);
    return response;
  }

  // Register User
  Future<AuthModel?> register(UserModel user) async {
    final response = await services.register(user);
    return response;
  }
}
