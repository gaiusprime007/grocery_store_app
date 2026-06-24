import 'package:flutter_api_services/flutter_api_services.dart';

import '../../../constants/api_constants.dart';
import '../../../models/orders/address_model.dart';

/// Delivery addresses — `/addresses` (+ `/{id}`, `/{id}/default`).
class AddressRepository {
  AddressRepository({required this.api});

  final ApiClient api;

  List<dynamic> _asList(ApiResponse res) {
    final data = res.data;
    if (data is List) return data;
    if (data is Map<String, dynamic>) {
      final inner = data['data'] ?? data['items'] ?? data['addresses'];
      if (inner is List) return inner;
    }
    return const [];
  }

  Future<List<AddressModel>> fetchAddresses() async {
    final res = await api.get(path: ApiConstants.addresses);
    return _asList(res)
        .whereType<Map<String, dynamic>>()
        .map(AddressModel.fromJson)
        .toList();
  }

  Future<void> addAddress(AddressModel address) =>
      api.post(path: ApiConstants.addresses, body: address.toJson());

  Future<void> updateAddress(String id, AddressModel address) =>
      api.patch(path: ApiConstants.addressById(id), body: address.toJson());

  Future<void> deleteAddress(String id) =>
      api.delete(path: ApiConstants.addressById(id));

  Future<void> setDefault(String id) =>
      api.patch(path: ApiConstants.addressDefault(id));
}
