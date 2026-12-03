import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/theme_x.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../models/settlements/earnings_period.dart';
import '../../../models/settlements/farm_transaction.dart';
import '../data/settlement_repository.dart';

/// A farm's money, in full: the ledger behind the dashboard card.
///
/// The dashboard shows one number per window; this screen shows the rows that
/// add up to it, plus a short report on top — so a farm can see not just what
/// it earned, but which orders earned it and how that compares.
class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  static const _filters = [
    ('day', 'Daily'),
    ('week', 'Weekly'),
    ('month', 'Monthly'),
    ('all', 'All time'),
  ];

  String _period = 'week';
  List<FarmTransaction>? _rows;
  FarmEarningsPeriods? _periods;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _rows = null;
      _failed = false;
    });
    try {
      final repo = sl<SettlementRepository>();
      // Periods only change when settlements do, but refetching alongside the
      // rows keeps the header and the list describing the same moment.
      final results = await Future.wait([
        repo.fetchTransactions(period: _period),
        repo.fetchPeriods(),
      ]);
      if (!mounted) return;
      setState(() {
        _rows = results[0] as List<FarmTransaction>;
        _periods = results[1] as FarmEarningsPeriods;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  EarningsPeriod? get _summary {
    final p = _periods;
    if (p == null) return null;
    switch (_period) {
      case 'day':
        return p.day;
      case 'week':
        return p.week;
      case 'month':
        return p.month;
      default:
        return p.total;
    }
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows;

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(title: const Text('Transaction history')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            _FilterBar(
              filters: _filters,
              selected: _period,
              onChanged: (v) {
                setState(() => _period = v);
                _load();
              },
            ),
            const SizedBox(height: 16),
            _ReportCard(summary: _summary, rows: rows),
            const SizedBox(height: 20),
            Text(
              'Transactions',
              style: TextStyle(
                color: context.textPrimary,
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            if (_failed)
              _Empty(
                icon: Icons.wifi_off_rounded,
                text: "Couldn't load your transactions just now.",
              )
            else if (rows == null)
              Column(
                children: [
                  for (var i = 0; i < 4; i++)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 10),
                      child: Skeleton(height: 74, radius: 14),
                    ),
                ],
              )
            else if (rows.isEmpty)
              _Empty(
                icon: Icons.receipt_long_outlined,
                text: 'No transactions in this period yet.',
              )
            else
              for (final t in rows)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _TransactionTile(txn: t),
                ),
          ],
        ),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.filters,
    required this.selected,
    required this.onChanged,
  });

  final List<(String, String)> filters;
  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final (key, label) = filters[i];
          final active = key == selected;
          return GestureDetector(
            onTap: () => onChanged(key),
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: active ? AppColors.primary : context.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: active ? AppColors.primary : context.border,
                ),
              ),
              child: Text(
                label,
                style: TextStyle(
                  color: active ? Colors.white : context.textSecondary,
                  fontSize: 13,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The analytics half: what this window earned, how it moved, and what the
/// rows below break down into.
class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.summary, required this.rows});

  final EarningsPeriod? summary;
  final List<FarmTransaction>? rows;

  @override
  Widget build(BuildContext context) {
    final s = summary;

    final settled = rows?.where((r) => !r.isReversed).toList();
    final reversed = rows?.where((r) => r.isReversed).length ?? 0;
    final delivery =
        settled?.fold<double>(0, (sum, r) => sum + r.delivery) ?? 0;
    final gross = settled?.fold<double>(0, (sum, r) => sum + r.gross) ?? 0;
    final average = (settled == null || settled.isEmpty)
        ? 0.0
        : settled.fold<double>(0, (sum, r) => sum + r.net) / settled.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s?.label ?? 'Earnings',
            style: TextStyle(color: context.textSecondary, fontSize: 13.5),
          ),
          const SizedBox(height: 6),
          Text(
            s == null ? '…' : Format.money(s.net),
            style: const TextStyle(fontSize: 30, color: AppColors.primaryDark),
          ),
          if (s != null && s.change != null) ...[
            const SizedBox(height: 6),
            _ChangeChip(period: s),
          ],
          const SizedBox(height: 14),
          Divider(color: context.divider, height: 1),
          const SizedBox(height: 14),
          Row(
            children: [
              _Metric(label: 'Sales', value: Format.money(gross)),
              _Metric(label: 'Delivery', value: Format.money(delivery)),
              _Metric(label: 'Avg / order', value: Format.money(average)),
            ],
          ),
          if (reversed > 0) ...[
            const SizedBox(height: 12),
            Text(
              // Cancelled orders stay visible in history but never count
              // towards earnings — showing why the two numbers differ is
              // cheaper than fielding the question.
              '$reversed reversed ${reversed == 1 ? 'transaction' : 'transactions'} '
              'from cancelled orders are not counted above.',
              style: TextStyle(color: context.textSecondary, fontSize: 11.5),
            ),
          ],
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: context.textSecondary, fontSize: 11.5),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: context.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChangeChip extends StatelessWidget {
  const _ChangeChip({required this.period});
  final EarningsPeriod period;

  @override
  Widget build(BuildContext context) {
    final change = period.change!;
    final flat = change == 0;
    final color = flat
        ? context.textSecondary
        : (period.isUp ? AppColors.primary : const Color(0xFFD64545));
    final pct = change.abs();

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
          flat
              ? 'Same as the period before'
              : '${pct >= 10 ? pct.toStringAsFixed(0) : pct.toStringAsFixed(1)}%',
          style: TextStyle(
            color: color,
            fontSize: 12.5,
            fontWeight: flat ? FontWeight.w400 : FontWeight.w700,
          ),
        ),
        if (period.previous != null) ...[
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              'from ${Format.money(period.previous)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: context.textSecondary, fontSize: 12.5),
            ),
          ),
        ],
      ],
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.txn});
  final FarmTransaction txn;

  @override
  Widget build(BuildContext context) {
    final reversed = txn.isReversed;

    return Container(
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
            height: 38,
            width: 38,
            decoration: BoxDecoration(
              color: reversed
                  ? const Color(0xFFD64545).withValues(alpha: 0.12)
                  : context.mint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              reversed ? Icons.undo_rounded : Icons.south_west_rounded,
              size: 19,
              color: reversed ? const Color(0xFFD64545) : AppColors.primaryDark,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  txn.itemsLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  Format.date(txn.createdAt),
                  style: TextStyle(
                    color: context.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 6),
                _PayoutPill(state: txn.payoutState, reversed: reversed),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${reversed ? '−' : '+'}${Format.money(txn.net)}',
                style: TextStyle(
                  color: reversed
                      ? const Color(0xFFD64545)
                      : AppColors.primaryDark,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (txn.delivery > 0) ...[
                const SizedBox(height: 3),
                Text(
                  'incl. ${Format.money(txn.delivery)} delivery',
                  style: TextStyle(
                    color: context.textSecondary,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _PayoutPill extends StatelessWidget {
  const _PayoutPill({required this.state, required this.reversed});
  final String state;
  final bool reversed;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (reversed ? 'reversed' : state) {
      'reversed' => ('Reversed', const Color(0xFFD64545)),
      'transferred' || 'split' => ('Paid out', AppColors.primary),
      'failed' => ('Payout failed', const Color(0xFFD64545)),
      'held' => ('On hold', const Color(0xFFB07A15)),
      _ => ('Payout pending', const Color(0xFFB07A15)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 34),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(icon, size: 34, color: context.textDisabled),
          const SizedBox(height: 10),
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(color: context.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
