import 'package:flutter/material.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../core/theme/theme_x.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../models/products/product_inventory.dart';
import '../cubit/admin_inventory_cubit.dart';

/// Stock levels — how many units of each product are left to sell.
///
/// When a customer checks out, the ordered quantity is deducted here
/// automatically; a product at 0 shows as "Out of stock" and can't be bought.
/// This screen is for correcting counts after a harvest, spoilage, or a sale
/// made outside the app.
class AdminInventoryScreen extends StatelessWidget {
  const AdminInventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bg,
      body: SafeArea(
        child: BlocConsumer<AdminInventoryCubit, AdminInventoryState>(
          // A failed stock change now reports itself without tearing the list
          // down — only the tapped tile rolls back.
          listenWhen: (prev, curr) =>
              curr is AdminInventoryError ||
              (curr is AdminInventoryLoaded && curr.error != null),
          listener: (context, state) {
            final message = switch (state) {
              AdminInventoryError(:final message) => message,
              AdminInventoryLoaded(:final error) => error,
              _ => null,
            };
            if (message != null) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(message)));
            }
          },
          builder: (context, state) {
            final items = state is AdminInventoryLoaded
                ? state.items
                : <ProductInventoryModel>[];
            final out = items.where((i) => i.isOut).toList();
            final low = items.where((i) => i.isLow).toList();
            final ok = items.where((i) => !i.isOut && !i.isLow).toList();

            return Column(
              children: [
                _Header(needsAction: out.length + low.length),
                Expanded(
                  child: _body(context, state, out: out, low: low, ok: ok),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    AdminInventoryState state, {
    required List<ProductInventoryModel> out,
    required List<ProductInventoryModel> low,
    required List<ProductInventoryModel> ok,
  }) {
    if (state is AdminInventoryLoading) {
      return const SkeletonList(itemCount: 5);
    }
    if (state is AdminInventoryError) {
      return EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load stock',
        message: state.message,
        onRetry: () => context.read<AdminInventoryCubit>().load(),
      );
    }
    if (out.isEmpty && low.isEmpty && ok.isEmpty) {
      return const EmptyState(
        icon: Icons.warehouse_outlined,
        title: 'No stock records yet',
        message:
            'Stock is created when you set a quantity on a product. Add a '
            'product, then set how many units you have available.',
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<AdminInventoryCubit>().load(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          if (out.isNotEmpty) ...[
            _sectionLabel(context, 'Out of stock', out.length, AppColors.error),
            ...out.map((i) => _StockRow(item: i)),
            const SizedBox(height: 20),
          ],
          if (low.isNotEmpty) ...[
            _sectionLabel(
              context,
              'Running low',
              low.length,
              AppColors.warning,
            ),
            ...low.map((i) => _StockRow(item: i)),
            const SizedBox(height: 20),
          ],
          if (ok.isNotEmpty) ...[
            _sectionLabel(context, 'In stock', ok.length, AppColors.success),
            ...ok.map((i) => _StockRow(item: i)),
          ],
        ],
      ),
    );
  }

  Widget _sectionLabel(
    BuildContext context,
    String text,
    int count,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          const SizedBox(width: 6),
          Text(
            '$count',
            style: TextStyle(color: context.textSecondary, fontSize: 13.5),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.needsAction});
  final int needsAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: BoxDecoration(
        color: context.surface,
        border: Border(bottom: BorderSide(color: context.divider)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Stock levels',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            needsAction > 0
                ? '$needsAction item${needsAction == 1 ? '' : 's'} need restocking'
                : 'Units left to sell. Updated automatically as orders come in.',
            style: TextStyle(
              color: needsAction > 0
                  ? AppColors.warning
                  : context.textSecondary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _StockRow extends StatelessWidget {
  const _StockRow({required this.item});
  final ProductInventoryModel item;

  Color get _tint => item.isOut
      ? AppColors.error
      : item.isLow
      ? AppColors.warning
      : AppColors.success;

  @override
  Widget build(BuildContext context) {
    final id = item.productId;
    // Watches only THIS product's pending flag, so a tap on one counter
    // doesn't rebuild — and flicker — every other tile in the list.
    final busy = context.select<AdminInventoryCubit, bool>((c) {
      final s = c.state;
      return s is AdminInventoryLoaded && s.isPending(id);
    });

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w400,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.isOut
                      ? 'Not available to shoppers'
                      : '${item.quantity} unit${item.quantity == 1 ? '' : 's'} left',
                  style: TextStyle(
                    color: _tint,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          _StepperButton(
            icon: Icons.remove,
            enabled: !busy && id != null && item.quantity > 0,
            onTap: () => context.read<AdminInventoryCubit>().adjust(
              id!,
              -1,
              reason: 'manual',
            ),
          ),
          GestureDetector(
            onTap: id == null ? null : () => _setStock(context, item),
            child: Container(
              width: 52,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                '${item.quantity}',
                style: const TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: 17,
                ),
              ),
            ),
          ),
          _StepperButton(
            icon: Icons.add,
            enabled: !busy && id != null,
            filled: true,
            onTap: () => context.read<AdminInventoryCubit>().adjust(
              id!,
              1,
              reason: 'manual',
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _setStock(
    BuildContext context,
    ProductInventoryModel item,
  ) async {
    final cubit = context.read<AdminInventoryCubit>();
    final controller = TextEditingController(text: '${item.quantity}');
    final value = await showDialog<int>(
      context: context,
      builder: (dctx) => AlertDialog(
        title: Text('Set stock — ${item.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter the exact number of units you have available now.',
              style: TextStyle(color: context.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(labelText: 'Quantity'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dctx, int.tryParse(controller.text.trim())),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (value != null) cubit.setStock(item.productId!, value);
  }
}

/// The stock stepper's two buttons.
///
/// Minus is an outlined red circle (removing stock is the destructive one);
/// plus is solid green with a **white** glyph. Both are set explicitly rather
/// than from the theme, so they look identical in light and dark — the old
/// version used `context.surface` for the "+", which turned it near-black on
/// the dark theme.
class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  /// True for the "+" (solid green), false for the "−" (outlined red).
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final disabledBg = context.isDark
        ? context.surfaceHigh
        : const Color(0xFFF1F2F1);

    return InkWell(
      onTap: enabled ? onTap : null,
      customBorder: const CircleBorder(),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: !enabled
              ? disabledBg
              : filled
              ? AppColors.primary
              : Colors.transparent,
          shape: BoxShape.circle,
          border: !filled && enabled
              ? Border.all(color: AppColors.error, width: 1.4)
              : null,
        ),
        child: Icon(
          icon,
          size: 18,
          color: !enabled
              ? context.textDisabled
              : filled
              // Always white on the green, in both themes.
              ? Colors.white
              : AppColors.error,
        ),
      ),
    );
  }
}
