import 'package:flutter/material.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../core/theme/theme_x.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../models/orders/orders_model.dart';
import '../../orders/views/order_details_screen.dart';
import '../../orders/views/orders_screen.dart' show OrderStatusBadge;
import '../cubit/admin_orders_cubit.dart';

/// Farm order fulfilment — filter by stage and advance an order's status.
///
/// Only orders containing this farm's products appear here, and the amount
/// shown is this farm's own share of each order (the backend scopes both).
class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

/// `shipped` became `inTransit` — it now covers the whole on-the-road part of
/// the lifecycle (picked up / en route / arrived).
/// One filter per status, plus "All".
///
/// The old grouping ("To fulfil", "In transit") hid the actual statuses — a
/// farm could see a Confirmed badge on a card with no Confirmed filter to
/// match it. Now the pills, the badges and the action buttons all name and
/// colour the same nine states.
class _Filter {
  const _Filter(this.status);

  /// null is the "All" pill.
  final OrderStatus? status;

  static const all = _Filter(null);
  static final values = <_Filter>[
    all,
    for (final s in OrderStatus.values) _Filter(s),
  ];

  String get label => status?.label ?? 'All';

  /// Pills carry their status colour; "All" uses the brand green.
  Color get color => status?.color ?? AppColors.primary;

  bool matches(OrderStatus s) => status == null || s == status;

  @override
  bool operator ==(Object other) => other is _Filter && other.status == status;

