import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_app/models/orders/orders_model.dart';

/// The cancellation window is a money rule, so it gets a test: it must stay
/// open exactly while the farm has not accepted the order, and shut for every
/// status after that. Mirrors CANCELLABLE in orders.service.js.
void main() {
  test('only an unconfirmed order can be cancelled', () {
    expect(OrderStatus.pending.isCancellable, isTrue);

    for (final s in OrderStatus.values.where((s) => s != OrderStatus.pending)) {
      expect(s.isCancellable, isFalse, reason: '$s must not be cancellable');
    }
  });

  test('confirmed and processing are explicitly closed', () {
    expect(OrderStatus.confirmed.isCancellable, isFalse);
    expect(OrderStatus.processing.isCancellable, isFalse);
  });
}
