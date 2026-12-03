import 'package:equatable/equatable.dart';
import '../../core/utils/parse.dart';

import 'product_model.dart';

/// Inventory record — `/inventory/admin`, `/inventory/admin/{productId}`.
///
/// REWRITTEN to string ids + snake_case. The API tracks stock per product;
/// adjustments are applied via PATCH `{ adjustment, reason }`. (Old version
/// in git.)
class ProductInventoryModel extends Equatable {
  final String? id;
  final String? productId;
  final int quantity;
  final String? updatedAt;
  final ProductModel? product;

  /// Flat product name — `/inventory/admin` returns `product_name` from a join
  /// rather than a nested product object. Without this the UI fell back to
  /// showing the raw product UUID.
  final String? flatName;

  /// Quantity at or below which this item counts as running low.
  final int lowStockAlert;

  const ProductInventoryModel({
    this.id,
    this.productId,
    this.quantity = 0,
    this.updatedAt,
    this.product,
    this.flatName,
    this.lowStockAlert = 5,
  });

  /// Used for optimistic stock changes: the tapped tile updates immediately
  /// and only rolls back if the request fails.
  ProductInventoryModel copyWith({int? quantity}) => ProductInventoryModel(
    id: id,
    productId: productId,
    quantity: quantity ?? this.quantity,
    updatedAt: updatedAt,
    product: product,
    flatName: flatName,
    lowStockAlert: lowStockAlert,
  );

  factory ProductInventoryModel.fromJson(Map<String, dynamic> json) {
    return ProductInventoryModel(
      id: json['id']?.toString(),
      productId: (json['product_id'] ?? json['product']?['id'])?.toString(),
      quantity: asInt(json['quantity']) ?? 0,
      updatedAt: json['updated_at'] as String?,
      product: json['product'] is Map<String, dynamic>
          ? ProductModel.fromJson(json['product'] as Map<String, dynamic>)
          : null,
      flatName: json['product_name'] as String?,
      lowStockAlert: asInt(json['low_stock_alert']) ?? 5,
    );
  }

  String get name => product?.name ?? flatName ?? productId ?? '—';

  bool get isOut => quantity <= 0;
  bool get isLow => !isOut && quantity <= lowStockAlert;

  @override
  List<Object?> get props =>
      [id, productId, quantity, updatedAt, flatName, lowStockAlert];
}
