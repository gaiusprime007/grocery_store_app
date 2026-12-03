import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_api_services/flutter_api_services.dart';
import '../../admin/data/admin_repository.dart';
import '../../../core/theme/theme_x.dart';

import '../../../constants/app_colors.dart';
import '../../../core/di/locator.dart';
import '../../../core/utils/format.dart';
import '../../../models/orders/order_items_model.dart';
import '../../../models/orders/order_detail_model.dart';
import '../../../models/orders/orders_model.dart';
import '../../store/views/review_form_sheet.dart';
import '../../checkout/views/order_paystack_screen.dart';
import '../data/order_receipt.dart';
import '../data/order_repository.dart';
import 'orders_screen.dart' show OrderStatusBadge;

String _paymentMethodLabel(String? api) => switch (api) {
  'card' => 'Card',
  'wallet' => 'Mobile Money',
  'bank_transfer' => 'Bank Transfer',
  _ => 'Unknown',
};

String _paymentStatusLabel(String? api) => switch (api) {
  'success' => 'Paid',
  'pending' => 'Pending',
  'failed' => 'Failed',
  'refunded' => 'Refunded',
  _ => '—',
};

Color _paymentStatusColor(String? api) => switch (api) {
  'success' => AppColors.success,
  'failed' => AppColors.error,
  'refunded' => AppColors.warning,
  _ => AppColors.textSecondary,
};

