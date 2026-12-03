import 'package:equatable/equatable.dart';
import 'package:flutter_api_services/flutter_api_services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../models/orders/address_model.dart';
import '../../../models/orders/orders_model.dart';
import '../../profile/data/address_repository.dart';
import '../data/charge_repository.dart';
import '../data/checkout_repository.dart';
import '../data/fee_breakdown.dart';

sealed class CheckoutState extends Equatable {
  const CheckoutState();
  @override
  List<Object?> get props => [];
}

class CheckoutLoading extends CheckoutState {
  const CheckoutLoading();
}

/// The form is ready / being edited.
/// How the customer receives the order.
///
/// Pickup collects from the farm: no delivery is charged, and the farm's
/// delivery areas don't apply — which is what lets someone outside them order.
enum Fulfilment { delivery, pickup }

extension FulfilmentX on Fulfilment {
  String get api => name;
  String get label => this == Fulfilment.delivery ? 'Delivery' : 'Pickup';
}

class CheckoutReady extends CheckoutState {
  final List<AddressModel> addresses;
  final String? selectedAddressId;
  final Fulfilment fulfilment;
  final PaymentMethod method;
  final String notes;
  final bool isPlacing;

  /// Server-priced totals for the selected address. Null until the quote
  /// arrives (or if no address is selected yet) — the UI shows nothing rather
  /// than a locally-computed stand-in.
  final FeeBreakdown? quote;

  const CheckoutReady({
    required this.addresses,
    this.selectedAddressId,
    this.fulfilment = Fulfilment.delivery,
    this.method = PaymentMethod.card,
    this.notes = '',
    this.isPlacing = false,
    this.quote,
  });

  CheckoutReady copyWith({
    List<AddressModel>? addresses,
    String? selectedAddressId,
    Fulfilment? fulfilment,
    PaymentMethod? method,
    String? notes,
    bool? isPlacing,
    FeeBreakdown? quote,
  }) {
    return CheckoutReady(
      addresses: addresses ?? this.addresses,
      selectedAddressId: selectedAddressId ?? this.selectedAddressId,
      fulfilment: fulfilment ?? this.fulfilment,
      method: method ?? this.method,
      notes: notes ?? this.notes,
      isPlacing: isPlacing ?? this.isPlacing,
      quote: quote ?? this.quote,
    );
  }

  @override
  List<Object?> get props => [
    addresses,
    selectedAddressId,
    fulfilment,
    method,
    notes,
    isPlacing,
    quote,
  ];
}

/// One-shot: the UI must open the native [PaymentMethodScreen] flow, then call
/// [CheckoutCubit.onPaymentReturn] with what it returns.
class CheckoutNeedsPayment extends CheckoutState {
  const CheckoutNeedsPayment();
}

class CheckoutSuccess extends CheckoutState {
  final OrdersModel order;

  /// Every order this checkout created — one per farm in the basket.
  final List<OrdersModel> orders;

  const CheckoutSuccess(this.order, {this.orders = const []});

  /// True when the basket spanned more than one farm and was split.
  bool get wasSplit => orders.length > 1;

  @override
  List<Object?> get props => [order, orders];
}

class CheckoutFailure extends CheckoutState {
  final String message;
  const CheckoutFailure(this.message);
  @override
  List<Object?> get props => [message];
}

/// Drives the checkout + server-verified Paystack flow.
class CheckoutCubit extends Cubit<CheckoutState> {
  CheckoutCubit({
    required this.checkoutRepo,
    required this.addressRepo,
    required this.chargeRepo,
    required this.customerEmail,
  }) : super(const CheckoutLoading());

  final CheckoutRepository checkoutRepo;
  final AddressRepository addressRepo;

  /// Used only to fetch the server's price for the basket. Replaced the
  /// client-supplied `amount` this cubit used to be constructed with:
  //   final num amount;
  final ChargeRepository chargeRepo;
  final String customerEmail;

  // Snapshot of the form kept across the payment round-trip.
  CheckoutReady? _form;

  /// The address chosen on the checkout form.
  String? get selectedAddressId => _form?.selectedAddressId;

