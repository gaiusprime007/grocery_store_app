import 'package:flutter/material.dart';
import 'package:grocery_store_app/app.dart';
import 'package:grocery_store_app/configs/bindings/cart_bindings.dart';
import 'package:grocery_store_app/configs/bindings/counter_bindings.dart';
import 'package:grocery_store_app/configs/bindings/splash_bindings.dart';
import 'package:grocery_store_app/configs/bindings/store_bindings.dart';

void main() {
  SplashBindings().dependencies();
  StoreBindings().dependencies();
  CartBinding().dependencies();
  CounterBinding().dependencies();
  runApp(const MyApp());
}
