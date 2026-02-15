import 'package:grocery_store_app/models/cart/cart_model.dart';
import 'package:grocery_store_app/models/products/product_model.dart';

class CartItemsModel {
  final int? id;
  final CartModel? cart;
  final ProductModel? product;
  final int quantity;
  final double price;

  const CartItemsModel({
    this.id,
    this.cart,
    required this.price,
    this.product,
    required this.quantity,
  });

  // Calculate total price
  double get totalPrice => price * quantity;

  // Convert to JOSN
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cart_id': cart?.id,
      'product_id': product?.id,
      'quantity': quantity,
      'price': price,
    };
  }

  factory CartItemsModel.fromJson(Map<String, dynamic> json) {
    return CartItemsModel(
      id: json['id'] as int?,
      quantity: json['quantity'] ?? 1,
      price: (json['price'] as num).toDouble(),
      // If cart is not empty, return cart items or else null
      cart: json['cart'] != null ? CartModel.fromJson(json['cart']) : null,
      product: json['product'] != null ? ProductModel.fromJson(json['product']) : null,
    );
  }


  // Copywith
  CartItemsModel copywith({
   int? id,
 CartModel? cart,
  ProductModel? product,
  int? quantity,
  double? price,
  }) {
    return CartItemsModel(
      id: id ?? this.id,
      cart: cart ?? this.cart,
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
    

    );
  }
  
}