  Future<void> load() async {
    emit(const CheckoutLoading());
    try {
      final addresses = await addressRepo.fetchAddresses();
      final def = addresses.isEmpty
          ? null
          : addresses
                .firstWhere((a) => a.isDefault, orElse: () => addresses.first)
                .id;
      _form = CheckoutReady(addresses: addresses, selectedAddressId: def);
      emit(_form!);
      if (def != null) await _refreshQuote(def);
    } on ApiException catch (e) {
      emit(CheckoutFailure(e.message));
    }
  }

  /// Ask the backend what this basket costs for [addressId]. The result is
  /// the only source of the totals the checkout screen displays.
  Future<void> _refreshQuote(String addressId) async {
    try {
      final quote = await chargeRepo.estimate(
        addressId: addressId,
        method: 'card',
        // Pickup is priced without delivery, so the quote has to know which
        // one the customer chose.
        fulfilment: (_form?.fulfilment ?? Fulfilment.delivery).api,
      );
      _update((f) => f.copyWith(quote: quote));

      // No farm here delivers to this address, so delivery isn't a choice.
      // Leaving it selected would strand the customer on an option the
      // screen has just disabled — move them to pickup, which is exactly
      // what lets someone outside a delivery zone still order.
      if (!quote.deliveryAvailable &&
          (_form?.fulfilment ?? Fulfilment.delivery) == Fulfilment.delivery) {
        _update((f) => f.copyWith(fulfilment: Fulfilment.pickup));
        await _refreshQuote(addressId); // re-price without delivery
      }
    } on ApiException {
      // Leave the previous quote in place; placing the order still re-prices
      // server-side, so a failed estimate can't cause a wrong charge.
    }
  }

  void selectAddress(String id) {
    _update((f) => f.copyWith(selectedAddressId: id));
    _refreshQuote(id);
  }

  /// Switching between delivery and pickup re-prices the basket: pickup drops
  /// the delivery fee and lifts the farm's delivery-area restriction.
  void selectFulfilment(Fulfilment f) {
    _update((s) => s.copyWith(fulfilment: f));
    final id = _form?.selectedAddressId;
    if (id != null) _refreshQuote(id);
  }

  void selectMethod(PaymentMethod m) => _update((f) => f.copyWith(method: m));
  void setNotes(String notes) => _update((f) => f.copyWith(notes: notes));

  void _update(CheckoutReady Function(CheckoutReady) fn) {
    final f = _form;
    if (f == null) return;
    _form = fn(f);
    emit(_form!);
  }

  Future<void> placeOrder() async {
    final f = _form;
    if (f == null) return;
    if (f.selectedAddressId == null) {
      emit(
        CheckoutFailure(
          f.fulfilment == Fulfilment.pickup
              // Still needed: it's the contact address on the order.
              ? 'Please choose an address.'
              : 'Please choose a delivery address.',
        ),
      );
      emit(f);
      return;
    }

    emit(f.copyWith(isPlacing: true));
    // Hands off to the native payment screen (Card/Bank/MoMo via Paystack's
    // Charge API); the UI calls onPaymentReturn with what it returns.
    await _finalize(f.method, null);
  }

  /// Called by the UI after the native payment flow finishes. [apiMethod] is
  /// the Charge API method string ('card' | 'wallet' | 'bank_transfer').
  /// [reference] is the Paystack reference of the completed charge — the
  /// backend needs it to link the payment to the new order and write the
  /// farm settlement ledger, and rejects checkout without it.
  Future<void> onPaymentReturn({
    required bool success,
    String? apiMethod,
    String? reference,
  }) async {
    final f = _form;
    if (!success || reference == null) {
      emit(const CheckoutFailure('Payment was not completed.'));
      if (f != null) emit(f);
      return;
    }
    await _finalize(
      apiMethod != null ? paymentMethodFromApi(apiMethod) : PaymentMethod.card,
      reference,
    );
  }

  Future<void> _finalize(PaymentMethod method, String? reference) async {
    final f = _form!;
    try {
      final placed = await checkoutRepo.placeOrder(
        addressId: f.selectedAddressId!,
        method: method,
        reference: reference,
        fulfilment: f.fulfilment.api,
        notes: f.notes,
      );
      if (placed.isEmpty) {
        emit(const CheckoutFailure('Checkout did not return an order.'));
        emit(f.copyWith(isPlacing: false));
        return;
      }
      emit(CheckoutSuccess(placed.first, orders: placed));
    } on ApiException catch (e) {
      emit(CheckoutFailure(e.message));
      emit(f.copyWith(isPlacing: false));
    }
  }
}
