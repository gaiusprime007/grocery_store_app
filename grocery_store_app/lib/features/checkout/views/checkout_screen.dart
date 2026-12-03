import 'package:flutter/material.dart';
import '../data/fee_breakdown.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../core/theme/theme_x.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/di/locator.dart';
import '../../../core/utils/format.dart';
import '../../auth/bloc/bloc/auth_bloc.dart';
import '../../auth/bloc/state/auth_state.dart';
import '../../cart/cubit/cart_cubit.dart';
import '../../profile/views/add_address_screen.dart';
import '../cubit/checkout_cubit.dart';
import 'payment_method_screen.dart';

/// Checkout: pick address + payment method, then place the order. Card payments
/// run the server-verified Paystack flow.
class CheckoutScreen extends StatelessWidget {
  // No longer takes a client-side `subtotal`: every figure on this screen
  // comes from the backend quote.
  //   const CheckoutScreen({super.key, required this.subtotal});
  //   final double subtotal;
  const CheckoutScreen({super.key});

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
        chargeRepo: sl(),
        customerEmail: email,
      )..load(),
      child: const _CheckoutView(),
    );
  }
}

class _CheckoutView extends StatelessWidget {
  const _CheckoutView();

  // Removed: the screen duplicated the backend's delivery fee to show a
  // pre-payment total. Totals now come from /payments/estimate via
  // CheckoutReady.quote, so there is one price and the backend owns it.
  //   static const double _deliveryFee = 10.0;

