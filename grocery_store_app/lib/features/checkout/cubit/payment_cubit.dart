import 'package:equatable/equatable.dart';
import 'package:flutter_api_services/flutter_api_services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/charge_repository.dart';
import '../data/fee_breakdown.dart';

enum PaymentMethodKind { card, bankTransfer, momo }

sealed class PaymentState extends Equatable {
  const PaymentState();
  @override
  List<Object?> get props => [];
}

/// Method + fee breakdown selection, before any charge is attempted.
class PaymentSelecting extends PaymentState {
  final PaymentMethodKind method;
  final FeeBreakdown? fees;
  final bool loadingFees;

  const PaymentSelecting({
    this.method = PaymentMethodKind.card,
    this.fees,
    this.loadingFees = false,
  });

  PaymentSelecting copyWith({
    PaymentMethodKind? method,
    FeeBreakdown? fees,
    bool? loadingFees,
  }) => PaymentSelecting(
    method: method ?? this.method,
    fees: fees ?? this.fees,
    loadingFees: loadingFees ?? this.loadingFees,
  );

  @override
  List<Object?> get props => [method, fees, loadingFees];
}

class PaymentProcessing extends PaymentState {
  const PaymentProcessing();
}

/// A challenge step Paystack requires next (PIN/OTP/phone/birthday).
class PaymentNeedsChallenge extends PaymentState {
  final String reference;
  final String kind; // pin | otp | phone | birthday
  final String? displayText;
  const PaymentNeedsChallenge(this.reference, this.kind, this.displayText);
  @override
  List<Object?> get props => [reference, kind, displayText];
}

/// Mobile money / bank transfer: waiting on the customer to approve offline.
class PaymentAwaitingOffline extends PaymentState {
  final String reference;
  final String method; // wallet | bank_transfer
  final String? accountNumber;
  final String? accountName;
  final String? bankName;
  const PaymentAwaitingOffline(
    this.reference,
    this.method, {
    this.accountNumber,
    this.accountName,
    this.bankName,
  });
  @override
  List<Object?> get props => [
    reference,
    method,
    accountNumber,
    accountName,
    bankName,
  ];
}

class PaymentSuccess extends PaymentState {
  final String reference;
  final String method; // card | wallet | bank_transfer
  const PaymentSuccess(this.reference, this.method);
  @override
  List<Object?> get props => [reference, method];
}

class PaymentFailure extends PaymentState {
  final String message;
  const PaymentFailure(this.message);
  @override
  List<Object?> get props => [message];
}

/// Drives the native Paystack Charge-API flow: method selection → fee
/// breakdown → charge → (optional) PIN/OTP/phone/birthday challenge, or
/// offline wait for mobile money / bank transfer.
class PaymentCubit extends Cubit<PaymentState> {
  PaymentCubit({
    required this.repo,
    required this.email,
    required this.addressId,
    this.fulfilment = 'delivery',
    this.orderId,
  }) : super(const PaymentSelecting());

  final ChargeRepository repo;
  final String email;

  /// Identifies the basket being paid for. The backend prices the cart and
  /// this address; the app never computes or sends an amount.
  final String addressId;

  /// 'delivery' or 'pickup' — pickup is charged without a delivery fee.
  final String fulfilment;
  final String? orderId;

  // Removed along with the client-side amount: the cubit used to cache the
  // quoted total and fall back to a locally-computed one when charging, which
  // is how a fee-less base total reached Paystack.
  //   final double subtotal;
  //   final double deliveryFee;
  //   double? _quotedTotal;
  //   double get _amount => _quotedTotal ?? subtotal + deliveryFee;

