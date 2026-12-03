import 'package:flutter/material.dart';
import '../../../core/theme/theme_x.dart';

import '../../../constants/app_colors.dart';

/// Informational — we never store customer card/momo details (PCI scope);
/// the payment method is chosen fresh at checkout each time via the native
/// Paystack Charge-API flow. This screen just lists what's supported.
class PaymentMethodsScreen extends StatelessWidget {
  const PaymentMethodsScreen({super.key});

  static const _methods = [
    (Icons.credit_card, 'Card', 'Visa, Mastercard — via Paystack'),
    (Icons.phone_iphone, 'Mobile Money', 'MTN · Vodafone · AirtelTigo'),
    (
      Icons.account_balance,
      'Bank Transfer',
      'Pay into a temporary account number',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment Methods')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: context.mint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: AppColors.primaryDark,
                    size: 20,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "For your security we don't save card or mobile money details. "
                      "You'll choose how to pay at checkout, every time.",
                      style: TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Supported methods',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5),
            ),
            const SizedBox(height: 12),
            for (final m in _methods)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: context.surface,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: context.mint,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(m.$1, color: AppColors.primary, size: 20),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m.$2,
                            style: const TextStyle(
                              fontWeight: FontWeight.w400,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            m.$3,
                            style: TextStyle(
                              color: context.textSecondary,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
