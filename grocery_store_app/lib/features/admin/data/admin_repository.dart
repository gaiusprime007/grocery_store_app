import 'package:flutter_api_services/flutter_api_services.dart';

import '../../../constants/api_constants.dart';
import '../../../models/orders/orders_model.dart';
import '../../../models/products/category_model.dart';
import '../../../models/products/product_inventory.dart';
import '../../../models/products/product_model.dart';

/// All admin / farm-store-owner operations. Backed by the `*/admin/*` and
/// category endpoints. Every call requires an admin JWT.
class AdminRepository {
  AdminRepository({required this.api});

  final ApiClient api;

  List<dynamic> _asList(ApiResponse res, [List<String> keys = const []]) {
    final data = res.data;
    if (data is List) return data;
    if (data is Map<String, dynamic>) {
      for (final k in ['data', 'items', ...keys]) {
        if (data[k] is List) return data[k] as List;
      }
    }
    return const [];
  }

  // ─── Products ────────────────────────────────────────────────────────────
  Future<List<ProductModel>> fetchProducts() async {
    final res = await api.get(path: ApiConstants.adminProducts);
    return _asList(res, [
      'products',
    ]).whereType<Map<String, dynamic>>().map(ProductModel.fromJson).toList();
  }

  Future<void> createProduct(ProductModel product) => api.post(
    path: ApiConstants.adminProductCreate,
    body: product.toCreateJson(),
  );

  Future<void> updateProduct(String id, ProductModel product) => api.patch(
    path: ApiConstants.adminProductById(id),
    body: product.toUpdateJson(),
  );

  Future<void> deleteProduct(String id) =>
      api.delete(path: ApiConstants.adminProductById(id));

  // ─── Categories ────────────────────────────────────────────────────────
  Future<List<CategoryModel>> fetchCategories() async {
    final res = await api.get(path: ApiConstants.categories);
    return _asList(res, [
      'categories',
    ]).whereType<Map<String, dynamic>>().map(CategoryModel.fromJson).toList();
  }

  Future<void> createCategory(CategoryModel category) =>
      api.post(path: ApiConstants.categories, body: category.toJson());

  Future<void> updateCategory(String id, CategoryModel category) => api.patch(
    path: ApiConstants.adminCategoryById(id),
    body: category.toJson(),
  );

  Future<void> deleteCategory(String id) =>
      api.delete(path: ApiConstants.adminCategoryById(id));

  // ─── Inventory ─────────────────────────────────────────────────────────
  Future<List<ProductInventoryModel>> fetchInventory() async {
    final res = await api.get(path: ApiConstants.adminInventory);
    return _asList(res, ['inventory'])
        .whereType<Map<String, dynamic>>()
        .map(ProductInventoryModel.fromJson)
        .toList();
  }

  /// Set absolute stock for a product (`POST /inventory/admin`).
  Future<void> setStock({required String productId, required int quantity}) =>
      api.post(
        path: ApiConstants.adminInventory,
        body: {'product_id': productId, 'quantity': quantity},
      );

  /// Relative adjustment (`PATCH /inventory/admin/{productId}/adjust`).
  ///
  /// The backend field is `delta`; sending `adjustment` was rejected as a
  /// missing number even once the path was right.
  Future<void> adjustStock({
    required String productId,
    required int adjustment,
    String? reason,
  }) => api.patch(
    path: ApiConstants.adminInventoryAdjust(productId),
    body: {
      'delta': adjustment,
      if (reason != null && reason.isNotEmpty) 'reason': reason,
    },
  );

  // ─── Orders ──────────────────────────────────────────────────────────────
  Future<List<OrdersModel>> fetchOrders() async {
    final res = await api.get(path: ApiConstants.adminOrders);
    return _asList(res, [
      'orders',
    ]).whereType<Map<String, dynamic>>().map(OrdersModel.fromJson).toList();
  }

  Future<void> updateOrderStatus(String id, OrderStatus status) => api.patch(
    path: ApiConstants.adminOrderStatus(id),
    body: {'status': status.api},
  );
}
