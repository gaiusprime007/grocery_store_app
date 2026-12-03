import 'package:flutter/material.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../core/theme/theme_x.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/di/locator.dart';
import '../../../core/utils/format.dart';
import '../cubit/payment_cubit.dart';
import 'momo_payment_screen.dart';

/// Own-UI payment flow entry point: choose Card / Bank / Mobile Money, see
/// the itemized fee breakdown, then continue to that method's screen. Built
/// against Paystack's Charge API — no hosted-checkout redirect.
class PaymentMethodScreen extends StatelessWidget {
  const PaymentMethodScreen({
    super.key,
    required this.email,
    required this.addressId,
    this.fulfilment = 'delivery',
    this.orderId,
  });

  final String email;

  /// The delivery address being priced against. Amounts come back from the
  /// backend; the screen no longer receives a subtotal or delivery fee.
  final String addressId;

  /// 'delivery' or 'pickup', chosen on the checkout screen. Pickup is priced
  /// and charged without a delivery fee.
  final String fulfilment;

  final String? orderId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PaymentCubit(
        repo: sl(),
        email: email,
        addressId: addressId,
        fulfilment: fulfilment,
        orderId: orderId,
      )..selectMethod(PaymentMethodKind.momo),
      child: const _PaymentMethodView(),
    );
  }
}

class _PaymentMethodView extends StatelessWidget {
  const _PaymentMethodView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: BlocBuilder<PaymentCubit, PaymentState>(
        builder: (context, state) {
          final s = state is PaymentSelecting
              ? state
              : const PaymentSelecting();
          return SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      const Text(
                        'Choose a payment method',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Mobile money is the only collection channel under
                      // JuniPay. Cards would need its hosted form and bank
                      // transfer has no equivalent at all, so neither is
                      // offered rather than shown and then refused.
                      //   _methodTile(… Card …)
                      //   _methodTile(… Bank Transfer …)
                      _methodTile(
                        context,
                        icon: Icons.phone_iphone,
                        title: 'Mobile Money',
                        subtitle: 'MTN · Telecel · AirtelTigo',
                        selected: s.method == PaymentMethodKind.momo,
                        onTap: () => context.read<PaymentCubit>().selectMethod(
                          PaymentMethodKind.momo,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _feeCard(context, s),
                    ],
                  ),
                ),
                _continueBar(context, s),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _methodTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? AppColors.primary : context.border,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: selected ? AppColors.primary : context.icon),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w400)),
        subtitle: Text(subtitle),
        trailing: Radio<bool>(
          value: true,
          groupValue: selected ? true : null,
          onChanged: (_) => onTap(),
          activeColor: AppColors.primary,
        ),
      ),
    );
  }

  Widget _feeCard(BuildContext context, PaymentSelecting s) {
    if (s.loadingFees) {
      // The fee breakdown is four short lines — mirror that shape.
      return const Shimmer(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Skeleton.line(width: 180),
              SizedBox(height: 12),
              Skeleton.line(width: 140),
              SizedBox(height: 12),
              Skeleton.line(width: 160),
              SizedBox(height: 16),
              Skeleton.line(width: 120, height: 16),
            ],
          ),
        ),
      );
    }
    final fees = s.fees;
    if (fees == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.mint,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          // A farm that doesn't deliver here contributes no delivery fee and
          // blocks checkout — say so before the customer tries to pay.
          if (!fees.deliverable) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.do_not_disturb_alt,
                    size: 18,
                    color: AppColors.error,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${fees.unavailableFarms.join(', ')} '
                      '${fees.unavailableFarms.length == 1 ? "does not" : "do not"} '
                      'deliver to this address. Choose Pickup instead, '
                      'remove those items, or pick another address.',
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.35,
                        color: context.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          _feeRow(context, 'Subtotal', fees.subtotal),
          _feeRow(context, 'Delivery', fees.deliveryFee),
          _feeRow(context, 'Paystack processing fee', fees.paystackFee),
          _feeRow(context, 'Transaction charge', fees.platformFee),
          const Divider(height: 20),
          _feeRow(context, 'Total', fees.total, bold: true),
        ],
      ),
    );
  }

  Widget _feeRow(
    BuildContext context,
    String label,
    double amount, {
    bool bold = false,
  }) {
    final style = TextStyle(
      fontSize: bold ? 16 : 14,
      color: bold ? context.textPrimary : context.textSecondary,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(Format.money(amount), style: style),
        ],
      ),
    );
  }

  Widget _continueBar(BuildContext context, PaymentSelecting s) {
    final total = s.fees?.total;
    // Paying would only fail at checkout with a 409, so don't let it start.
    final enabled = total != null && (s.fees?.deliverable ?? true);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: BoxDecoration(
        color: context.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: enabled ? () => _continue(context, s.method) : null,
          child: Text(
            s.fees?.deliverable == false
                ? 'Delivery not available'
                : total == null
                ? 'Continue'
                : 'Continue · ${Format.money(total)}',
          ),
        ),
      ),
    );
  }

  void _continue(BuildContext context, PaymentMethodKind method) {
    final cubit = context.read<PaymentCubit>();
    final page = switch (method) {
      // Only mobile money can settle; the other two are no longer offered.
      PaymentMethodKind.momo => const MomoPaymentScreen(),
      PaymentMethodKind.card => const MomoPaymentScreen(),
      PaymentMethodKind.bankTransfer => const MomoPaymentScreen(),
    };
    Navigator.of(context)
        .push<({String reference, String method})>(
          MaterialPageRoute(
            settings: const RouteSettings(name: 'payment_flow_root'),
            builder: (_) => BlocProvider.value(value: cubit, child: page),
          ),
        )
        .then((outcome) {
          // A successful charge pops the whole payment flow with the reference —
          // bubble it up so the checkout screen can place the order.
          if (outcome != null && context.mounted) {
            Navigator.of(context).pop(outcome);
          }
        });
  }
}
