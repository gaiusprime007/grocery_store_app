import 'dart:convert';
import 'package:grocery_store_app/models/products/product_model.dart';

class ProductInventoryModel {
  final int? id;
  final ProductModel? product;
  final int? quantity;
  final int? lowStockAlert;
  final String? updatedAt;

  const ProductInventoryModel({
    this.id,
    this.product,
    this.quantity,
    this.lowStockAlert,
    this.updatedAt,
  });

  /// 🔹 From JSON
  factory ProductInventoryModel.fromJson(Map<String, dynamic> json) {
    return ProductInventoryModel(
      id: json['id'] as int?,

      /// Nested Product
      product: json['product'] != null
          ? ProductModel.fromJson(
              json['product'] as Map<String, dynamic>,
            )
          : null,

      quantity: json['quantity'] as int?,

      /// Sometimes APIs send string → convert safely
      lowStockAlert: json['lowStockAlert'] != null
          ? int.tryParse(json['lowStockAlert'].toString())
          : null,

      updatedAt: json['updatedAt'] as String?,
    );
  }

  /// 🔹 To JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product': product?.toJson(),
      'quantity': quantity,
      'lowStockAlert': lowStockAlert,
      'updatedAt': updatedAt,
    };
  }

  /// 🔹 CopyWith
  ProductInventoryModel copyWith({
    int? id,
    ProductModel? product,
    int? quantity,
    int? lowStockAlert,
    String? updatedAt,
  }) {
    return ProductInventoryModel(
      id: id ?? this.id,
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      lowStockAlert: lowStockAlert ?? this.lowStockAlert,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() => jsonEncode(toJson());
}
