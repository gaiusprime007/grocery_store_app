import 'dart:convert';

import 'package:grocery_store_app/models/products/category_model.dart';

class ProductModel {
  final int? id;
  final CategoryModel? category;
  final String? name;
  final String? supplier; //Add to API
  final String? description;
  final double? price;
  final double? discountPrice;
  final String? unit;
  final String? imageUrl;
  final String? status;
  final bool? isActive;
  final bool? isOrganic;
  final bool? isFavorite;
  final double? ratings;

  const ProductModel({
    this.id,
    this.category,
    this.name,
    this.supplier,
    this.description,
    this.status,
    this.price,
    this.discountPrice,
    this.ratings,
    this.unit,
    this.imageUrl,
    this.isActive,
    this.isFavorite,
    this.isOrganic,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as int?,
      name: json['name'] as String?,
      supplier: json['supplier'] as String?,
      description: json['description'] as String?,
      status: json['status'] as String?,
      unit: json['unit'] as String?,
      imageUrl: json['imageUrl'] as String?,

      // Nested category
      category: json['category'] !=null ?
      CategoryModel.fromJson(json['category'] as Map<String, dynamic>) : null,

      // Number safe conversion
      price: json['price'] != null ? (json['price'] as num).toDouble() : null,
      discountPrice: json['discount_price'] != null ? (json['discount_price'] as num).toDouble() : null,
      ratings: json['ratings'] != null ? (json['ratings'] as num).toDouble() : null,

      // Bool,
      isFavorite: json['isFavorite'] as bool?,
      isOrganic: json['isOrganic'] as bool?,
      isActive: json['isActive'] as bool?
    );
  }


  // To Json
   Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'supplier': supplier,
      'description': description,
      'status': status,
      'unit': unit,
      'imageUrl': imageUrl,
      'price': price,
      'discountPrice': discountPrice,
      'ratings': ratings,
      'isActive': isActive,
      'isOrganic': isOrganic,
      'isFavorite': isFavorite,
      'category': category?.toJson(),
    };
  }

  // Copywhith
  ProductModel copyWith({
    int? id,
    CategoryModel? category,
    String? name,
    String? supplier,
    String? description,
    String? status,
    double? price,
    double? discountPrice,
    double? ratings,
    String? unit,
    String? imageUrl,
    bool? isActive,
    bool? isOrganic,
    bool? isFavorite,
  }) {
    return ProductModel(
      id: id ?? this.id,
      category: category ?? this.category,
      name: name ?? this.name,
      supplier: supplier ?? this.supplier,
      description: description ?? this.description,
      status: status ?? this.status,
      price: price ?? this.price,
      discountPrice: discountPrice ?? this.discountPrice,
      ratings: ratings ?? this.ratings,
      unit: unit ?? this.unit,
      imageUrl: imageUrl ?? this.imageUrl,
      isActive: isActive ?? this.isActive,
      isOrganic: isOrganic ?? this.isOrganic,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  @override
  String toString() => jsonEncode(toJson());
}