/// Full order detail — destination, supplier per item, payment method +
/// transaction reference, and an itemized fee breakdown. The list screen
/// passes a lean [order] to show immediately; this screen fetches the full
/// `GET /orders/{id}` detail (payment record + seller location) on open.
class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({
    super.key,
    required this.order,
    this.asSeller = false,
  });

  final OrdersModel order;

  /// True when opened from the farm side — the customer detail endpoint is
  /// scoped to the buyer and 404s for a seller.
  final bool asSeller;

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  late OrdersModel _order = widget.order;

  /// The role-specific blocks the backend returned alongside the order.
  OrderDetail? _detail;
  bool _loading = true;
  bool _cancelling = false;
  bool _paying = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _payOrder() async {
    final id = _order.id;
    if (id == null || _paying) return;
    setState(() => _paying = true);
    try {
      final repo = sl<OrderRepository>();
      final payment = await repo.initializePayment(id);
      if (!mounted) return;
      await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => OrderPaystackScreen(url: payment.url),
      ));
      final paid = await repo.verifyPayment(payment.reference);
      await _load();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(paid ? 'Payment confirmed.' : 'Payment is not confirmed yet. Check again shortly.'),
      ));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e is ApiException ? e.message : 'Unable to open payment. Please try again.')));
    } finally {
      if (mounted) setState(() => _paying = false);
    }
  }

  Future<void> _load() async {
    final id = widget.order.id;
    if (id == null) {
      setState(() => _loading = false);
      return;
    }
    try {
      final full = await sl<OrderRepository>().fetchOrderDetail(
        id,
        asSeller: widget.asSeller,
      );
      if (mounted) {
        setState(() {
          _detail = full;
          _order = full.order;
          _loading = false;
        });
      }
    } catch (_) {
      // Keep showing the lean order passed in — just note the extra detail
      // (payment/supplier info) couldn't be refreshed.
      if (mounted)
        setState(() {
          _loading = false;
          _error = 'Some details may be out of date.';
        });
    }
  }

  /// Renders the order as a PDF receipt and offers it to save or share.
  Future<void> _downloadReceipt() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await OrderReceipt.share(order: _order, detail: _detail);
    } catch (e) {
      // Generating a receipt is never worth taking the screen down for.
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text("Couldn't create the receipt. ($e)")),
        );
    }
  }

  /// Cancel this order as the customer who placed it.
  ///
  /// Only offered while the order is still awaiting confirmation; the server
  /// enforces the same window, so a race (the farm confirms while this screen
  /// is open) comes back as a 409 whose message we show as-is.
  Future<void> _cancelAsCustomer() async {
    final id = _order.id;
    if (id == null) return;

    // The refund is the order minus what the payment cost to take, so the
    // figure is quoted before the decision rather than discovered after it.
    final preview = _detail?.paymentSummary?.refundPreview;

    final ok = await showDialog<bool>(
      context: context,
      builder: (dctx) => AlertDialog(
        title: const Text('Cancel this order?'),
        content: Text(
          preview == null
              ? 'The farm has not confirmed it yet, so you can still call it '
                    'off.'
              : 'The farm has not confirmed it yet, so you can still call it '
                    'off.\n\n'
                    '${Format.money(preview.amount)} goes back to you. '
                    '${Format.money(preview.withheld)} is kept for the '
                    'payment and processing charges already paid on this '
                    'order.',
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
    if (ok != true) return;

    setState(() => _cancelling = true);
    try {
      await sl<OrderRepository>().cancelOrder(id);
      if (!mounted) return;
      setState(() {
        _order = _order.copyWith(status: OrderStatus.cancelled);
        _cancelling = false;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              preview == null
                  ? 'Order cancelled.'
                  : 'Order cancelled. ${Format.money(preview.amount)} is on '
                        'its way back to you.',
            ),
          ),
        );
      // Pull the refund record the server just wrote.
      _load();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _cancelling = false);
      // Most likely the farm confirmed it moments ago — refresh so the screen
      // stops offering an action that no longer exists.
      _load();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  /// Advance (or cancel) this order, then reflect the new status in place.
  Future<void> _setStatus(OrderStatus next) async {
    final id = _order.id;
    if (id == null) return;
    try {
      await sl<AdminRepository>().updateOrderStatus(id, next);
      if (mounted) setState(() => _order = _order.copyWith(status: next));
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = _order;
    final detail = _detail;
    // Present only for the role the backend sent them to.
    final summary = detail?.paymentSummary;
    final farms = detail?.farms ?? const <OrderFarm>[];
    final customer = detail?.customer;
    final shipTo = detail?.deliveryAddress;
    final timeline = detail?.timeline ?? const <OrderStatusEvent>[];
    final id = order.id ?? '';
    final shortId = id.replaceAll('-', '').isEmpty
        ? ''
        : id
              .replaceAll('-', '')
              .substring(0, id.replaceAll('-', '').length.clamp(0, 6))
              .toUpperCase();

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        title: Text('Order ORD-$shortId'),
        actions: [
          // A receipt people can keep: the same record the screen shows,
          // rendered as a PDF and handed to the platform's save/share sheet.
          PopupMenuButton<String>(
            tooltip: 'More',
            icon: const Icon(Icons.more_vert),
            onSelected: (v) {
              if (v == 'receipt') _downloadReceipt();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'receipt',
                child: Row(
                  children: [
                    Icon(Icons.download_outlined, size: 20),
                    SizedBox(width: 10),
                    Text('Download receipt'),
                  ],
                ),
              ),
            ],
          ),
          if (_loading)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (!widget.asSeller && order.status == OrderStatus.confirmed && summary?.status != 'success' && summary?.status != 'refunded')
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: ElevatedButton(
                  onPressed: _paying ? null : _payOrder,
                  child: Text(_paying ? 'Opening payment…' : 'Proceed to payment'),
                ),
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    color: AppColors.warning,
                    fontSize: 12.5,
                  ),
                ),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Neither child used to flex, so a long timestamp next to a
                // long status ("Awaiting confirmation") overflowed the row on
                // a phone. The date gives way first — it can ellipsize; the
                // status can't say less than it says.
                Expanded(
                  child: Text(
                    Format.date(order.createdAt),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: context.textSecondary),
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(child: OrderStatusBadge(status: order.status)),
              ],
            ),

            // A farm can move the order from here too — it shouldn't have to
            // back out to the list to advance an order it is looking at.
            if (widget.asSeller && !order.status.isTerminal) ...[
              const SizedBox(height: 16),
              _SellerActions(order: order, onChanged: (s) => _setStatus(s)),
            ],

            // The customer's own way out, open only until the farm confirms.
            if (!widget.asSeller && order.status.isCancellable) ...[
              const SizedBox(height: 16),
              _CustomerCancel(busy: _cancelling, onCancel: _cancelAsCustomer),
            ],

            const SizedBox(height: 20),

            if (order.items.isNotEmpty) ...[
              _card(
                title: 'Items',
                child: Column(
                  children: order.items
                      .map(
                        (item) => _itemRow(
                          context,
                          item,
                          canRate: order.status == OrderStatus.delivered,
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // ── Money ──────────────────────────────────────────────────
            // Customers only. A farm sees what it has to fulfil and who to
            // deliver to; the platform's service charge and Paystack's cut
            // are not its business, so the backend doesn't send them and
            // there is nothing to render here.
            if (summary != null) ...[
              _card(
                title: 'Payment summary',
                child: Column(
                  children: [
                    _kv('Subtotal', Format.money(summary.subtotal)),
                    _kv('Delivery charge', Format.money(summary.deliveryFee)),
                    _kv('Service charge', Format.money(summary.serviceFee)),
                    _kv(
                      'Transaction fee',
                      Format.money(summary.transactionFee),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Divider(height: 1),
                    ),
                    _kv('Total paid', Format.money(summary.total), bold: true),
                    // A cancelled order got money back; showing the total on
                    // its own would overstate what the customer is out.
                    if (summary.refund != null) ...[
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Divider(height: 1),
                      ),
                      _kv(
                        summary.refund!.isDone
                            ? 'Refunded'
                            : 'Refund in progress',
                        '− ${Format.money(summary.refund!.amount)}',
                      ),
                      if (summary.refund!.withheld > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '${Format.money(summary.refund!.withheld)} kept '
                              'for payment and processing charges.',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: context.textSecondary,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _card(
                title: 'Payment',
                child: Column(
                  children: [
                    _kv(
                      'Method',
                      _paymentMethodLabel(
                        summary.method ?? order.paymentMethod,
                      ),
                    ),
                    if (summary.reference != null)
                      InkWell(
                        onTap: () {
                          Clipboard.setData(
                            ClipboardData(text: summary.reference!),
                          );
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              const SnackBar(
                                content: Text('Transaction ID copied'),
                              ),
                            );
                        },
                        // Shortened on screen, so give the reader a way to
                        // get the whole thing.
                        child: _kv(
                          'Transaction ID',
                          summary.reference!,
                          monospace: true,
                        ),
                      ),
                    if (order.paymentProvider != null)
                      _kv('Network', order.paymentProvider!.toUpperCase()),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Status',
                            style: TextStyle(color: context.textSecondary),
                          ),
                          Text(
                            _paymentStatusLabel(summary.status),
                            style: TextStyle(
                              fontWeight: FontWeight.w400,
                              color: _paymentStatusColor(summary.status),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Who the customer bought from, and where that farm is.
            if (farms.isNotEmpty) ...[
              _card(
                title: farms.length == 1 ? 'Farm' : 'Farms',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final f in farms) ...[
                      Text(
                        f.name ?? 'Farm',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      if (f.location != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            f.location!,
                            style: TextStyle(color: context.textSecondary),
                          ),
                        ),
                      if (f.phoneNumber != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            f.phoneNumber!,
                            style: TextStyle(color: context.textSecondary),
                          ),
                        ),
                      if (f != farms.last) const Divider(height: 20),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // The farm's own goods total — NOT a payment summary.
            if (detail?.itemsTotal != null) ...[
              _card(
                title: 'Your items',
                child: _kv(
                  'Goods total',
                  Format.money(detail!.itemsTotal),
                  bold: true,
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Farm-side only: who to call about this delivery.
            if (customer != null) ...[
              _card(
                title: 'Customer',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customer.name ?? '—',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    if (customer.phoneNumber != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            Icon(
                              Icons.phone_outlined,
                              size: 16,
                              color: context.icon,
                            ),
                            const SizedBox(width: 6),
                            Text(customer.phoneNumber!),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Where it is going (farm view sends this as its own block).
            if (shipTo != null) ...[
              _card(
                title: 'Delivery address',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (shipTo.label != null && shipTo.label!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          shipTo.label!,
                          style: const TextStyle(fontWeight: FontWeight.w400),
                        ),
                      ),
                    Text(shipTo.oneLine.isEmpty ? '—' : shipTo.oneLine),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // How the delivery progressed.
            if (timeline.isNotEmpty) ...[
              _card(
                title: 'Tracking',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final e in timeline)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text(e.label)),
                            Text(
                              Format.date(e.createdAt),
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
              const SizedBox(height: 16),
            ],

            if (shipTo == null && order.address != null)
              _card(
                title: 'Delivery destination',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (order.address!.label != null &&
                        order.address!.label!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          order.address!.label!,
                          style: const TextStyle(fontWeight: FontWeight.w400),
                        ),
                      ),
                    Text(
                      order.address!.oneLine.isEmpty
                          ? '—'
                          : order.address!.oneLine,
                    ),
                  ],
                ),
              ),

            if (order.notes != null && order.notes!.isNotEmpty) ...[
              const SizedBox(height: 16),
              _card(title: 'Note', child: Text(order.notes!)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _card({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _itemRow(
    BuildContext context,
    OrderItemsModel item, {
    required bool canRate,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${item.name}  ×${item.quantity}',
                  style: const TextStyle(fontWeight: FontWeight.w400),
                ),
                if (item.sellerName != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    [
                      item.sellerName,
                      item.sellerLocation,
                    ].where((e) => e != null && e.isNotEmpty).join(' · '),
                    style: TextStyle(
                      color: context.textSecondary,
                      fontSize: 12.5,
                    ),
                  ),
                ],
                if (canRate && item.productId != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: TextButton.icon(
                      onPressed: () =>
                          showReviewFormSheet(context, item.productId!),
                      icon: const Icon(Icons.star_outline_rounded, size: 16),
                      label: const Text('Rate'),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        alignment: Alignment.centerLeft,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            Format.money(item.lineTotal),
            style: const TextStyle(fontWeight: FontWeight.w400),
          ),
        ],
      ),
    );
  }

  Widget _kv(String k, String v, {bool bold = false, bool monospace = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: TextStyle(color: context.textSecondary)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              v,
              textAlign: TextAlign.right,
              // A Paystack reference is 40 characters of UUID; wrapping it
              // put a second line hard against its own label. One line,
              // clipped at the front so the distinctive end stays readable.
              maxLines: 1,
              overflow: monospace ? TextOverflow.ellipsis : TextOverflow.clip,
              softWrap: !monospace,
              style: TextStyle(
                fontSize: bold ? 16 : 14,
                fontFamily: monospace ? 'monospace' : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The customer's cancel control, shown only while the order is still
/// awaiting confirmation. Once a farm accepts, produce is being picked
/// against this order and the window is closed — so the button goes away
/// rather than sitting there failing.
class _CustomerCancel extends StatelessWidget {
  const _CustomerCancel({required this.busy, required this.onCancel});

  final bool busy;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'You can still cancel while the farm has not confirmed this '
              'order.',
              style: TextStyle(color: context.textSecondary, fontSize: 12.5),
            ),
          ),
          const SizedBox(width: 10),
          busy
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : OutlinedButton(
                  onPressed: onCancel,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                    visualDensity: VisualDensity.compact,
                    // The app theme sizes buttons with Size.fromHeight(54),
                    // whose *width* is infinity — meant for full-width
                    // buttons in a Column. A Row hands its non-flex children
                    // unbounded width, so that infinity reached the Material
                    // and threw "BoxConstraints forces an infinite width".
                    minimumSize: const Size(0, 40),
                  ),
                  child: const Text('Cancel order'),
                ),
        ],
      ),
    );
  }
}

/// The same two controls the farm's order list offers — the next step on the
/// left, cancel on the right — so an order can be moved from either place.
class _SellerActions extends StatelessWidget {
  const _SellerActions({required this.order, required this.onChanged});

  final OrdersModel order;
  final ValueChanged<OrderStatus> onChanged;

  @override
  Widget build(BuildContext context) {
    final advance = order.status.next;

    return Row(
      children: [
        if (advance != null)
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: ActionChip(
                label: Text(advance.actionLabel),
                // Coloured by the status it moves the order into.
                labelStyle: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: advance.color,
                ),
                visualDensity: VisualDensity.compact,
                side: BorderSide(color: advance.color.withValues(alpha: 0.45)),
                backgroundColor: advance.color.withValues(alpha: 0.10),
                onPressed: () => onChanged(advance),
              ),
            ),
          )
        else
          const Spacer(),
        // Only while the farm hasn't confirmed it — after that the order is
        // already being put together and cancelling is no longer an option.
        if (order.status.isCancellable)
          IconButton(
            tooltip: 'Cancel order',
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.close, size: 20),
            color: AppColors.error,
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (dctx) => AlertDialog(
                  title: const Text('Cancel this order?'),
                  content: const Text(
                    'The customer will be notified and your earnings for this '
                    'order are reversed. This cannot be undone.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dctx, false),
                      child: const Text('Keep order'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(dctx, true),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.error,
                      ),
                      child: const Text('Cancel order'),
                    ),
                  ],
                ),
              );
              if (ok == true) onChanged(OrderStatus.cancelled);
            },
          ),
      ],
    );
  }
}
