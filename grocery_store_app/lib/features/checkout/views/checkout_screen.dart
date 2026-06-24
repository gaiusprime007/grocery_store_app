import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/di/locator.dart';
import '../../../core/utils/format.dart';
import '../../auth/bloc/bloc/auth_bloc.dart';
import '../../auth/bloc/state/auth_state.dart';
import '../../cart/cubit/cart_cubit.dart';
import '../../profile/views/add_address_screen.dart';
import '../cubit/checkout_cubit.dart';
import '../data/checkout_repository.dart';
import 'paystack_webview.dart';

/// Checkout: pick address + payment method, then place the order. Card payments
/// run the server-verified Paystack flow.
class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key, required this.subtotal});
  final double subtotal;

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    final email = authState is Authenticated
        ? (authState.user.email ??
            '${authState.user.phoneNumber ?? 'customer'}@grocerystore.app')
        : 'customer@grocerystore.app';

    return BlocProvider(
      create: (_) => CheckoutCubit(
        checkoutRepo: sl(),
        addressRepo: sl(),
        customerEmail: email,
        amount: subtotal,
      )..load(),
      child: _CheckoutView(subtotal: subtotal),
    );
  }
}

class _CheckoutView extends StatelessWidget {
  const _CheckoutView({required this.subtotal});
  final double subtotal;

  Future<void> _runPayment(
    BuildContext context,
    CheckoutNeedsPayment s,
  ) async {
    final result = await Navigator.of(context).push<PaystackResult>(
      MaterialPageRoute(
        builder: (_) => PaystackWebView(
          authorizationUrl: s.authorizationUrl,
          reference: s.reference,
        ),
      ),
    );
    if (context.mounted) {
      context.read<CheckoutCubit>().onPaymentReturn(
            success: result?.success ?? false,
            reference: result?.reference ?? s.reference,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: SafeArea(
        child: BlocConsumer<CheckoutCubit, CheckoutState>(
          listener: (context, state) async {
            if (state is CheckoutNeedsPayment) {
              await _runPayment(context, state);
            } else if (state is CheckoutSuccess) {
              context.read<CartCubit>().load(); // cart is emptied server-side
              _showSuccess(context);
            } else if (state is CheckoutFailure) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            if (state is CheckoutLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is! CheckoutReady) {
              // Transient (needs-payment/success) — keep a spinner under the sheet.
              return const Center(child: CircularProgressIndicator());
            }
            return _form(context, state);
          },
        ),
      ),
    );
  }

  Widget _form(BuildContext context, CheckoutReady state) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _sectionTitle('Delivery address'),
              const SizedBox(height: 8),
              if (state.addresses.isEmpty)
                _addAddressCard(context)
              else
                ...state.addresses.map((a) => RadioListTile<String>(
                      value: a.id!,
                      groupValue: state.selectedAddressId,
                      onChanged: (v) =>
                          context.read<CheckoutCubit>().selectAddress(v!),
                      title: Text(a.oneLine),
                      subtitle: a.isDefault ? const Text('Default') : null,
                      contentPadding: EdgeInsets.zero,
                      activeColor: AppColors.primary,
                    )),
              if (state.addresses.isNotEmpty)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => _addAddress(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Add new address'),
                  ),
                ),
              const Divider(height: 32),
              _sectionTitle('Payment method'),
              const SizedBox(height: 8),
              for (final m in PaymentMethod.values)
                RadioListTile<PaymentMethod>(
                  value: m,
                  groupValue: state.method,
                  onChanged: (v) =>
                      context.read<CheckoutCubit>().selectMethod(v!),
                  title: Text(m.label),
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppColors.primary,
                ),
              const Divider(height: 32),
              _sectionTitle('Order note (optional)'),
              const SizedBox(height: 8),
              TextField(
                maxLines: 2,
                onChanged: (v) => context.read<CheckoutCubit>().setNotes(v),
                decoration: const InputDecoration(
                  hintText: 'e.g. Leave at the gate',
                ),
              ),
            ],
          ),
        ),
        _payBar(context, state),
      ],
    );
  }

  Widget _addAddressCard(BuildContext context) {
    return InkWell(
      onTap: () => _addAddress(context),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          children: [
            Icon(Icons.add_location_alt_outlined, color: AppColors.primary),
            SizedBox(width: 12),
            Text('Add a delivery address'),
          ],
        ),
      ),
    );
  }

  Future<void> _addAddress(BuildContext context) async {
    final added = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const AddAddressScreen()),
    );
    if (added == true && context.mounted) {
      context.read<CheckoutCubit>().load();
    }
  }

  Widget _payBar(BuildContext context, CheckoutReady state) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total', style: TextStyle(fontSize: 16)),
              Text(Format.money(subtotal),
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: state.isPlacing
                  ? null
                  : () => context.read<CheckoutCubit>().placeOrder(),
              child: state.isPlacing
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : Text('Place order · ${Format.money(subtotal)}'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String t) =>
      Text(t, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16));

  void _showSuccess(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.check_circle, color: AppColors.success, size: 64),
            SizedBox(height: 16),
            Text('Order placed!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            SizedBox(height: 8),
            Text('Thank you. You can track it under Orders.',
                textAlign: TextAlign.center),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // dialog
              Navigator.of(context).popUntil((r) => r.isFirst);
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }
}
