import 'dart:convert';
import 'package:grocery_store_app/models/auth_model/user_model.dart';

class AuthRequest {
  final String? phone;

  const AuthRequest({this.phone});

  factory AuthRequest.fromJson(Map<String, dynamic> json) {
    return AuthRequest(phone: json['phone'] as String?);
  }

  Map<String, dynamic> toJson() {
    return {'phone': phone};
  }
}

final maps = {"name": "Gaius"};

class AuthResponseModel {
  final String? accessToken;
  final String? refreshToken;
  final bool? isNewUser;
  final UserModel? user;

  const AuthResponseModel({
    this.accessToken,
    this.refreshToken,
    this.isNewUser,
    this.user,
  });

  // Convert from JSON
  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      accessToken: json['accessToken'] as String?,
      refreshToken: json['refreshToken'] as String?,
      isNewUser: json['isNewUser'] as bool?,

      user: json['user'] != null
          ? UserModel.fromJson(json['user'] as Map<String, dynamic>)
          : null,
    );
  }

  // toJson methonf
  Map<String, dynamic> toJson() {
    return {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'isNewUser': isNewUser,
      'user': user,
    };
  }

  AuthResponseModel copyWith({
    String? accessToken,
    String? refreshToken,
    bool? isNewUser,
    UserModel? user,
  }) {
    return AuthResponseModel(
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      isNewUser: isNewUser ?? this.isNewUser,
      user: user ?? this.user,
    );
  }

  @override
  String toString() => jsonEncode(toJson());
}
