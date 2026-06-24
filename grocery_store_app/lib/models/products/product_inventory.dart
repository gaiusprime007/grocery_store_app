import 'package:equatable/equatable.dart';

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

  const ProductInventoryModel({
    this.id,
    this.productId,
    this.quantity = 0,
    this.updatedAt,
    this.product,
  });

  factory ProductInventoryModel.fromJson(Map<String, dynamic> json) {
    return ProductInventoryModel(
      id: json['id']?.toString(),
      productId: (json['product_id'] ?? json['product']?['id'])?.toString(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      updatedAt: json['updated_at'] as String?,
      product: json['product'] is Map<String, dynamic>
          ? ProductModel.fromJson(json['product'] as Map<String, dynamic>)
          : null,
    );
  }

  String get name => product?.name ?? productId ?? '—';

  @override
  List<Object?> get props => [id, productId, quantity, updatedAt];
}
