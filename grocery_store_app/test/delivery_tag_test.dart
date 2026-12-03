import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_app/features/checkout/data/fee_breakdown.dart';
import 'package:grocery_store_app/models/delivery/delivery_zone.dart';

void main() {
  test('delivery tag: available with a fee', () {
    final t = DeliveryTag.fromJson({
      'available': true,
      'fee': 15,
      'city': 'East Legon',
      'region': 'Greater Accra',
    });
    expect(t.available, isTrue);
    expect(t.fee, 15);
    expect(t.place, 'East Legon, Greater Accra');
  });

  test('delivery tag: unavailable carries no fee', () {
    final t = DeliveryTag.fromJson({
      'available': false,
      'fee': 0,
      'city': 'Tamale',
      'region': 'Northern',
    });
    expect(t.available, isFalse);
    expect(t.fee, 0);
  });

  test('zone label distinguishes a city from a whole region', () {
    expect(
      const DeliveryZone(
        id: '1',
        region: 'Greater Accra',
        city: 'East Legon',
        fee: 15,
      ).label,
      'East Legon, Greater Accra',
    );
    expect(
      const DeliveryZone(id: '2', region: 'Central', fee: 40).label,
      'Central (whole region)',
    );
  });

  test('quote reports which farms cannot deliver', () {
    // Mirrors the real /payments/estimate payload for an unserved address.
    final f = FeeBreakdown.fromJson({
      'data': {
        'subtotal': 6,
        'delivery_fee': 0,
        'paystack_fee': 0.12,
        'platform_fee': 0.12,
        'total': 6.24,
        'deliverable': false,
        'unavailable_farms': [
          {'seller_id': 'x', 'farm_name': 'Green Valley Farms'},
        ],
      },
    });
    expect(f.deliverable, isFalse);
    expect(f.unavailableFarms, ['Green Valley Farms']);
    // No delivery charged for a farm that can't deliver there.
    expect(f.deliveryFee, 0);
  });

  test('pickup is always deliverable and charges no delivery', () {
    // Mirrors /payments/estimate with fulfilment=pickup for an address the
    // farm does not deliver to: orderable, and no delivery fee.
    final f = FeeBreakdown.fromJson({
      'data': {
        'subtotal': 6,
        'delivery_fee': 0,
        'paystack_fee': 0.12,
        'platform_fee': 0.12,
        'total': 6.24,
        'fulfilment': 'pickup',
        'deliverable': true,
        'unavailable_farms': [],
      },
    });
    expect(f.deliverable, isTrue);
    expect(f.deliveryFee, 0);
    expect(f.unavailableFarms, isEmpty);
  });

  test('a deliverable quote has no blockers', () {
    final f = FeeBreakdown.fromJson({
      'data': {
        'subtotal': 6,
        'delivery_fee': 15,
        'paystack_fee': 0.41,
        'platform_fee': 0.42,
        'total': 21.83,
      },
    });
    expect(f.deliverable, isTrue);
    expect(f.deliveryFee, 15);
  });
}
