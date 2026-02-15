import 'dart:convert';

import 'package:grocery_store_app/models/auth_model/user_model.dart';

class AuthModel {
  final String? accessToken;
  final String? refreshToken;
  final bool? isNewUser;
  final UserModel? user;

  const AuthModel({
    this.accessToken,
    this.refreshToken,
    this.isNewUser,
    this.user,
  });

  // Convert from JSON
  factory AuthModel.fromJson(Map<String, dynamic> json) {
    return AuthModel(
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

  AuthModel copyWith({
    String? accessToken,
    String? refreshToken,
    bool? isNewUser,
    UserModel? user,
  }) {
    return AuthModel(
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      isNewUser: isNewUser ?? this.isNewUser,
      user: user ?? this.user,
    );
  }

  @override
  String toString() => jsonEncode(toJson());
}
