import 'package:flutter_api_services/flutter_api_services.dart';

import '../../../constants/api_constants.dart';
import '../../../models/cart/cart_model.dart';

/// Cart data — `/cart` and `/cart/items`. All endpoints require auth.
class CartRepository {
  CartRepository({required this.api});

  final ApiClient api;

  Future<CartModel> getCart() async {
    final res = await api.get(path: ApiConstants.cart);
    return CartModel.fromJson(res.data);
  }

  Future<CartModel> addItem({
    required String productId,
    int quantity = 1,
  }) async {
    await api.post(
      path: ApiConstants.cartItems,
      body: {'product_id': productId, 'quantity': quantity},
    );
    return getCart();
  }

  Future<CartModel> updateItem({
    required String itemId,
    required int quantity,
  }) async {
    await api.patch(
      path: ApiConstants.cartItem(itemId),
      body: {'quantity': quantity},
    );
    return getCart();
  }

  Future<CartModel> removeItem(String itemId) async {
    await api.delete(path: ApiConstants.cartItem(itemId));
    return getCart();
  }
}
