import 'package:equatable/equatable.dart';

import '../products/product_model.dart';

/// Order line item. REWRITTEN: string ids + snake_case, decoupled from the
/// circular `OrdersModel` reference. (Old version in git.)
class OrderItemsModel extends Equatable {
  final String? id;
  final String? productId;
  final int quantity;
  final double price; // price at time of purchase
  final ProductModel? product;

  const OrderItemsModel({
    this.id,
    this.productId,
    this.quantity = 1,
    this.price = 0,
    this.product,
  });

  double get lineTotal => price * quantity;
  String get name => product?.name ?? 'Item';

  factory OrderItemsModel.fromJson(Map<String, dynamic> json) {
    return OrderItemsModel(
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

  @override
  List<Object?> get props => [id, productId, quantity, price];
}
