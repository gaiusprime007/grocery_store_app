import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_app/core/utils/format.dart';
import 'package:grocery_store_app/features/orders/views/orders_screen.dart'
    show OrderStatusBadge;
import 'package:grocery_store_app/models/orders/orders_model.dart';

/// The order-details header puts a full timestamp beside a status badge. At
/// phone width the longest pairing ("Awaiting confirmation") overflowed the
/// row, so the date is given room to ellipsize instead.
void main() {
  testWidgets('header fits at phone width with the longest status', (t) async {
    t.view.physicalSize = const Size(375, 800);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.reset);

    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    Format.date('2026-09-16T17:52:53.033Z'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 10),
                const Flexible(
                  child: OrderStatusBadge(status: OrderStatus.pending),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(TestWidgetsFlutterBinding.instance.takeException(), isNull);
  });
}