  Future<void> selectMethod(PaymentMethodKind method) async {
    final current = state;
    final base = current is PaymentSelecting
        ? current
        : const PaymentSelecting();
    emit(base.copyWith(method: method, loadingFees: true));
    try {
      final fees = await repo.estimate(
        addressId: addressId,
        fulfilment: fulfilment,
        method: switch (method) {
          PaymentMethodKind.card => 'card',
          PaymentMethodKind.bankTransfer => 'bank_transfer',
          PaymentMethodKind.momo => 'wallet',
        },
      );
      emit(PaymentSelecting(method: method, fees: fees, loadingFees: false));
    } on ApiException catch (e) {
      emit(PaymentFailure(e.message));
    }
  }

  Future<void> payWithCard({
    required String number,
    required String cvv,
    required String expiryMonth,
    required String expiryYear,
  }) async {
    emit(const PaymentProcessing());
    try {
      final result = await repo.chargeCard(
        email: email,
        addressId: addressId,
        fulfilment: fulfilment,
        orderId: orderId,
        number: number,
        cvv: cvv,
        expiryMonth: expiryMonth,
        expiryYear: expiryYear,
      );
      _handle(result, fallbackMethod: 'card');
    } on ApiException catch (e) {
      emit(PaymentFailure(e.message));
    }
  }

  Future<void> payWithMomo({
    required String phone,
    required MomoProvider provider,
  }) async {
    emit(const PaymentProcessing());
    try {
      final result = await repo.chargeMomo(
        email: email,
        addressId: addressId,
        fulfilment: fulfilment,
        orderId: orderId,
        phone: phone,
        provider: provider,
      );
      _handle(result, fallbackMethod: 'wallet');
    } on ApiException catch (e) {
      emit(PaymentFailure(e.message));
    }
  }

  Future<void> payWithBankTransfer() async {
    emit(const PaymentProcessing());
    try {
      final result = await repo.chargeBankTransfer(
        email: email,
        addressId: addressId,
        fulfilment: fulfilment,
        orderId: orderId,
      );
      _handle(result, fallbackMethod: 'bank_transfer');
    } on ApiException catch (e) {
      emit(PaymentFailure(e.message));
    }
  }

  Future<void> submitPin(String reference, String pin) =>
      _submit(() => repo.submitPin(reference, pin));
  Future<void> submitOtp(String reference, String otp) =>
      _submit(() => repo.submitOtp(reference, otp));
  Future<void> submitPhone(String reference, String phone) =>
      _submit(() => repo.submitPhone(reference, phone));
  Future<void> submitBirthday(String reference, String birthday) =>
      _submit(() => repo.submitBirthday(reference, birthday));

  Future<void> _submit(Future<ChargeResult> Function() action) async {
    emit(const PaymentProcessing());
    try {
      final result = await action();
      _handle(result, fallbackMethod: 'card');
    } on ApiException catch (e) {
      emit(PaymentFailure(e.message));
    }
  }

  /// Poll for the final result of an offline mobile-money/bank-transfer charge.
  Future<void> checkStatus(String reference, {required String method}) async {
    try {
      final result = await repo.status(reference);
      _handle(result, fallbackMethod: method);
    } on ApiException catch (e) {
      emit(PaymentFailure(e.message));
    }
  }

  void _handle(ChargeResult result, {required String fallbackMethod}) {
    if (result.isSuccess) {
      emit(PaymentSuccess(result.reference, fallbackMethod));
    } else if (result.isFailed) {
      emit(const PaymentFailure('Payment failed. Please try again.'));
    } else if (result.needsPin) {
      emit(PaymentNeedsChallenge(result.reference, 'pin', result.displayText));
    } else if (result.needsOtp) {
      emit(PaymentNeedsChallenge(result.reference, 'otp', result.displayText));
    } else if (result.needsPhone) {
      emit(
        PaymentNeedsChallenge(result.reference, 'phone', result.displayText),
      );
    } else if (result.needsBirthday) {
      emit(
        PaymentNeedsChallenge(result.reference, 'birthday', result.displayText),
      );
    } else {
      emit(
        PaymentAwaitingOffline(
          result.reference,
          fallbackMethod,
          accountNumber: result.accountNumber,
          accountName: result.accountName,
          bankName: result.bankName,
        ),
      );
    }
  }
}
