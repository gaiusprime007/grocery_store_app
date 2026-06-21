import 'package:flutter/material.dart';
import 'package:flutter_api_services/flutter_api_services.dart';
import 'package:grocery_store_app/app.dart';
import 'package:grocery_store_app/configs/bindings/cart_bindings.dart';
import 'package:grocery_store_app/configs/bindings/counter_bindings.dart';
import 'package:grocery_store_app/configs/bindings/splash_bindings.dart';
import 'package:grocery_store_app/configs/bindings/store_bindings.dart';
import 'package:grocery_store_app/constants/api_constants.dart';

void main() {
  ApiClient(config: ApiConfig(baseUrl: ApiConstants.baseUrl),tokenStorage: SharedPrefsTokenStorage());
  SplashBindings().dependencies();
  StoreBindings().dependencies();
  CartBinding().dependencies();
  CounterBinding().dependencies();
  runApp(const MyApp());
}
