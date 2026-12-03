import 'package:flutter_api_services/flutter_api_services.dart';

import '../../../constants/api_constants.dart';
import '../../../models/orders/orders_model.dart';
import '../payment/payment_service.dart';

/// Payment method accepted by `POST /checkout`.
enum PaymentMethod { card, bankTransfer, wallet }

extension PaymentMethodX on PaymentMethod {
  String get api => switch (this) {
    PaymentMethod.card => 'card',
    PaymentMethod.bankTransfer => 'bank_transfer',
    PaymentMethod.wallet => 'wallet',
  };

  String get label => switch (this) {
    PaymentMethod.card => 'Card (Paystack)',
    PaymentMethod.bankTransfer => 'Bank transfer',
    PaymentMethod.wallet => 'Wallet',
  };
}

/// Maps the Charge API's method string (as returned by [PaymentCubit]) back
/// to [PaymentMethod] for `POST /checkout`.
PaymentMethod paymentMethodFromApi(String api) => switch (api) {
  'bank_transfer' => PaymentMethod.bankTransfer,
  'wallet' => PaymentMethod.wallet,
  _ => PaymentMethod.card,
};

/// Turns a cart into an order. For card payments this drives the
/// server-verified Paystack flow via [PaymentService]; the actual web-view
/// step is owned by the UI (the cubit emits a "needs payment" state).
class CheckoutRepository {
  CheckoutRepository({required this.api, required this.payment});

  final ApiClient api;
  final PaymentService payment;

  /// Places the order on the backend (`POST /checkout`).
  ///
  /// [reference] is the Paystack reference of the charge that already
  /// succeeded for this basket — the backend requires it, links the payment
  /// to the new order, and writes the per-farm settlement ledger from it.
  /// Places the order(s) for the paid [reference].
  ///
  /// A basket spanning two farms becomes **two orders** — each farm supplies
  /// and delivers separately — so this returns every order created. The first
  /// is the one the success screen links to.
  Future<List<OrdersModel>> placeOrder({
    required String addressId,
    required PaymentMethod method,
    String? reference,
    required String fulfilment,
    String? notes,
  }) async {
    final res = await api.post(
      path: ApiConstants.checkout,
      body: {
        'address_id': addressId,
        'payment_method': method.api,
        if (reference != null) 'reference': reference,
        'fulfilment': fulfilment,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      },
    );
    final data = res.data;
    if (data is Map<String, dynamic>) {
      // Preferred: the full set, one order per farm.
      final list = data['orders'];
      if (list is List && list.isNotEmpty) {
        return list
            .whereType<Map<String, dynamic>>()
            .map(OrdersModel.fromJson)
            .toList();
      }
      // Fallback for a backend that only returns the single `order`.
      final map =
          data['order'] as Map<String, dynamic>? ??
          data['data'] as Map<String, dynamic>? ??
          data;
      return [OrdersModel.fromJson(map)];
    }
    return const [];
  }

  /// Initialize a Paystack transaction for card checkout.
  Future<PaymentInitResult> initializePayment({
    required String email,
    required num amount,
    String? orderId,
  }) {
    return payment.initialize(email: email, amount: amount, orderId: orderId);
  }

  /// Server-side verify a Paystack reference.
  Future<bool> verifyPayment(String reference) => payment.verify(reference);
}
