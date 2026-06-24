import 'package:equatable/equatable.dart';

/// Product — `/products`, `/products/{id}`, `/products/admin/all`.
///
/// REWRITTEN to the live API schema:
///   id(string), name, description, price(number), category_id(string),
///   stock(int), image_url.
/// The old model used `int id`, camelCase keys, and invented fields
/// (`supplier`, `isOrganic`, `ratings`, `status`) the API never sends — UI that
/// force-unwrapped those would crash. Convenience getters below derive the
/// display values (e.g. [inStock]) from real fields. (Old version in git.)
class ProductModel extends Equatable {
  final String? id;
  final String? name;
  final String? description;
  final double? price;
  final String? categoryId;
  final int? stock;
  final String? imageUrl;

  const ProductModel({
    this.id,
    this.name,
    this.description,
    this.price,
    this.categoryId,
    this.stock,
    this.imageUrl,
  });

  /// Derived display helpers (replaces the old non-existent `status` field).
  bool get inStock => (stock ?? 0) > 0;
  String get availabilityLabel => inStock ? 'In Stock' : 'Out of Stock';

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id']?.toString(),
      name: json['name'] as String?,
      description: json['description'] as String?,
      price: json['price'] != null ? (json['price'] as num).toDouble() : null,
      categoryId: json['category_id']?.toString(),
      stock: json['stock'] != null ? (json['stock'] as num).toInt() : null,
      imageUrl: json['image_url'] as String?,
    );
  }

  /// Body for create (`POST /products/admin/all`).
  Map<String, dynamic> toCreateJson() => {
    'name': name,
    'description': description,
    'price': price,
    'category_id': categoryId,
    'stock': stock,
    'image_url': imageUrl,
  };

  /// Body for update (`PATCH /products/admin/{id}` — no category_id).
  Map<String, dynamic> toUpdateJson() => {
    if (name != null) 'name': name,
    if (description != null) 'description': description,
    if (price != null) 'price': price,
    if (stock != null) 'stock': stock,
    if (imageUrl != null) 'image_url': imageUrl,
  };

  ProductModel copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    String? categoryId,
    int? stock,
    String? imageUrl,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      categoryId: categoryId ?? this.categoryId,
      stock: stock ?? this.stock,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  @override
  List<Object?> get props => [id, name, description, price, categoryId, stock, imageUrl];
}
