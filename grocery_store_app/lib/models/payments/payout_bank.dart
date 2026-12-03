import 'package:equatable/equatable.dart';

/// A bank or mobile-money network a payout account can belong to, as Paystack
/// lists them. The `code` is what resolution and transfers are keyed on — the
/// name is only ever for display.
class PayoutBank extends Equatable {
  final String name;
  final String code;

  const PayoutBank({required this.name, required this.code});

  factory PayoutBank.fromJson(Map<String, dynamic> json) => PayoutBank(
    name: json['name']?.toString() ?? '',
    code: json['code']?.toString() ?? '',
  );

  @override
  List<Object?> get props => [name, code];
}
