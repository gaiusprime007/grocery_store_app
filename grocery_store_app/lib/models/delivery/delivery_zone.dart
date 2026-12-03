import 'package:equatable/equatable.dart';

import '../../core/utils/parse.dart';

/// One area a farm delivers to, and what it charges there.
///
/// Zones are **coverage**: once a farm has any zone, an address matching none
/// of them is somewhere it doesn't deliver — those items can't be ordered
/// there and no delivery is charged.
class DeliveryZone extends Equatable {
  final String id;
  final String region;

  /// null means the whole region. A city zone takes precedence over the
  /// region-wide price.
  final String? city;
  final double fee;

  const DeliveryZone({
    required this.id,
    required this.region,
    this.city,
    required this.fee,
  });

  factory DeliveryZone.fromJson(Map<String, dynamic> json) => DeliveryZone(
    id: json['id']?.toString() ?? '',
    region: json['region']?.toString() ?? '',
    city: (json['city'] as String?)?.trim().isEmpty ?? true
        ? null
        : json['city'] as String?,
    // NUMERIC arrives from Postgres as a string.
    fee: asDouble(json['fee']) ?? 0,
  );

  /// "East Legon, Greater Accra" or "Greater Accra (whole region)".
  String get label =>
      city == null ? '$region (whole region)' : '$city, $region';

  @override
  List<Object?> get props => [id, region, city, fee];
}

/// A Ghana administrative region, from the backend's canonical list.
class Region extends Equatable {
  final String code;
  final String name;
  const Region({required this.code, required this.name});

  factory Region.fromJson(Map<String, dynamic> json) => Region(
    code: json['code']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
  );

  @override
  List<Object?> get props => [code, name];
}

/// Whether a farm delivers to a given address, and for how much.
/// Returned alongside a product so the page can show a delivery tag.
class DeliveryTag extends Equatable {
  final bool available;
  final double fee;
  final String? city;
  final String? region;

  const DeliveryTag({
    required this.available,
    required this.fee,
    this.city,
    this.region,
  });

  factory DeliveryTag.fromJson(Map<String, dynamic> json) => DeliveryTag(
    available: json['available'] == true,
    // Unavailable means the item can't be sent there, so there's nothing
    // to charge — the backend sends 0.
    fee: asDouble(json['fee']) ?? 0,
    city: json['city'] as String?,
    region: json['region'] as String?,
  );

  /// "East Legon" / "Greater Accra" — wherever the tag was judged against.
  String get place => [city, region].whereType<String>().join(', ');

  @override
  List<Object?> get props => [available, fee, city, region];
}
