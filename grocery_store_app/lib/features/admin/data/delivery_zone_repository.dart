import 'package:flutter_api_services/flutter_api_services.dart';

import '../../../constants/api_constants.dart';
import '../../../models/delivery/delivery_zone.dart';

/// A farm's delivery areas — `/delivery/zones`, plus the canonical region list.
class DeliveryZoneRepository {
  DeliveryZoneRepository({required this.api});

  final ApiClient api;

  List<dynamic> _asList(ApiResponse res) {
    final data = res.data;
    if (data is List) return data;
    if (data is Map<String, dynamic>) {
      final inner = data['data'] ?? data['zones'] ?? data['regions'];
      if (inner is List) return inner;
    }
    return const [];
  }

  Future<List<Region>> regions() async {
    final res = await api.get(path: ApiConstants.deliveryRegions);
    return _asList(
      res,
    ).whereType<Map<String, dynamic>>().map(Region.fromJson).toList();
  }

  Future<List<DeliveryZone>> list() async {
    final res = await api.get(path: ApiConstants.deliveryZones);
    return _asList(
      res,
    ).whereType<Map<String, dynamic>>().map(DeliveryZone.fromJson).toList();
  }

  /// Adds an area, or re-prices it if the farm already covers it — the
  /// backend upserts on (farm, region, city).
  Future<DeliveryZone> save({
    required String region,
    String? city,
    required double fee,
  }) async {
    final res = await api.post(
      path: ApiConstants.deliveryZones,
      body: {
        'region': region,
        if (city != null && city.trim().isNotEmpty) 'city': city.trim(),
        'fee': fee,
      },
    );
    final data = res.asMap;
    final map = data['data'] as Map<String, dynamic>? ?? data;
    return DeliveryZone.fromJson(map);
  }

  Future<void> remove(String id) =>
      api.delete(path: ApiConstants.deliveryZoneById(id));
}
