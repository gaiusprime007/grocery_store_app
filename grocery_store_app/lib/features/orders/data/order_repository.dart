import 'package:flutter_api_services/flutter_api_services.dart';

import '../../../constants/api_constants.dart';
import '../../../models/orders/order_detail_model.dart';
import '../../../models/orders/orders_model.dart';

/// Customer order history — `/orders`, `/orders/{id}`.
class OrderRepository {
  OrderRepository({required this.api});

  final ApiClient api;

  Future<({String reference, String url})> initializePayment(String orderId) async {
    final res = await api.post(path: '/payments/initialize', body: {'order_id': orderId});
    final body = res.asMap;
    final data = body['data'] as Map<String, dynamic>;
    return (reference: data['reference'] as String, url: data['authorization_url'] as String);
  }

  Future<bool> verifyPayment(String reference) async {
    final res = await api.post(path: '/payments/verify', body: {'reference': reference});
    return res.asMap['success'] == true;
  }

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
    return _asList(
      res,
    ).whereType<Map<String, dynamic>>().map(OrdersModel.fromJson).toList();
  }

  /// `GET /orders/{id}` returns `{ order: {...}, items: [...] }` — merge them
  /// into the flat shape [OrdersModel.fromJson] expects.
  ///
  /// [asSeller] switches to the admin/farm endpoint. The customer route is
  /// scoped to `orders.user_id`, so a farm viewing an order it sold (but did
  /// not buy) gets a 404 from it — farms must use `/orders/admin/{id}`.
  Future<OrdersModel> fetchOrder(String id, {bool asSeller = false}) async =>
      (await fetchOrderDetail(id, asSeller: asSeller)).order;

  /// The full detail payload, including the blocks that are specific to the
  /// caller's role — a payment summary and farm info for a customer, customer
  /// contact and the delivery address for a farm. The backend decides which
  /// of those it returns; the app just renders what arrives.
  Future<OrderDetail> fetchOrderDetail(
    String id, {
    bool asSeller = false,
  }) async {
    final res = await api.get(
      path: asSeller
          ? ApiConstants.adminOrderById(id)
          : ApiConstants.orderById(id),
    );
    final data = res.data;
    if (data is! Map<String, dynamic>) {
      return const OrderDetail(order: OrdersModel());
    }
    return OrderDetail.fromJson(data);
  }

  /// Cancel an order the customer placed.
  ///
  /// Allowed only while the farm hasn't confirmed it — the server owns that
  /// rule and answers 409 otherwise, so the failure message is the one it
  /// gives rather than anything guessed here.
  Future<void> cancelOrder(String id) =>
      api.patch(path: ApiConstants.cancelOrder(id), body: const {});
}
