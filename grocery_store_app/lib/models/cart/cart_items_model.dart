import 'package:equatable/equatable.dart';

import '../products/product_model.dart';

/// Cart line item — `/cart` items and `POST /cart/items`.
///
/// REWRITTEN to API schema: `{ id, product_id, quantity, price }` with optional
/// embedded `product` (the catalogue object) for rendering. (Old `int id` +
/// `CartModel cart` reference removed; in git.)
class CartItemsModel extends Equatable {
  final String? id;
  final String? productId;
  final int quantity;
  final double price;
  final ProductModel? product;

  const CartItemsModel({
    this.id,
    this.productId,
    required this.quantity,
    required this.price,
    this.product,
  });

  double get lineTotal => price * quantity;

  /// Best-effort display name/image, falling back to the embedded product.
  String get name => product?.name ?? 'Item';
  String? get imageUrl => product?.imageUrl;

  factory CartItemsModel.fromJson(Map<String, dynamic> json) {
    return CartItemsModel(
      id: json['id']?.toString(),
      productId: (json['product_id'] ?? json['product']?['id'])?.toString(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      price: (json['price'] as num?)?.toDouble() ?? 0,
      product: json['product'] is Map<String, dynamic>
          ? ProductModel.fromJson(json['product'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'product_id': productId,
    'quantity': quantity,
    'price': price,
  };

  CartItemsModel copyWith({
    String? id,
    String? productId,
    int? quantity,
    double? price,
    ProductModel? product,
  }) {
    return CartItemsModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      product: product ?? this.product,
    );
  }

  @override
  List<Object?> get props => [id, productId, quantity, price];
}
