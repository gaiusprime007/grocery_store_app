import 'dart:convert';

import 'package:grocery_store_app/models/cart/cart_model.dart';
import 'package:grocery_store_app/models/auth_model/user_model.dart';
import 'package:grocery_store_app/models/orders/address_model.dart';

class OrdersModel {
  final int? id;
  final UserModel? user;
  final CartModel? cart;
  final AddressModel? address;

  final String? status; // pending, paid, shipped, delivered

  final double? subtotal;
  final double? deliveryFee;
  final double? totalAmount;

  final String? createdAt;

  const OrdersModel({
    this.id,
    this.user,
    this.cart,
    this.address,
    this.status,
    this.subtotal,
    this.deliveryFee,
    this.totalAmount,
    this.createdAt,
  });

  /// 🔹 From JSON
  factory OrdersModel.fromJson(Map<String, dynamic> json) {
    return OrdersModel(
      id: json['id'] as int?,

      user: json['user'] != null
          ? UserModel.fromJson(json['user'])
          : null,

      cart: json['cart'] != null
          ? CartModel.fromJson(json['cart'])
          : null,

      address: json['address'] != null
          ? AddressModel.fromJson(json['address'])
          : null,

      status: json['status'] as String?,

      subtotal: json['subtotal'] != null
          ? double.tryParse(json['subtotal'].toString())
          : null,

      deliveryFee: json['deliveryFee'] != null
          ? double.tryParse(json['deliveryFee'].toString())
          : null,

      totalAmount: json['totalAmount'] != null
          ? double.tryParse(json['totalAmount'].toString())
          : null,

      createdAt: json['createdAt'] as String?,
    );
  }

  /// 🔹 To JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user': user?.toJson(),
      'cart': cart?.toJson(),
      'address': address?.toJson(),
      'status': status,
      'subtotal': subtotal,
      'deliveryFee': deliveryFee,
      'totalAmount': totalAmount,
      'createdAt': createdAt,
    };
  }

  /// 🔹 CopyWith
  OrdersModel copyWith({
    int? id,
    UserModel? user,
    CartModel? cart,
    AddressModel? address,
    String? status,
    double? subtotal,
    double? deliveryFee,
    double? totalAmount,
    String? createdAt,
  }) {
    return OrdersModel(
      id: id ?? this.id,
      user: user ?? this.user,
      cart: cart ?? this.cart,
      address: address ?? this.address,
      status: status ?? this.status,
      subtotal: subtotal ?? this.subtotal,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      totalAmount: totalAmount ?? this.totalAmount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() => jsonEncode(toJson());
}
