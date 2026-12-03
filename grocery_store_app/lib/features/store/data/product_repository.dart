import 'package:flutter_api_services/flutter_api_services.dart';
import '../../../models/delivery/delivery_zone.dart';

import '../../../constants/api_constants.dart';
import '../../../core/config/app_config.dart';
import '../../../core/storage/local_store.dart';
import '../../../models/products/category_model.dart';
import '../../../models/products/product_model.dart';

/// Catalogue data — products & categories. Offline-first: serves a cached copy
/// instantly, then revalidates from the network.
class ProductRepository {
  ProductRepository({required this.api, required this.store});

  final ApiClient api;
  final LocalStore store;

  List<dynamic> _asListPayload(ApiResponse res) {
    final data = res.data;
    if (data is List) return data;
    if (data is Map<String, dynamic>) {
      final inner =
          data['products'] ??
          data['categories'] ??
          data['data'] ??
          data['items'];
      if (inner is List) return inner;
    }
    return const [];
  }

  /// Products, optionally filtered by [categoryId], with pagination.
  Future<List<ProductModel>> fetchProducts({
    String? categoryId,
    int page = 1,
    int limit = 20,
    bool useCache = true,
  }) async {
    final isFirstUnfiltered = page == 1 && categoryId == null;
    try {
      final res = await api.get(
        path: ApiConstants.products,
        requiresAuth: false,
        queryParams: {
          if (categoryId != null) 'category_id': categoryId,
          'page': '$page',
          'limit': '$limit',
        },
      );
      final products = _asListPayload(
        res,
      ).whereType<Map<String, dynamic>>().map(ProductModel.fromJson).toList();
      if (isFirstUnfiltered) {
        await store.cacheJson(
          CacheKeys.products,
          products.map((p) => p.toCreateJson()..['id'] = p.id).toList(),
        );
      }
      return products;
    } on ApiException {
      if (useCache && isFirstUnfiltered) {
        final cached = store.readJson(
          CacheKeys.products,
          ttl: AppConfig.catalogueCacheTtl,
        );
        if (cached is List) {
          return cached
              .whereType<Map<String, dynamic>>()
              .map(ProductModel.fromJson)
              .toList();
        }
      }
      rethrow;
    }
  }

  /// The product, plus whether its farm delivers to the signed-in customer's
  /// address. `delivery` is null when signed out — the page then shows no
  /// tag at all rather than claiming availability it can't know.
  ///
  /// `requiresAuth` is false so the page still works signed out; the backend
  /// reads the token when one is present and returns the tag then.
  Future<({ProductModel product, DeliveryTag? delivery})> fetchProductWithDelivery(
    String id,
  ) async {
    final res = await api.get(path: ApiConstants.productById(id));
    final data = res.data;
    final map = data is Map<String, dynamic>
        ? (data['product'] as Map<String, dynamic>? ??
              data['data'] as Map<String, dynamic>? ??
              data)
        : <String, dynamic>{};
    final raw = data is Map<String, dynamic> ? data['delivery'] : null;
    return (
      product: ProductModel.fromJson(map),
      delivery: raw is Map<String, dynamic> ? DeliveryTag.fromJson(raw) : null,
    );
  }

  Future<ProductModel> fetchProduct(String id) async {
    final res = await api.get(
      path: ApiConstants.productById(id),
      requiresAuth: false,
    );
    final data = res.data;
    final map = data is Map<String, dynamic>
        ? (data['product'] as Map<String, dynamic>? ??
              data['data'] as Map<String, dynamic>? ??
              data)
        : <String, dynamic>{};
    return ProductModel.fromJson(map);
  }

  Future<List<CategoryModel>> fetchCategories({bool useCache = true}) async {
    try {
      final res = await api.get(
        path: ApiConstants.categories,
        requiresAuth: false,
      );
      final categories = _asListPayload(
        res,
      ).whereType<Map<String, dynamic>>().map(CategoryModel.fromJson).toList();
      await store.cacheJson(
        CacheKeys.categories,
        categories.map((c) => c.toJson()).toList(),
      );
      return categories;
    } on ApiException {
      if (useCache) {
        final cached = store.readJson(
          CacheKeys.categories,
          ttl: AppConfig.catalogueCacheTtl,
        );
        if (cached is List) {
          return cached
              .whereType<Map<String, dynamic>>()
              .map(CategoryModel.fromJson)
              .toList();
        }
      }
      rethrow;
    }
  }
}
