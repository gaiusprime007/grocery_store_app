import 'package:equatable/equatable.dart';
import '../../core/utils/parse.dart';

import 'cart_items_model.dart';

/// Cart — `GET /cart`. The spec defines the line-item shape; the cart envelope
/// shape isn't fully specified, so we parse defensively: items may live under
/// `items`, `cart_items`, or be the top-level list. Totals are derived if the
/// backend doesn't send them. (Old version coupled to UserModel; in git.)
class CartModel extends Equatable {
  final String? id;
  final List<CartItemsModel> items;
  final double? totalAmount;

  const CartModel({this.id, this.items = const [], this.totalAmount});

  bool get isEmpty => items.isEmpty;
  int get itemCount => items.fold(0, (sum, i) => sum + i.quantity);

  /// Sum of line totals; prefer the server total when present.
  double get subtotal =>
      totalAmount ?? items.fold(0.0, (sum, i) => sum + i.lineTotal);

  factory CartModel.fromJson(dynamic json) {
    // Top-level list response.
    if (json is List) {
      return CartModel(items: _parseItems(json));
    }
    final map = json as Map<String, dynamic>;
    final rawItems = map['items'] ?? map['cart_items'] ?? map['data'];
    return CartModel(
      id: map['id']?.toString(),
      items: _parseItems(rawItems),
      // NUMERIC columns arrive as strings — parse tolerantly.
      //   totalAmount: (map['total_amount'] as num?)?.toDouble(),
      totalAmount: asDouble(map['total_amount']),
    );
  }

  static List<CartItemsModel> _parseItems(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(CartItemsModel.fromJson)
        .toList();
  }

  CartModel copyWith({
    String? id,
    List<CartItemsModel>? items,
    double? totalAmount,
  }) {
    return CartModel(
      id: id ?? this.id,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
    );
  }

  @override
  List<Object?> get props => [id, items, totalAmount];
}
