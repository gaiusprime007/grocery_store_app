import 'package:equatable/equatable.dart';

import '../../core/config/app_config.dart';

/// User as returned by `/users/me` and `/auth/verify-otp`.
///
/// REWRITTEN to match the live API: **string UUID id + snake_case keys**
/// (`phone_number`, `first_name`, `last_name`). The previous model used
/// `int id` + camelCase and would not deserialize. (Old version preserved in
/// git history.)
///
/// `role` is not yet returned by the backend — see [AppConfig.adminRoleClaim].
/// We read it defensively so role-gating works the moment the backend adds it.
enum UserRole { customer, admin }

class UserModel extends Equatable {
  final String? id;
  final String? phoneNumber;
  final String? email;
  final String? firstName;
  final String? lastName;
  final String? createdAt;
  final UserRole role;

  const UserModel({
    this.id,
    this.phoneNumber,
    this.email,
    this.firstName,
    this.lastName,
    this.createdAt,
    this.role = UserRole.customer,
  });

  String get fullName {
    final name = '${firstName ?? ''} ${lastName ?? ''}'.trim();
    return name.isEmpty ? (phoneNumber ?? 'Guest') : name;
  }

  bool get isAdmin => role == UserRole.admin;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString(),
      phoneNumber: json['phone_number']?.toString(),
      email: json['email'] as String?,
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      createdAt: json['created_at'] as String?,
      role: _parseRole(json),
    );
  }

  static UserRole _parseRole(Map<String, dynamic> json) {
    // DEV override for demos.
    final forced = AppConfig.devForceRole;
    if (forced != null) {
      return forced == AppConfig.adminRoleValue
          ? UserRole.admin
          : UserRole.customer;
    }
    final raw = json[AppConfig.adminRoleClaim]?.toString().toLowerCase();
    if (raw == AppConfig.adminRoleValue.toLowerCase()) return UserRole.admin;
    // Some backends expose a boolean flag instead.
    if (json['is_admin'] == true) return UserRole.admin;
    return UserRole.customer;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'phone_number': phoneNumber,
    'email': email,
    'first_name': firstName,
    'last_name': lastName,
    'created_at': createdAt,
  };

  UserModel copyWith({
    String? id,
    String? phoneNumber,
    String? email,
    String? firstName,
    String? lastName,
    String? createdAt,
    UserRole? role,
  }) {
    return UserModel(
      id: id ?? this.id,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      createdAt: createdAt ?? this.createdAt,
      role: role ?? this.role,
    );
  }

  @override
  List<Object?> get props => [id, phoneNumber, email, firstName, lastName, role];
}
