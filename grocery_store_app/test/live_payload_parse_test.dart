import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_app/models/auth_model/user_model.dart';
import 'package:grocery_store_app/models/products/category_model.dart';
import 'package:grocery_store_app/models/products/product_model.dart';

Map<String, dynamic> _read(String p) =>
    jsonDecode(File(p).readAsStringSync()) as Map<String, dynamic>;

/// Captures live API payloads are read from. They live in /tmp because that
/// is where they were recorded; the OS clears it, so a run without them skips
/// instead of failing — the fixture is missing, not the parser.
bool fixtureMissing(String path) => !File(path).existsSync();

void main() {
  test('parses the live /products payload', () {
    if (fixtureMissing('/tmp/prods.json')) {
      markTestSkipped('/tmp/prods.json not captured on this machine');
      return;
    }

    final raw = _read('/tmp/prods.json');
    final list = (raw['products'] ?? raw['data']) as List;
    final products = list
        .cast<Map<String, dynamic>>()
        .map(ProductModel.fromJson)
        .toList();
    expect(products, isNotEmpty);
    expect(products.first.name, isNotNull);
  });

  test('parses the live /categories payload', () {
    if (fixtureMissing('/tmp/cats.json')) {
      markTestSkipped('/tmp/cats.json not captured on this machine');
      return;
    }

    final raw = _read('/tmp/cats.json');
    final list = (raw['categories'] ?? raw['data']) as List;
    final cats = list
        .cast<Map<String, dynamic>>()
        .map(CategoryModel.fromJson)
        .toList();
    expect(cats, isNotEmpty);
  });

  test('parses the live verify-otp user', () {
    if (fixtureMissing('/tmp/auth.json')) {
      markTestSkipped('/tmp/auth.json not captured on this machine');
      return;
    }

    final raw = _read('/tmp/auth.json');
    final user = UserModel.fromJson(raw['user'] as Map<String, dynamic>);
    expect(user.phoneNumber, isNotNull);
  });
}
