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

  /// Business name for role='farm' accounts (backend column `farm_name`).
  final String? farmName;

  /// Branch name when this farm is one site of a larger operation, and the
  /// name customers actually see ("Green Acres - East Legon"). The backend
  /// generates [serverFarmDisplayName], so every screen shows it identically.
  final String? branchName;
  final bool isBranch;
  final String? location;
  final String? serverFarmDisplayName;

  const UserModel({
    this.id,
    this.phoneNumber,
    this.email,
    this.firstName,
    this.lastName,
    this.createdAt,
    this.role = UserRole.customer,
    this.farmName,
    this.branchName,
    this.isBranch = false,
    this.location,
    this.serverFarmDisplayName,
  });

  String get fullName {
    final name = '${firstName ?? ''} ${lastName ?? ''}'.trim();
    return name.isEmpty ? (phoneNumber ?? 'Guest') : name;
  }

  bool get isAdmin => role == UserRole.admin;

  /// What a farm should be called — the backend's branch-aware display name
  /// when present, then the plain business name, then the person's name.
  String get farmDisplayName {
    final server = serverFarmDisplayName?.trim();
    if (server != null && server.isNotEmpty) return server;
    if (farmName != null && farmName!.trim().isNotEmpty) {
      final branch = branchName?.trim();
      return (branch != null && branch.isNotEmpty)
          ? '${farmName!.trim()} - $branch'
          : farmName!;
    }
    return fullName;
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString(),
      phoneNumber: json['phone_number']?.toString(),
      email: json['email'] as String?,
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      createdAt: json['created_at'] as String?,
      role: _parseRole(json),
      farmName: json['farm_name'] as String?,
      branchName: json['branch_name'] as String?,
      isBranch: json['is_branch'] == true,
      location: json['location'] as String?,
      serverFarmDisplayName: json['farm_display_name'] as String?,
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
    // In this app both a 'farm' (seller) and a platform 'admin' see the
    // management (admin) UI; only 'customer' sees the shopper UI.
    if (raw == 'admin' || raw == 'farm') return UserRole.admin;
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
    if (farmName != null) 'farm_name': farmName,
    if (branchName != null) 'branch_name': branchName,
    if (isBranch) 'is_branch': true,
    if (location != null) 'location': location,
    if (serverFarmDisplayName != null)
      'farm_display_name': serverFarmDisplayName,
  };

  UserModel copyWith({
    String? id,
    String? phoneNumber,
    String? email,
    String? firstName,
    String? lastName,
    String? createdAt,
    UserRole? role,
    String? farmName,
    String? branchName,
    bool? isBranch,
    String? location,
    String? serverFarmDisplayName,
  }) {
    return UserModel(
      id: id ?? this.id,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      createdAt: createdAt ?? this.createdAt,
      role: role ?? this.role,
      farmName: farmName ?? this.farmName,
      // These were missing, so any copyWith (e.g. the local-role override on
      // sign-in) silently dropped the branch and the display name with it.
      branchName: branchName ?? this.branchName,
      isBranch: isBranch ?? this.isBranch,
      location: location ?? this.location,
      serverFarmDisplayName:
          serverFarmDisplayName ?? this.serverFarmDisplayName,
    );
  }

  @override
  List<Object?> get props => [
    id,
    phoneNumber,
    email,
    firstName,
    lastName,
    role,
    farmName,
    branchName,
    isBranch,
    location,
  ];
}
