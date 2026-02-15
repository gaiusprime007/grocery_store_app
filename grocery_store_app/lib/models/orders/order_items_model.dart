import 'dart:convert';
import 'package:grocery_store_app/models/orders/orders_model.dart';
import 'package:grocery_store_app/models/products/product_model.dart';

class OrderItemsModel {
  final int? id;
  final OrdersModel? order;
  final ProductModel? product;
  final int? quantity;
  final double? price; // price at time of purchase

  const OrderItemsModel({
    this.id,
    this.order,
    this.product,
    this.quantity,
    this.price,
  });

  /// 🔹 From JSON
  factory OrderItemsModel.fromJson(Map<String, dynamic> json) {
    return OrderItemsModel(
      id: json['id'] as int?,

      order: json['order'] != null
          ? OrdersModel.fromJson(
              json['order'] as Map<String, dynamic>,
            )
          : null,

      product: json['product'] != null
          ? ProductModel.fromJson(
              json['product'] as Map<String, dynamic>,
            )
          : null,

      quantity: json['quantity'] != null
          ? int.tryParse(json['quantity'].toString())
          : null,

      price: json['price'] != null
          ? double.tryParse(json['price'].toString())
          : null,
    );
  }

  /// 🔹 To JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order': order?.toJson(),
      'product': product?.toJson(),
      'quantity': quantity,
      'price': price,
    };
  }

  /// 🔹 CopyWith
  OrderItemsModel copyWith({
    int? id,
    OrdersModel? order,
    ProductModel? product,
    int? quantity,
    double? price,
  }) {
    return OrderItemsModel(
      id: id ?? this.id,
      order: order ?? this.order,
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
    );
  }

  @override
  String toString() => jsonEncode(toJson());
}
