import 'package:flutter/material.dart';
import '../../orders/views/order_details_screen.dart';
import 'admin_shell.dart';
import 'dart:async';
import '../../notifications/views/notifications_screen.dart';
import '../../notifications/data/notification_stream.dart';
import '../../notifications/data/notification_repository.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../core/theme/theme_x.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../models/orders/orders_model.dart';
import '../../../models/products/product_inventory.dart';
import '../../auth/bloc/bloc/auth_bloc.dart';
import '../../auth/bloc/state/auth_state.dart';
import '../../orders/views/orders_screen.dart' show OrderStatusBadge;
import '../cubit/admin_inventory_cubit.dart';
import '../cubit/admin_orders_cubit.dart';
import '../cubit/admin_products_cubit.dart';
import '../data/settlement_repository.dart';
import '../../../models/settlements/earnings_period.dart';
import '../../../core/di/locator.dart';
import '../data/payout_repository.dart';
import '../cubit/payout_cubit.dart';
import 'admin_profile_screen.dart';

/// Farm overview — what the farmer needs to act on today: money earned,
/// orders waiting to be fulfilled, and stock about to run out.
class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final user = authState is Authenticated ? authState.user : null;

    return Scaffold(
      backgroundColor: context.bg,
      body: RefreshIndicator(
        onRefresh: () async {
          context.read<AdminOrdersCubit>().load();
          context.read<AdminProductsCubit>().load();
          context.read<AdminInventoryCubit>().load();
        },
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _Header(farmName: user?.farmDisplayName ?? 'Your farm'),
            Transform.translate(
              offset: const Offset(0, -34),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: const [
                    _EarningsCard(),
                    SizedBox(height: 16),
                    // Under the earnings card: it explains why a number up
                    // there hasn't reached the farm's account.
                    _PayoutSetupBanner(),
                    _StatsRow(),
                    SizedBox(height: 20),
                    _NeedsAttention(),
                    SizedBox(height: 20),
                    _RecentOrders(),
                    SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.farmName});
  final String farmName;

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.of(context).padding.top + 18,
        20,
        56,
      ),
      decoration: const BoxDecoration(color: AppColors.primary),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _greeting,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 14.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      farmName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              // The farm had no way into its notifications at all, though the
              // backend has been serving it new-order events all along.
              const _FarmNotificationBell(),
            ],
          ),
        ],
      ),
    );
  }
}

/// Tells a farm it has no payout account, every time it opens the dashboard.
///
/// A farm without one still sells normally — the customer is never blocked —
/// but its share can't be split to it at charge time, so the money waits in
/// the platform account until an account exists. That is a state the farm
/// should not discover weeks later from a missing payment, so it is said
/// plainly, on the first screen after signing in, and it stays until fixed.
class _PayoutSetupBanner extends StatefulWidget {
  const _PayoutSetupBanner();

  @override
  State<_PayoutSetupBanner> createState() => _PayoutSetupBannerState();
}

class _PayoutSetupBannerState extends State<_PayoutSetupBanner> {
  bool? _hasAccount;
  double _held = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final methods = await sl<PayoutRepository>().fetch();
      // Held earnings only matter as a number to name; a failure to read them
      // must not hide the banner itself.
      double held = 0;
      try {
        held = (await sl<SettlementRepository>().fetchEarnings()).netHeld;
      } catch (_) {}
      if (mounted) {
        setState(() {
          _hasAccount = methods.any((m) => m.isDefault);
          _held = held;
        });
      }
    } catch (_) {
      // Unknown — say nothing rather than nag a farm that may be set up.
      if (mounted) setState(() => _hasAccount = true);
    }
  }

  Future<void> _openPayouts() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => PayoutCubit(repo: sl())..load(),
          child: const PayoutMethodsScreen(),
        ),
      ),
    );
    // They may have added one while they were in there.
    _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasAccount != false) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.45)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: _openPayouts,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: AppColors.warning,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Add a payout account',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _held > 0
                            ? '${Format.money(_held)} of your earnings is '
                                  'waiting to be paid out. Add an account and '
                                  "we'll send it straight across."
                            : "You can sell without one, but we can't pay you "
                                  'until you add the account your money '
                                  'should go to.',
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.35,
                          color: context.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: context.textSecondary,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Money actually earned, read from the backend settlement ledger — the real
