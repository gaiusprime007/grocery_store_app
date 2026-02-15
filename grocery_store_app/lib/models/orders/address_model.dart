import 'dart:convert';
import 'package:grocery_store_app/models/auth_model/user_model.dart';

class AddressModel {
  final int? id;
  final UserModel? user;
  final String? label;     // e.g. Home, Work
  final String? street;
  final String? city;
  final String? region;
  final bool? isDefault;

  const AddressModel({
    this.id,
    this.user,
    this.label,
    this.street,
    this.city,
    this.region,
    this.isDefault,
  });

  /// 🔹 From JSON
  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id'] as int?,

      user: json['user'] != null
          ? UserModel.fromJson(
              json['user'] as Map<String, dynamic>,
            )
          : null,

      label: json['label'] as String?,
      street: json['street'] as String?,
      city: json['city'] as String?,
      region: json['region'] as String?,

      /// Safe bool parsing
      isDefault: json['isDefault'] is bool
          ? json['isDefault']
          : json['isDefault'] == 1,
    );
  }

  /// 🔹 To JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user': user?.toJson(),
      'label': label,
      'street': street,
      'city': city,
      'region': region,
      'isDefault': isDefault,
    };
  }

  /// 🔹 CopyWith
  AddressModel copyWith({
    int? id,
    UserModel? user,
    String? label,
    String? street,
    String? city,
    String? region,
    bool? isDefault,
  }) {
    return AddressModel(
      id: id ?? this.id,
      user: user ?? this.user,
      label: label ?? this.label,
      street: street ?? this.street,
      city: city ?? this.city,
      region: region ?? this.region,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  @override
  String toString() => jsonEncode(toJson());
}