  @override
  int get hashCode => status.hashCode;
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  _Filter _filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bg,
      body: SafeArea(
        child: BlocConsumer<AdminOrdersCubit, AdminOrdersState>(
          listener: (context, state) {
            if (state is AdminOrdersError) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            final all = state is AdminOrdersLoaded
                ? state.orders
                : <OrdersModel>[];
            final visible = all
                .where((o) => _filter.matches(o.status))
                .toList();
            // The header count is "still needs the farm to act" — anything
            // not yet out for delivery and not finished. The grouped filter
            // this used to borrow from is gone; the rule lives here now.
            final toFulfil = all
                .where(
                  (o) =>
                      o.status == OrderStatus.pending ||
                      o.status == OrderStatus.confirmed ||
                      o.status == OrderStatus.processing ||
                      o.status == OrderStatus.packaged,
                )
                .length;

            return Column(
              children: [
                _Header(total: all.length, toFulfil: toFulfil),
                _FilterBar(
                  selected: _filter,
                  onSelect: (f) => setState(() => _filter = f),
                ),
                Expanded(child: _body(context, state, visible)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    AdminOrdersState state,
    List<OrdersModel> visible,
  ) {
    if (state is AdminOrdersLoading) {
      return const SkeletonList(itemCount: 4);
    }
    if (state is AdminOrdersError) {
      return EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load orders',
        message: state.message,
        onRetry: () => context.read<AdminOrdersCubit>().load(),
      );
    }
    if (visible.isEmpty) {
      return EmptyState(
        icon: Icons.receipt_long_outlined,
        title: _filter == _Filter.all ? 'No orders yet' : 'Nothing here',
        message: _filter == _Filter.all
            ? 'Orders containing your products will appear here.'
            : 'No ${_filter.label.toLowerCase()} orders right now.',
      );
    }
    return RefreshIndicator(
      onRefresh: () => context.read<AdminOrdersCubit>().load(),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        itemCount: visible.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) => _orderCard(context, visible[i]),
      ),
    );
  }

  Widget _orderCard(BuildContext context, OrdersModel o) {
    final raw = (o.id ?? '').replaceAll('-', '');
    final code = raw.isEmpty
        ? '—'
        : 'ORD-${raw.substring(0, raw.length.clamp(0, 6)).toUpperCase()}';
    final next = _nextStatuses(o.status);
    // The one forward step, and whether cancelling is still allowed — the two
    // ends of the action row.
    final advance = next.where((s) => s != OrderStatus.cancelled).firstOrNull;
    final canCancel = next.contains(OrderStatus.cancelled);

    return Container(
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => OrderDetailsScreen(order: o, asSeller: true),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (o.itemsLabel.isNotEmpty) ...[
                          Text(
                            o.itemsLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                        ],
                        Text(
                          code,
                          style: TextStyle(
                            fontWeight: FontWeight.w400,
                            fontSize: o.itemsLabel.isEmpty ? 15.5 : 13,
                            color: o.itemsLabel.isEmpty
                                ? context.textPrimary
                                : context.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          Format.date(o.createdAt),
                          style: TextStyle(
                            color: context.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        Format.money(o.totalAmount),
                        style: const TextStyle(
                          fontWeight: FontWeight.w400,
                          fontSize: 16,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      OrderStatusBadge(status: o.status),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (next.isNotEmpty) ...[
            const Divider(height: 1, indent: 16, endIndent: 16),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: Row(
                children: [
                  // The next step, named — "Mark as" was a label doing no work
                  // when the status itself says what happens.
                  if (advance != null)
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: ActionChip(
                          label: Text(advance.actionLabel),
                          // Coloured by the status it moves the order INTO,
                          // so "Confirm" is the same blue as Confirmed.
                          labelStyle: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: advance.color,
                          ),
                          visualDensity: VisualDensity.compact,
                          side: BorderSide(
                            color: advance.color.withValues(alpha: 0.45),
                          ),
                          backgroundColor: advance.color.withValues(
                            alpha: 0.10,
                          ),
                          onPressed: o.id == null
                              ? null
                              : () => context
                                    .read<AdminOrdersCubit>()
                                    .updateStatus(o.id!, advance),
                        ),
                      ),
                    )
                  else
                    const Spacer(),

                  // Cancelling is destructive and rare, so it's an icon at the
                  // far end rather than a chip sitting beside the happy path.
                  if (canCancel)
                    IconButton(
                      tooltip: 'Cancel order',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.close, size: 20),
                      color: AppColors.error,
                      onPressed: o.id == null
                          ? null
                          : () => _confirmCancel(context, o),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Cancelling asks first — it reverses the farm's settlement for the order.
  Future<void> _confirmCancel(BuildContext context, OrdersModel o) async {
    final cubit = context.read<AdminOrdersCubit>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dctx) => AlertDialog(
        title: const Text('Cancel this order?'),
        content: const Text(
          'The customer will be notified and your earnings for this order '
          'are reversed. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dctx, false),
            child: const Text('Keep order'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Cancel order'),
          ),
        ],
      ),
    );
    if (ok == true && o.id != null) {
      await cubit.updateStatus(o.id!, OrderStatus.cancelled);
    }
  }

  /// Mirrors the backend's allowed transitions — offering an illegal jump
  /// would just produce a server error.
  ///
  /// The delivery lifecycle advances one step at a time (see OrderStatusX.next,
  /// which mirrors ORDER_FLOW on the server). Cancelling is only offered while
  /// the order is still awaiting confirmation — see OrderStatus.isCancellable.
  List<OrderStatus> _nextStatuses(OrderStatus current) {
    if (current.isTerminal) return const [];
    final next = current.next;
    return [
      if (next != null) next,
      // Was: cancellable from any non-terminal status.
      //   OrderStatus.cancelled,
      if (current.isCancellable) OrderStatus.cancelled,
    ];
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.total, required this.toFulfil});
  final int total;
  final int toFulfil;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
      decoration: BoxDecoration(color: context.surface),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Orders',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            toFulfil > 0
                ? '$toFulfil awaiting fulfilment · $total total'
                : '$total order${total == 1 ? '' : 's'}',
            style: TextStyle(
              color: toFulfil > 0 ? AppColors.warning : context.textSecondary,
              fontSize: 14.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.selected, required this.onSelect});
  final _Filter selected;
  final ValueChanged<_Filter> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.surface,
      padding: const EdgeInsets.only(bottom: 12),
      child: SizedBox(
        height: 36,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: _Filter.values.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final f = _Filter.values[i];
            final active = f == selected;
            // Each pill carries its own status colour, so the filter, the
            // badge on the card and the button that sets that status all
            // read as the same thing.
            final tint = f.color;
            return GestureDetector(
              onTap: () => onSelect(f),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: active ? tint : tint.withValues(alpha: 0.35),
                    width: 1.5,
                  ),
                  color: active ? tint : tint.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  f.label,
                  style: TextStyle(
                    color: active ? Colors.white : tint,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
