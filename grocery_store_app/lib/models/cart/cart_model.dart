import 'dart:convert';

import 'package:grocery_store_app/models/auth_model/user_model.dart';

class CartModel {
  final int? id;
  final UserModel? userId;
  final String? status;

  const CartModel({this.id, this.status, this.userId});

  // Convert to JSon
  Map<String, dynamic> toJson() {
    return {'id': id, 'user_i': userId?.toJson(), 'status': status};
  }

  // Convert from Json
  factory CartModel.fromJson(Map<String, dynamic> json) {
    return CartModel(
      id: json['id'] as int?,
      status: json['status'] as String?,
      userId: json['user'] != null
          ? UserModel.fromJson(json['user'] as Map<String, dynamic>)
          : null,
    );
  }

  CartModel copyWith({int? id, String? status, UserModel? userId}) {
    return CartModel(
      id: id ?? this.id,
      status: status ?? this.status,
      userId: userId ?? this.userId,
    );
  }

  @override
  String toString() => jsonEncode(toJson());
}
