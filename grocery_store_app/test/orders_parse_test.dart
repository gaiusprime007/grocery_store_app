import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_app/models/orders/orders_model.dart';

/// Captures live API payloads are read from. They live in /tmp because that
/// is where they were recorded; the OS clears it, so a run without them skips
/// instead of failing — the fixture is missing, not the parser.
bool fixtureMissing(String path) => !File(path).existsSync();

void main() {
  test('parses the real /orders payload (item_count arrives as a String)', () {
    if (fixtureMissing('/tmp/orders.json')) {
      markTestSkipped('/tmp/orders.json not captured on this machine');
      return;
    }

    final raw =
        jsonDecode(File('/tmp/orders.json').readAsStringSync())
            as Map<String, dynamic>;
    final list = (raw['orders'] as List).cast<Map<String, dynamic>>();

    final orders = list.map(OrdersModel.fromJson).toList();

    expect(orders, isNotEmpty);
    expect(orders.first.itemCount, greaterThan(0));
    expect(orders.first.totalAmount, isNotNull);
  });
}
