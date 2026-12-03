import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_app/models/orders/orders_model.dart';

void main() {
  group('order card label', () {
    test('shows item and quantity', () {
      const o = OrdersModel(id: 'x', itemNames: ['Banana x3']);
      expect(o.itemsLabel, 'Banana x3');
    });

    test('summarises a multi-item order', () {
      const o = OrdersModel(
        id: 'x',
        itemNames: ['Banana x5', 'E2E Tomatoes x1'],
      );
      expect(o.itemsLabel, 'Banana x5 +1 more');
    });

    test('empty when the payload carries no items', () {
      expect(const OrdersModel(id: 'x').itemsLabel, '');
    });
  });

  group('allowed transitions', () {
    // The action row offers exactly one forward step plus cancel, mirroring
    // ORDER_FLOW on the server — an illegal jump would just 409.
    test('pending advances to confirmed', () {
      expect(OrderStatus.pending.next, OrderStatus.confirmed);
    });

    test('en route advances to arrived', () {
      expect(OrderStatus.enRoute.next, OrderStatus.arrived);
    });

    test('delivered and cancelled are terminal — no actions', () {
      expect(OrderStatus.delivered.next, isNull);
      expect(OrderStatus.delivered.isTerminal, isTrue);
      expect(OrderStatus.cancelled.isTerminal, isTrue);
    });
  });
}
