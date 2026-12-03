import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_app/features/orders/data/order_receipt.dart';
import 'package:grocery_store_app/models/orders/order_detail_model.dart';
import 'package:grocery_store_app/models/orders/order_items_model.dart';
import 'package:grocery_store_app/models/orders/orders_model.dart';
import 'package:grocery_store_app/models/orders/payment_summary_model.dart';

/// The receipt is a document a customer keeps, so this renders a real PDF
/// rather than checking the widget tree: it has to survive a missing logo
/// asset (tests have no asset bundle) and a cancelled, refunded order.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final order = OrdersModel(
    id: 'c7311e4b-9fbc-414e-8a23-12b6b7044d6b',
    createdAt: '2026-09-16T17:52:53.033Z',
    status: OrderStatus.delivered,
    fulfilment: 'delivery',
    items: const [
      OrderItemsModel(flatName: 'Tomatoes', quantity: 2, price: 12),
      OrderItemsModel(flatName: 'Yam tubers', quantity: 1, price: 6),
    ],
  );

  const detail = OrderDetail(
    order: OrdersModel(),
    paymentSummary: PaymentSummary(
      subtotal: 30,
      deliveryFee: 10,
      serviceFee: 0.6,
      transactionFee: 0.58,
      total: 41.18,
      status: 'success',
      method: 'wallet',
      reference: 'GS-c7311e4b-9fbc-414e-8a23-12b6b7044d6b',
    ),
    farms: [
      OrderFarm(
        name: 'Green Valley Farms',
        city: 'Accra',
        region: 'Greater Accra',
        phoneNumber: '+233241110001',
      ),
    ],
  );

  test('renders a PDF for a delivered order', () async {
    final bytes = await OrderReceipt.build(order: order, detail: detail);

    // A PDF, and one with actual content in it.
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    expect(bytes.length, greaterThan(1000));
  });

  test('renders a refunded order without falling over', () async {
    const refunded = OrderDetail(
      order: OrdersModel(),
      paymentSummary: PaymentSummary(
        subtotal: 30,
        total: 31.18,
        status: 'refunded',
        refund: OrderRefund(amount: 30, withheld: 1.18, status: 'processed'),
      ),
    );

    final bytes = await OrderReceipt.build(
      order: order.copyWith(status: OrderStatus.cancelled),
      detail: refunded,
    );
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });

  test('names the file after the order', () {
    expect(OrderReceipt.fileName(order), 'Receipt-ORD-C7311E.pdf');
  });

  test('writes a file that opens', () async {
    final bytes = await OrderReceipt.build(order: order, detail: detail);
    final f = File('${Directory.systemTemp.path}/receipt-test.pdf')
      ..writeAsBytesSync(bytes);
    expect(f.lengthSync(), bytes.length);
    f.deleteSync();
  });
}
