import 'package:equatable/equatable.dart';
import 'package:flutter_api_services/flutter_api_services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../models/orders/address_model.dart';
import '../../../models/orders/orders_model.dart';
import '../../profile/data/address_repository.dart';
import '../data/checkout_repository.dart';
import '../payment/payment_service.dart';

sealed class CheckoutState extends Equatable {
  const CheckoutState();
  @override
  List<Object?> get props => [];
}

class CheckoutLoading extends CheckoutState {
  const CheckoutLoading();
}

/// The form is ready / being edited.
class CheckoutReady extends CheckoutState {
  final List<AddressModel> addresses;
  final String? selectedAddressId;
  final PaymentMethod method;
  final String notes;
  final bool isPlacing;

  const CheckoutReady({
    required this.addresses,
    this.selectedAddressId,
    this.method = PaymentMethod.card,
    this.notes = '',
    this.isPlacing = false,
  });

  CheckoutReady copyWith({
    List<AddressModel>? addresses,
    String? selectedAddressId,
    PaymentMethod? method,
    String? notes,
    bool? isPlacing,
  }) {
    return CheckoutReady(
      addresses: addresses ?? this.addresses,
      selectedAddressId: selectedAddressId ?? this.selectedAddressId,
      method: method ?? this.method,
      notes: notes ?? this.notes,
      isPlacing: isPlacing ?? this.isPlacing,
    );
  }

  @override
  List<Object?> get props =>
      [addresses, selectedAddressId, method, notes, isPlacing];
}

/// One-shot: the UI must open [authorizationUrl] in a web view, then call
/// [CheckoutCubit.onPaymentReturn].
class CheckoutNeedsPayment extends CheckoutState {
  final String authorizationUrl;
  final String reference;
  const CheckoutNeedsPayment(this.authorizationUrl, this.reference);
  @override
  List<Object?> get props => [authorizationUrl, reference];
}

class CheckoutSuccess extends CheckoutState {
  final OrdersModel order;
  const CheckoutSuccess(this.order);
  @override
  List<Object?> get props => [order];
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
    required this.customerEmail,
    required this.amount,
  }) : super(const CheckoutLoading());

  final CheckoutRepository checkoutRepo;
  final AddressRepository addressRepo;
  final String customerEmail;
  final num amount;

  // Snapshot of the form kept across the payment round-trip.
  CheckoutReady? _form;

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
    } on ApiException catch (e) {
      emit(CheckoutFailure(e.message));
    }
  }

  void selectAddress(String id) => _update((f) => f.copyWith(selectedAddressId: id));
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
      emit(const CheckoutFailure('Please choose a delivery address.'));
      emit(f);
      return;
    }

    emit(f.copyWith(isPlacing: true));

    // Card → server-initialized Paystack; other methods place the order directly.
    if (f.method == PaymentMethod.card) {
      try {
        final init = await checkoutRepo.initializePayment(
          email: customerEmail,
          amount: amount,
        );
        if (init.authorizationUrl.isEmpty) {
          emit(const CheckoutFailure('Could not start the payment.'));
          emit(f);
          return;
        }
        emit(CheckoutNeedsPayment(init.authorizationUrl, init.reference));
      } on PaymentNotConfigured {
        emit(const CheckoutFailure(
          'Card payments are not configured yet. Add your Paystack keys in '
          'AppConfig, or choose another payment method.',
        ));
        emit(f);
      } on ApiException catch (e) {
        emit(CheckoutFailure(e.message));
        emit(f);
      }
    } else {
      await _finalize();
    }
  }

  /// Called by the UI after the Paystack web view closes.
  Future<void> onPaymentReturn({
    required bool success,
    required String reference,
  }) async {
    final f = _form;
    if (!success) {
      emit(const CheckoutFailure('Payment was cancelled.'));
      if (f != null) emit(f);
      return;
    }
    try {
      final verified = await checkoutRepo.verifyPayment(reference);
      if (!verified) {
        emit(const CheckoutFailure('We could not verify your payment.'));
        if (f != null) emit(f);
        return;
      }
      await _finalize();
    } on ApiException catch (e) {
      emit(CheckoutFailure(e.message));
      if (f != null) emit(f);
    }
  }

  Future<void> _finalize() async {
    final f = _form!;
    try {
      final order = await checkoutRepo.placeOrder(
        addressId: f.selectedAddressId!,
        method: f.method,
        notes: f.notes,
      );
      emit(CheckoutSuccess(order));
    } on ApiException catch (e) {
      emit(CheckoutFailure(e.message));
      emit(f.copyWith(isPlacing: false));
    }
  }
}