/// record of what Paystack split to this farm, not a client-side estimate
/// derived from order status.
///
/// Four windows, swiped horizontally: all time, this month, this week, today.
/// Each shows how it compares with the window before it, because "GH₵420 this
/// week" only means something next to last week's number. The platform's 2%
/// cut used to sit here; it is our accounting, not the farm's, and every line
/// on this card should be money the farm can act on.
class _EarningsCard extends StatefulWidget {
  const _EarningsCard();

  @override
  State<_EarningsCard> createState() => _EarningsCardState();
}

class _EarningsCardState extends State<_EarningsCard> {
  final _pager = PageController();
  FarmEarningsPeriods? _periods;
  bool _failed = false;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final p = await sl<SettlementRepository>().fetchPeriods();
      if (mounted) setState(() => _periods = p);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final periods = _periods;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: periods == null
          ? _EarningsPlaceholder(failed: _failed)
          : Column(
              children: [
                // A fixed height keeps the dashboard from jumping as pages
                // with and without a change line swap past each other.
                SizedBox(
                  height: 108,
                  child: PageView(
                    controller: _pager,
                    onPageChanged: (i) => setState(() => _page = i),
                    children: [
                      for (final p in periods.all) _EarningsPage(period: p),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                _PageDots(count: periods.all.length, index: _page),
              ],
            ),
    );
  }
}

class _EarningsPlaceholder extends StatelessWidget {
  const _EarningsPlaceholder({required this.failed});
  final bool failed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 108,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Earnings',
            style: TextStyle(color: context.textSecondary, fontSize: 13.5),
          ),
          const SizedBox(height: 6),
          Text(
            failed ? '—' : '…',
            style: const TextStyle(fontSize: 32, color: AppColors.primaryDark),
          ),
          const SizedBox(height: 8),
          Text(
            failed
                ? "Couldn't load earnings just now."
                : 'Loading your settled earnings…',
            style: TextStyle(color: context.textSecondary, fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}

/// One window of the card: its label, the amount, and the change against the
/// window before it.
class _EarningsPage extends StatelessWidget {
  const _EarningsPage({required this.period});
  final EarningsPeriod period;

  @override
  Widget build(BuildContext context) {
    final orders = period.orders;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                period.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: context.textSecondary, fontSize: 13.5),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: context.mint,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$orders paid order${orders == 1 ? '' : 's'}',
                style: const TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 11.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          Format.money(period.net),
          style: const TextStyle(fontSize: 32, color: AppColors.primaryDark),
        ),
        const SizedBox(height: 8),
        if (orders == 0 && period.change == null)
          Text(
            'Earnings appear here once a paid order comes in.',
            style: TextStyle(color: context.textSecondary, fontSize: 12.5),
          )
        else
          _ChangeLine(period: period),
      ],
    );
  }
}

/// Up in green, down in red, flat as plain text — and nothing at all when
/// there is no earlier period to compare against.
class _ChangeLine extends StatelessWidget {
  const _ChangeLine({required this.period});
  final EarningsPeriod period;

