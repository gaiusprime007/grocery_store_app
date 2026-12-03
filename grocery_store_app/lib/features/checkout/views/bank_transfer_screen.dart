import 'package:flutter/material.dart';
import '../../../core/theme/theme_x.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../cubit/payment_cubit.dart';
import 'payment_result_listener.dart';

/// Bank transfer: request a temporary virtual account from Paystack and show
/// it for the customer to pay into. Settlement is confirmed by webhook; the
/// customer can also tap to check status manually.
class BankTransferScreen extends StatelessWidget {
  const BankTransferScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PaymentResultListener(
      child: Scaffold(
        appBar: AppBar(title: const Text('Bank Transfer')),
        body: SafeArea(
          child: BlocBuilder<PaymentCubit, PaymentState>(
            builder: (context, state) {
              if (state is PaymentAwaitingOffline &&
                  state.method == 'bank_transfer') {
                return _accountDetails(context, state);
              }
              final busy = state is PaymentProcessing;
              return Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.account_balance,
                      size: 56,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "We'll generate a temporary account number for you to transfer into.",
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: busy
                          ? null
                          : () => context
                                .read<PaymentCubit>()
                                .payWithBankTransfer(),
                      child: busy
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Generate account number'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _accountDetails(BuildContext context, PaymentAwaitingOffline state) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.mint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _row(context, 'Bank', state.bankName ?? '—'),
                _row(context, 'Account number', state.accountNumber ?? '—'),
                _row(context, 'Account name', state.accountName ?? '—'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Transfer the exact order total from your bank app, then tap below '
            'once you\'ve sent it.',
          ),
          const SizedBox(height: 20),
          OutlinedButton(
            onPressed: () => context.read<PaymentCubit>().checkStatus(
              state.reference,
              method: 'bank_transfer',
            ),
            child: const Text("I've transferred — check status"),
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: context.textSecondary)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w400)),
      ],
    ),
  );
}
