import 'package:equatable/equatable.dart';

import '../../core/utils/parse.dart';
import '../products/product_model.dart';

/// Order line item. REWRITTEN: string ids + snake_case, decoupled from the
/// circular `OrdersModel` reference. (Old version in git.)
class OrderItemsModel extends Equatable {
  final String? id;
  final String? productId;
  final int quantity;
  final double price; // price at time of purchase
  final ProductModel? product;
  final String? flatName;

  /// Supplier (farm) info — present on order-detail responses.
  final String? sellerName;
  final String? sellerRegion;
  final String? sellerCity;
  final String? sellerStreet;

  const OrderItemsModel({
    this.id,
    this.productId,
    this.quantity = 1,
    this.price = 0,
    this.product,
    this.flatName,
    this.sellerName,
    this.sellerRegion,
    this.sellerCity,
    this.sellerStreet,
  });

  double get lineTotal => price * quantity;
  String get name => product?.name ?? flatName ?? 'Item';

  /// Best-effort supplier location — street+city if known, else just the region.
  String? get sellerLocation {
    final specific = [
      sellerStreet,
      sellerCity,
    ].where((e) => e != null && e.isNotEmpty).join(', ');
    if (specific.isNotEmpty) return specific;
    return sellerRegion;
  }

  factory OrderItemsModel.fromJson(Map<String, dynamic> json) {
    return OrderItemsModel(
      id: json['id']?.toString(),
      productId: (json['product_id'] ?? json['product']?['id'])?.toString(),
      quantity: asInt(json['quantity']) ?? 1,
      price: asDouble(json['price']) ?? 0,
      product: json['product'] is Map<String, dynamic>
          ? ProductModel.fromJson(json['product'] as Map<String, dynamic>)
          : null,
      flatName: json['name'] as String?,
      sellerName: json['seller_name'] as String?,
      sellerRegion: json['seller_region'] as String?,
      sellerCity: json['seller_city'] as String?,
      sellerStreet: json['seller_street'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'product_id': productId,
    'quantity': quantity,
    'price': price,
  };

  @override
  List<Object?> get props => [id, productId, quantity, price, sellerName];
}