  @override
  Widget build(BuildContext context) {
    final change = period.change;

    if (change == null) {
      return Text(
        'No earlier period to compare',
        style: TextStyle(color: context.textSecondary, fontSize: 12.5),
      );
    }

    final flat = change == 0;
    final color = flat
        ? context.textSecondary
        : (period.isUp ? AppColors.primary : const Color(0xFFD64545));
    final pct = change.abs();
    // Whole numbers read cleaner on a dashboard; a fraction of a percent
    // isn't a signal anyone acts on.
    final label = pct >= 10 ? pct.toStringAsFixed(0) : pct.toStringAsFixed(1);

    return Row(
      children: [
        if (!flat)
          Icon(
            period.isUp ? Icons.arrow_upward : Icons.arrow_downward,
            size: 15,
            color: color,
          ),
        if (!flat) const SizedBox(width: 3),
        Text(
          flat ? 'Same as before' : '$label%',
          style: TextStyle(
            color: color,
            fontSize: 12.5,
            fontWeight: flat ? FontWeight.w400 : FontWeight.w700,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            _against,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: context.textSecondary, fontSize: 12.5),
          ),
        ),
      ],
    );
  }

  String get _against {
    final prev = period.previous;
    final prevLabel = prev == null ? '' : ' (${Format.money(prev)})';
    switch (period.key) {
      case 'month':
        return 'vs last month$prevLabel';
      case 'week':
        return 'vs last week$prevLabel';
      case 'day':
        return 'vs yesterday$prevLabel';
      default:
        return 'vs the period before$prevLabel';
    }
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.index});
  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            height: 6,
            width: i == index ? 18 : 6,
            decoration: BoxDecoration(
              color: i == index ? AppColors.primary : context.border,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ],
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdminProductsCubit, AdminProductsState>(
      builder: (context, ps) {
        return BlocBuilder<AdminOrdersCubit, AdminOrdersState>(
          builder: (context, os) {
            final products = ps is AdminProductsLoaded
                ? ps.products.length
                : null;
            final orders = os is AdminOrdersLoaded
                ? os.orders
                : <OrdersModel>[];
            final toFulfil = orders
                .where(
                  (o) =>
                      o.status == OrderStatus.pending ||
                      o.status == OrderStatus.processing,
                )
                .length;

            return Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.inventory_2_outlined,
                    tint: AppColors.primary,
                    value: products?.toString() ?? '—',
                    label: 'Products',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.local_shipping_outlined,
                    tint: toFulfil > 0 ? AppColors.warning : AppColors.info,
                    value: '$toFulfil',
                    label: 'To fulfil',
                    highlight: toFulfil > 0,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.tint,
    required this.value,
    required this.label,
    this.highlight = false,
  });

  final IconData icon;
  final Color tint;
  final String value;
  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(18),
        border: highlight
            ? Border.all(color: tint.withValues(alpha: 0.4), width: 1.4)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: tint, size: 19),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w400,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(color: context.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

/// Surfaces the two things that silently cost a farm money: items that have
/// run out, and products with no photo (shoppers skip those).
class _NeedsAttention extends StatelessWidget {
  const _NeedsAttention();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdminInventoryCubit, AdminInventoryState>(
      builder: (context, invState) {
        return BlocBuilder<AdminProductsCubit, AdminProductsState>(
          builder: (context, prodState) {
            final items = invState is AdminInventoryLoaded
                ? invState.items
                : <ProductInventoryModel>[];
            final out = items.where((i) => i.isOut).toList();
            final low = items.where((i) => i.isLow).toList();
            final noMedia = prodState is AdminProductsLoaded
                ? prodState.products.where((p) => p.media.isEmpty).length
                : 0;

            if (out.isEmpty && low.isEmpty && noMedia == 0) {
              return const SizedBox.shrink();
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Needs attention',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                // Each alert is about products, and stock now lives on the
                // product itself — so they all lead to the Products tab.
                if (out.isNotEmpty)
                  _AlertRow(
                    icon: Icons.remove_shopping_cart_outlined,
                    color: AppColors.error,
                    title:
                        '${out.length} product${out.length == 1 ? '' : 's'} out of stock',
                    subtitle: out.take(3).map((e) => e.name).join(', '),
                    onTap: () => AdminShellScope.of(
                      context,
                    )?.goToTab(AdminShellScope.products),
                  ),
                if (low.isNotEmpty)
                  _AlertRow(
                    icon: Icons.trending_down,
                    color: AppColors.warning,
                    title:
                        '${low.length} product${low.length == 1 ? '' : 's'} running low',
                    subtitle: low.take(3).map((e) => e.name).join(', '),
                    onTap: () => AdminShellScope.of(
                      context,
                    )?.goToTab(AdminShellScope.products),
                  ),
                if (noMedia > 0)
                  _AlertRow(
                    icon: Icons.image_not_supported_outlined,
                    color: AppColors.info,
                    title:
                        '$noMedia product${noMedia == 1 ? '' : 's'} without photos',
                    subtitle: 'Listings with photos sell noticeably better.',
                    onTap: () => AdminShellScope.of(
                      context,
                    )?.goToTab(AdminShellScope.products),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

class _AlertRow extends StatelessWidget {
  const _AlertRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  /// Where this alert leads. A summary the farm can't act on from here is
  /// just a statistic.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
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
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: context.textSecondary,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: context.textDisabled,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentOrders extends StatelessWidget {
  const _RecentOrders();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdminOrdersCubit, AdminOrdersState>(
      builder: (context, state) {
        if (state is AdminOrdersLoading) {
          return const SkeletonList(
            itemCount: 3,
            padding: EdgeInsets.symmetric(vertical: 8),
          );
        }
        final orders = state is AdminOrdersLoaded
            ? state.orders
            : <OrdersModel>[];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Recent orders',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            if (orders.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 28),
                decoration: BoxDecoration(
                  color: context.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      color: context.textDisabled,
                      size: 32,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'No orders yet',
                      style: TextStyle(color: context.textSecondary),
                    ),
                  ],
                ),
              )
            else
              ...orders.take(5).map((o) => _orderRow(context, o)),
          ],
        );
      },
    );
  }

  Widget _orderRow(BuildContext context, OrdersModel o) {
    final id = (o.id ?? '').replaceAll('-', '');
    final code = id.isEmpty
        ? '—'
        : 'ORD-${id.substring(0, id.length.clamp(0, 6)).toUpperCase()}';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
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
      // Opens the order itself — the summary is a way in, not a read-only
      // listing.
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: o.id == null
            ? null
            : () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => OrderDetailsScreen(order: o, asSeller: true),
                ),
              ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      code,
                      style: const TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 14.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      Format.date(o.createdAt),
                      style: TextStyle(
                        color: context.textSecondary,
                        fontSize: 12,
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
                      fontSize: 14.5,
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
    );
  }
}

/// Bell + unread badge for the farm, on the dashboard header.
///
/// Sits on the green header, so it's white rather than the customer app's
/// dark-on-light version.
class _FarmNotificationBell extends StatefulWidget {
  const _FarmNotificationBell();

  @override
  State<_FarmNotificationBell> createState() => _FarmNotificationBellState();
}

class _FarmNotificationBellState extends State<_FarmNotificationBell> {
  int _unread = 0;
  StreamSubscription<LiveNotification>? _live;

  @override
  void initState() {
    super.initState();
    _refresh();
    // New orders arrive live, so the badge moves without a manual refresh.
    final stream = sl<NotificationStream>()..connect();
    _live = stream.events.listen((_) => _refresh());
  }

  Future<void> _refresh() async {
    final n = await sl<NotificationRepository>().unreadCount();
    if (mounted) setState(() => _unread = n);
  }

  @override
  void dispose() {
    _live?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        await Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const NotificationsScreen()));
        await _refresh();
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_outlined,
              color: Colors.white,
            ),
          ),
          if (_unread > 0)
            Positioned(
              top: -2,
              right: -2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                constraints: const BoxConstraints(minWidth: 18),
                decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.primary, width: 1.5),
                ),
                child: Text(
                  _unread > 99 ? '99+' : '$_unread',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
