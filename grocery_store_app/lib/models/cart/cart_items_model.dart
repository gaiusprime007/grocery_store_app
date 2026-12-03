import 'package:equatable/equatable.dart';

import '../../core/utils/parse.dart';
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

  /// Flat name/image the backend sends on cart rows (fallback to embedded product).
  final String? flatName;
  final String? flatImage;
  final String? farmName;

  const CartItemsModel({
    this.id,
    this.productId,
    required this.quantity,
    required this.price,
    this.product,
    this.flatName,
    this.flatImage,
    this.farmName,
  });

  double get lineTotal => price * quantity;

  /// Best-effort display name/image, falling back to the embedded product.
  String get name => product?.name ?? flatName ?? 'Item';
  String? get imageUrl => product?.imageUrl ?? flatImage;

  factory CartItemsModel.fromJson(Map<String, dynamic> json) {
    return CartItemsModel(
      // Backend cart rows key the line-item id as `cart_item_id`.
      id: (json['cart_item_id'] ?? json['id'])?.toString(),
      productId: (json['product_id'] ?? json['product']?['id'])?.toString(),
      quantity: asInt(json['quantity']) ?? 1,
      price: asDouble(json['price']) ?? 0,
      product: json['product'] is Map<String, dynamic>
          ? ProductModel.fromJson(json['product'] as Map<String, dynamic>)
          : null,
      flatName: json['name'] as String?,
      flatImage: json['image_url'] as String?,
      farmName: json['farm_name'] as String?,
    );
  }

  // (copyWith keeps flat fields.)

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
      flatName: flatName,
      flatImage: flatImage,
      farmName: farmName,
    );
  }

  @override
  List<Object?> get props => [id, productId, quantity, price];
}
