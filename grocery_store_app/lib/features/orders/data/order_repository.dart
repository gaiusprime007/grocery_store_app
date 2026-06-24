import 'package:flutter_api_services/flutter_api_services.dart';

import '../../../constants/api_constants.dart';
import '../../../models/orders/orders_model.dart';

/// Customer order history — `/orders`, `/orders/{id}`.
class OrderRepository {
  OrderRepository({required this.api});

  final ApiClient api;

  List<dynamic> _asList(ApiResponse res) {
    final data = res.data;
    if (data is List) return data;
    if (data is Map<String, dynamic>) {
      final inner = data['data'] ?? data['items'] ?? data['orders'];
      if (inner is List) return inner;
    }
    return const [];
  }

  Future<List<OrdersModel>> fetchOrders() async {
    final res = await api.get(path: ApiConstants.orders);
    return _asList(res)
        .whereType<Map<String, dynamic>>()
        .map(OrdersModel.fromJson)
        .toList();
  }

  Future<OrdersModel> fetchOrder(String id) async {
    final res = await api.get(path: ApiConstants.orderById(id));
    final data = res.data;
    final map = data is Map<String, dynamic>
        ? (data['data'] as Map<String, dynamic>? ?? data)
        : <String, dynamic>{};
    return OrdersModel.fromJson(map);
  }
}
