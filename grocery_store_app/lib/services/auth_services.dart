import 'dart:convert';

import 'package:grocery_store_app/models/auth_model/auth_model.dart';
import 'package:grocery_store_app/models/auth_model/user_model.dart';
import 'package:http/http.dart' as http;

class AuthServices {
  // Base url
  final String baseUrl;

  AuthServices({required this.baseUrl});

  // Check if user is registered
  Future<bool> checkUserStatus(String phone) async {
    final url = Uri.parse('');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['isNewUser']) {
          return data;
        }
      }
    } catch (e) {
      print('User check error: $e');
    }
    return false;
  }

  // Send OTP
  Future<void> sendOtp(String phone) async {
    // url
    final url = Uri.parse('');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone': phone}),
      );
      final data = response.statusCode == 200;
      if (!data) return;
    } catch (e) {
      print('Send OTP error: $e');
      return;
    }
  }

  Future<AuthModel?> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    final url = Uri.parse('uri');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone': phone, 'otp': otp}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return AuthModel.fromJson(data);
      }
    } catch (e) {
      print('Verify OTP error $e');
    }
    return null;
  }

  // create user
  Future<AuthModel?> register(UserModel user) async {
    // url
    final url = Uri.parse('');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(user.toJson()),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return AuthModel.fromJson(data);
      }
    } catch (e) {
      print('error creating user $e');
    }
    return null;
  }

  // Fetch user
  Future<UserModel?> fetchUser(int id) async {
    final url = Uri.parse(baseUrl);

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return UserModel.fromJson(data);
      }
    } catch (e) {
      print('unable to fetch user $e');
    }
    return null;
  }

  // Update user
  Future<UserModel?> updateUser(UserModel user) async {
    final url = Uri.parse('');

    try {
      final response = await http.patch(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(user.toJson()),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return UserModel.fromJson(data);
      }
    } catch (e) {
      print('unable to update user profile $e');
    }
    return null;
  }
}
