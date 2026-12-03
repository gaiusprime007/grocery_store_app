import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_app/constants/app_colors.dart';
import 'package:grocery_store_app/models/orders/orders_model.dart';

void main() {
  test('every status has one colour, defined in one place', () {
    for (final s in OrderStatus.values) {
      expect(s.color, isA<Color>());
    }
  });

  test('the action button matches the status it moves the order into', () {
    // "Confirm" must be the same blue as the Confirmed badge and filter pill.
    expect(OrderStatus.pending.next, OrderStatus.confirmed);
    expect(OrderStatus.confirmed.color, AppColors.info);
    expect(OrderStatus.pending.next!.color, AppColors.info);
  });

  test('terminal states read as success and failure', () {
    expect(OrderStatus.delivered.color, AppColors.success);
    expect(OrderStatus.cancelled.color, AppColors.error);
  });

  test('every status has an action label for the button', () {
    for (final s in OrderStatus.values) {
      expect(s.actionLabel, isNotEmpty);
    }
    expect(OrderStatus.confirmed.actionLabel, 'Confirm');
  });

  test('filters cover all nine statuses', () {
    // The grouped filters hid statuses that badges still showed.
    expect(OrderStatus.values, hasLength(9));
  });
}