  Future<void> _runPayment(BuildContext context) async {
    final authState = context.read<AuthBloc>().state;
    final email = authState is Authenticated
        ? (authState.user.email ??
              '${authState.user.phoneNumber ?? 'customer'}@grocerystore.app')
        : 'customer@grocerystore.app';
    final cubit = context.read<CheckoutCubit>();
    final addressId = cubit.selectedAddressId;
    if (addressId == null) return; // guarded by placeOrder() before this fires
    final state = cubit.state;
    final fulfilment = state is CheckoutReady
        ? state.fulfilment.api
        : Fulfilment.delivery.api;

    final outcome = await Navigator.of(context)
        .push<({String reference, String method})>(
          MaterialPageRoute(
            builder: (_) => PaymentMethodScreen(
              email: email,
              addressId: addressId,
              fulfilment: fulfilment,
            ),
          ),
        );
    if (context.mounted) {
      context.read<CheckoutCubit>().onPaymentReturn(
        success: outcome != null,
        apiMethod: outcome?.method,
        reference: outcome?.reference,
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
              await _runPayment(context);
            } else if (state is CheckoutSuccess) {
              context.read<CartCubit>().load(); // cart is emptied server-side
              _showSuccess(context, orderCount: state.orders.length);
            } else if (state is CheckoutFailure) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            if (state is CheckoutLoading) {
              return const SkeletonDetail();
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
              // Delivery or pickup, chosen before the address — it changes
              // what the address means and whether delivery is charged.
              _sectionTitle('How would you like to get it?'),
              const SizedBox(height: 8),
              Builder(
                builder: (context) {
                  // A farm in the basket that doesn't deliver here makes
                  // delivery impossible for this order — so the choice is
                  // disabled rather than offered and then refused at payment.
                  final quote = state.quote;
                  // Delivery is only off when *no* farm in the basket serves
                  // this address. When some do, the basket is mixed: they are
                  // delivered and the rest are collected.
                  final deliveryOff = quote != null && !quote.deliveryAvailable;
                  final blocked =
                      quote?.collected
                          .where((f) => f.forcedPickup)
                          .map((f) => f.farmName)
                          .toList() ??
                      const <String>[];

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          for (final f in Fulfilment.values) ...[
                            if (f != Fulfilment.values.first)
                              const SizedBox(width: 10),
                            Expanded(
                              child: _FulfilmentCard(
                                selected: state.fulfilment == f,
                                enabled:
                                    !(deliveryOff && f == Fulfilment.delivery),
                                icon: f == Fulfilment.delivery
                                    ? Icons.local_shipping_outlined
                                    : Icons.storefront_outlined,
                                title: f.label,
                                subtitle: f == Fulfilment.delivery
                                    ? (deliveryOff
                                          ? 'Not available for these items'
                                          : 'Brought to your address')
                                    : 'Collect from the farm — no delivery fee',
                                onTap: () => context
                                    .read<CheckoutCubit>()
                                    .selectFulfilment(f),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (blocked.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          '${blocked.join(', ')} '
                          '${blocked.length == 1 ? "doesn't" : "don't"} '
                          'deliver to this address'
                          '${deliveryOff ? '. Collect from the farm, or choose another address.' : ', so those items are set to collection. The rest is delivered as normal.'}',
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.35,
                            color: context.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: 18),

              // Addresses, per farm.
              //
              // A basket spanning two farms is two orders, so one can be
              // delivered while the other is collected. Each half shows the
              // address that actually applies to it: the customer's for what
              // is being delivered, the farm's for what is being collected.
              Builder(
                builder: (context) {
                  final quote = state.quote;

                  // Before the first quote lands, fall back to what the
                  // customer picked — there is nothing per-farm to show yet.
                  final delivered = quote?.delivered;
                  final collected = quote?.collected;
                  final showDelivery = quote == null
                      ? state.fulfilment == Fulfilment.delivery
                      : delivered!.isNotEmpty;
                  final showPickup = quote == null
                      ? state.fulfilment == Fulfilment.pickup
                      : collected!.isNotEmpty;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (showDelivery) ...[
                        _sectionTitle(
                          quote != null && quote.isMixed
                              ? 'Delivered to you'
                              : 'Delivery address',
                        ),
                        if (quote != null && quote.isMixed) ...[
                          const SizedBox(height: 4),
                          Text(
                            delivered!.map((f) => f.farmName).join(', '),
                            style: TextStyle(
                              fontSize: 12.5,
                              color: context.textSecondary,
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        if (state.addresses.isEmpty)
                          _addAddressCard(context)
                        else
                          ...state.addresses.map(
                            (a) => RadioListTile<String>(
                              value: a.id!,
                              groupValue: state.selectedAddressId,
                              onChanged: (v) => context
                                  .read<CheckoutCubit>()
                                  .selectAddress(v!),
                              title: Text(a.oneLine),
                              subtitle: a.isDefault
                                  ? const Text('Default')
                                  : null,
                              contentPadding: EdgeInsets.zero,
                              activeColor: AppColors.primary,
                            ),
                          ),
                        if (state.addresses.isNotEmpty)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: () => _addAddress(context),
                              icon: const Icon(Icons.add),
                              label: const Text('Add new address'),
                            ),
                          ),
                      ],

                      if (showDelivery && showPickup)
                        const SizedBox(height: 18),

                      if (showPickup) ...[
                        _sectionTitle('Pick up from'),
                        const SizedBox(height: 8),
                        if (quote == null)
                          const Skeleton(height: 72, radius: 14)
                        else
                          ...collected!.map((f) => _PickupFarmCard(farm: f)),
                        // Still collected on a pickup order: it's the contact
                        // record on the order, not where anything is sent.
                        if (!showDelivery) ...[
                          const SizedBox(height: 2),
                          if (state.addresses.isEmpty)
                            _addAddressCard(context)
                          else
                            Text(
                              'Contact address: '
                              '${state.addresses.firstWhere((a) => a.id == state.selectedAddressId, orElse: () => state.addresses.first).oneLine}',
                              style: TextStyle(
                                fontSize: 12,
                                color: context.textSecondary,
                              ),
                            ),
                        ],
                      ],
                    ],
                  );
                },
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
          border: Border.all(color: context.border),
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
    final added = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const AddAddressScreen()));
    if (added == true && context.mounted) {
      context.read<CheckoutCubit>().load();
    }
  }

  Widget _payBar(BuildContext context, CheckoutReady state) {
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Subtotal + delivery', style: TextStyle(fontSize: 16)),
              Text(
                state.quote == null
                    ? '—'
                    : Format.money(
                        state.quote!.subtotal + state.quote!.deliveryFee,
                      ),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Payment is available after each farm accepts its order.',
            style: TextStyle(fontSize: 12, color: context.textSecondary),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: state.isPlacing
                  ? null
                  // Cancellation closes the moment the farm confirms, which is
                  // often minutes after paying. Saying so here — once, before
                  // any money moves — is fairer than explaining it afterwards.
                  //   : () => context.read<CheckoutCubit>().placeOrder(),
                  : () async {
                      final cubit = context.read<CheckoutCubit>();
                      if (await _confirmCancellationPolicy(context)) {
                        cubit.placeOrder();
                      }
                    },
              child: state.isPlacing
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Place order'),
            ),
          ),
        ],
      ),
    );
  }

  /// Tells the customer, before they pay, that the cancellation window shuts
  /// as soon as a farm accepts the order. Returns true to go ahead.
  Future<bool> _confirmCancellationPolicy(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dctx) => AlertDialog(
        title: const Text('Before placing your order'),
        content: const Text(
          'You can cancel this order while it is still awaiting '
          'confirmation.\n\n'
          'Once the farm accepts it, payment becomes available and the order '
          'can no longer be cancelled.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dctx, false),
            child: const Text('Go back'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dctx, true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Widget _sectionTitle(String t) => Text(
    t,
    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
  );

  void _showSuccess(BuildContext context, {int orderCount = 1}) {
    // A basket spanning two farms becomes two orders, each delivered by its
    // own farm — say so, or the extra row under Orders looks like a bug.
    final split = orderCount > 1;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: AppColors.success, size: 64),
            const SizedBox(height: 16),
            Text(
              split ? '$orderCount orders placed!' : 'Order placed!',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              split
                  ? 'Your items come from $orderCount farms, so they were '
                        'placed as $orderCount orders — each delivered '
                        'separately. Pay for each after the farm accepts it.'
                  : 'The farm will review your order. You can pay from Orders after it accepts.',
              textAlign: TextAlign.center,
            ),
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

/// One of the two fulfilment choices.
class _FulfilmentCard extends StatelessWidget {
  const _FulfilmentCard({
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.enabled = true,
  });

  final bool selected;

  /// False greys the card and stops it being chosen — delivery, when no farm
  /// in the basket will deliver to the chosen address.
  final bool enabled;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final on = enabled && selected;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: enabled ? onTap : null,
      child: Opacity(
        opacity: enabled ? 1 : 0.5,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: on
                ? AppColors.primary.withValues(alpha: 0.08)
                : context.surface,
            border: Border.all(
              color: on ? AppColors.primary : context.border,
              width: on ? 1.6 : 1,
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                color: on ? AppColors.primary : context.icon,
                size: 20,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: on ? AppColors.primary : context.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(fontSize: 11.5, color: context.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A farm the customer collects from, with where to find it.
class _PickupFarmCard extends StatelessWidget {
  const _PickupFarmCard({required this.farm});

  final FarmFulfilment farm;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: context.mint,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.storefront_outlined,
              size: 18,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  farm.farmName,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  // A farm that signed up before locations were collected has
                  // none; the phone number is then the way to find it.
                  farm.location ?? 'Call the farm for directions',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: context.textSecondary,
                  ),
                ),
                if (farm.phone != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.phone_outlined, size: 14, color: context.icon),
                      const SizedBox(width: 5),
                      Text(
                        farm.phone!,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: context.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
                if (farm.forcedPickup) ...[
                  const SizedBox(height: 6),
                  Text(
                    // Pickup they didn't choose — say why, or the order looks
                    // like it ignored them.
                    "Doesn't deliver to your address, so these items are "
                    'collected. No delivery charge for them.',
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.3,
                      color: AppColors.warning,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
