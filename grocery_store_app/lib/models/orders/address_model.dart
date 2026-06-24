import 'package:equatable/equatable.dart';

/// Address — `/addresses`. REWRITTEN to API schema:
///   id, user_id, street, city, state, postal_code, country, is_default.
/// (Old model used `int id`, `label`, `region` which the API doesn't have;
/// preserved in git.)
class AddressModel extends Equatable {
  final String? id;
  final String? userId;
  final String? street;
  final String? city;
  final String? state;
  final String? postalCode;
  final String? country;
  final bool isDefault;

  const AddressModel({
    this.id,
    this.userId,
    this.street,
    this.city,
    this.state,
    this.postalCode,
    this.country,
    this.isDefault = false,
  });

  String get oneLine => [
    street,
    city,
    state,
    country,
  ].where((e) => e != null && e.isNotEmpty).join(', ');

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id']?.toString(),
      userId: json['user_id']?.toString(),
      street: json['street'] as String?,
      city: json['city'] as String?,
      state: json['state'] as String?,
      postalCode: json['postal_code'] as String?,
      country: json['country'] as String?,
      isDefault: json['is_default'] == true,
    );
  }

  /// Body for `POST /addresses`.
  Map<String, dynamic> toJson() => {
    'street': street,
    'city': city,
    'state': state,
    if (postalCode != null) 'postal_code': postalCode,
    'country': country,
    'is_default': isDefault,
  };

  AddressModel copyWith({
    String? id,
    String? userId,
    String? street,
    String? city,
    String? state,
    String? postalCode,
    String? country,
    bool? isDefault,
  }) {
    return AddressModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      street: street ?? this.street,
      city: city ?? this.city,
      state: state ?? this.state,
      postalCode: postalCode ?? this.postalCode,
      country: country ?? this.country,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  @override
  List<Object?> get props =>
      [id, userId, street, city, state, postalCode, country, isDefault];
}
