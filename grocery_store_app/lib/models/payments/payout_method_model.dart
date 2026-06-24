import 'package:equatable/equatable.dart';

/// How a farmer/store owner receives their sale proceeds.
///
/// NOTE: This is a **payout/settlement** account (money OUT to the farmer), not
/// a customer card. Customer payment details are never stored — Paystack
/// handles those for PCI compliance.
enum PayoutType { bank, mobileMoney }

extension PayoutTypeX on PayoutType {
  String get api => this == PayoutType.bank ? 'bank' : 'mobile_money';
  String get label =>
      this == PayoutType.bank ? 'Bank account' : 'Mobile money';

  static PayoutType parse(String? raw) =>
      raw == 'mobile_money' ? PayoutType.mobileMoney : PayoutType.bank;
}

class PayoutMethodModel extends Equatable {
  final String? id;
  final PayoutType type;

  /// Bank name (for bank) or MoMo provider (MTN / Vodafone / AirtelTigo).
  final String provider;
  final String accountNumber;
  final String accountName;
  final bool isDefault;

  const PayoutMethodModel({
    this.id,
    required this.type,
    required this.provider,
    required this.accountNumber,
    required this.accountName,
    this.isDefault = false,
  });

  /// Masked number for display, e.g. •••• 4321.
  String get masked {
    final n = accountNumber.replaceAll(' ', '');
    if (n.length <= 4) return n;
    return '•••• ${n.substring(n.length - 4)}';
  }

  factory PayoutMethodModel.fromJson(Map<String, dynamic> json) {
    return PayoutMethodModel(
      id: json['id']?.toString(),
      type: PayoutTypeX.parse(json['type'] as String?),
      provider: (json['provider'] ?? json['bank_name'] ?? '').toString(),
      accountNumber: (json['account_number'] ?? '').toString(),
      accountName: (json['account_name'] ?? '').toString(),
      isDefault: json['is_default'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'type': type.api,
    'provider': provider,
    'account_number': accountNumber,
    'account_name': accountName,
    'is_default': isDefault,
  };

  PayoutMethodModel copyWith({String? id, bool? isDefault}) {
    return PayoutMethodModel(
      id: id ?? this.id,
      type: type,
      provider: provider,
      accountNumber: accountNumber,
      accountName: accountName,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  @override
  List<Object?> get props =>
      [id, type, provider, accountNumber, accountName, isDefault];
}
