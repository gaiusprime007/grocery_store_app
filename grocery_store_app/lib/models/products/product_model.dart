import 'package:equatable/equatable.dart';

import '../../core/utils/parse.dart';
import 'product_media_model.dart';

/// Product — `/products`, `/products/{id}`, `/products/admin/all`.
///
/// REWRITTEN to the live API schema:
///   id(string), name, description, price(number), category_id(string),
///   stock(int), image_url, unit, farm_name (joined from seller).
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
  final bool isOrganic;
  final String? unit;
  final String? farmName;
  final String? farmPhone;
  final double ratingAvg;
  final int ratingCount;

  /// Full gallery (images + video clips), ordered. `imageUrl` remains the
  /// single cover image for list/card rendering.
  final List<ProductMediaModel> media;

  const ProductModel({
    this.id,
    this.name,
    this.description,
    this.price,
    this.categoryId,
    this.stock,
    this.imageUrl,
    this.isOrganic = false,
    this.unit,
    this.farmName,
    this.farmPhone,
    this.ratingAvg = 0,
    this.ratingCount = 0,
    this.media = const [],
  });

  /// Derived display helpers (replaces the old non-existent `status` field).
  bool get inStock => (stock ?? 0) > 0;
  String get availabilityLabel => inStock ? 'In Stock' : 'Out of Stock';

  /// Whether there's a real rating to show (never fabricate a rating).
  bool get hasRating => ratingCount > 0;

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id']?.toString(),
      name: json['name'] as String?,
      description: json['description'] as String?,
      price: asDouble(json['price']),
      categoryId: json['category_id']?.toString(),
      stock: asInt(json['stock']),
      imageUrl: json['image_url'] as String?,
      isOrganic: json['is_organic'] == true,
      unit: json['unit'] as String?,
      farmName: json['farm_name'] as String?,
      farmPhone: json['farm_phone'] as String?,
      ratingAvg: asDouble(json['rating_avg']) ?? 0,
      ratingCount: asInt(json['rating_count']) ?? 0,
      media: json['media'] is List
          ? (json['media'] as List)
                .whereType<Map<String, dynamic>>()
                .map(ProductMediaModel.fromJson)
                .toList()
          : const [],
    );
  }

  /// Cover image, preferring the explicit `image_url`, else the first image
  /// in the gallery (so a product uploaded with only a gallery still shows).
  String? get coverUrl {
    if (imageUrl != null && imageUrl!.isNotEmpty) return imageUrl;
    for (final m in media) {
      if (!m.isVideo) return m.url;
    }
    return media.isNotEmpty ? media.first.previewUrl : null;
  }

  /// Body for create (`POST /products/admin/all`).
  Map<String, dynamic> toCreateJson() => {
    'name': name,
    'description': description,
    'price': price,
    'category_id': categoryId,
    'stock': stock,
    'image_url': imageUrl,
    'is_organic': isOrganic,
    if (unit != null) 'unit': unit,
    'media': media.map((m) => m.toJson()).toList(),
  };

  /// Body for update (`PATCH /products/admin/{id}` — no category_id).
  Map<String, dynamic> toUpdateJson() => {
    if (name != null) 'name': name,
    if (description != null) 'description': description,
    if (price != null) 'price': price,
    if (stock != null) 'stock': stock,
    if (imageUrl != null) 'image_url': imageUrl,
    if (unit != null) 'unit': unit,
    'is_organic': isOrganic,
    'media': media.map((m) => m.toJson()).toList(),
  };

  ProductModel copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    String? categoryId,
    int? stock,
    String? imageUrl,
    bool? isOrganic,
    String? unit,
    String? farmName,
    String? farmPhone,
    double? ratingAvg,
    int? ratingCount,
    List<ProductMediaModel>? media,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      categoryId: categoryId ?? this.categoryId,
      stock: stock ?? this.stock,
      imageUrl: imageUrl ?? this.imageUrl,
      isOrganic: isOrganic ?? this.isOrganic,
      unit: unit ?? this.unit,
      farmName: farmName ?? this.farmName,
      farmPhone: farmPhone ?? this.farmPhone,
      ratingAvg: ratingAvg ?? this.ratingAvg,
      ratingCount: ratingCount ?? this.ratingCount,
      media: media ?? this.media,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    price,
    categoryId,
    stock,
    imageUrl,
    isOrganic,
    unit,
    farmName,
    farmPhone,
    ratingAvg,
    ratingCount,
    media,
  ];
}
