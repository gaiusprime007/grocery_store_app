import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../models/products/product_inventory.dart';
import '../cubit/admin_inventory_cubit.dart';

/// Admin stock levels — view and adjust quantities.
class AdminInventoryScreen extends StatelessWidget {
  const AdminInventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: BlocConsumer<AdminInventoryCubit, AdminInventoryState>(
          listener: (context, state) {
            if (state is AdminInventoryError) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            if (state is AdminInventoryLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is AdminInventoryError) {
              return EmptyState(
                icon: Icons.error_outline,
                title: 'Could not load inventory',
                message: state.message,
                onRetry: () => context.read<AdminInventoryCubit>().load(),
              );
            }
            final items = (state as AdminInventoryLoaded).items;
            if (items.isEmpty) {
              return const EmptyState(
                icon: Icons.warehouse_outlined,
                title: 'No inventory records',
                message: 'Stock levels will appear here.',
              );
            }
            return RefreshIndicator(
              onRefresh: () => context.read<AdminInventoryCubit>().load(),
              child: ListView.separated(
                padding: EdgeInsets.all(Responsive.pagePadding(context)),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) => _row(context, items[i]),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _row(BuildContext context, ProductInventoryModel item) {
    final low = item.quantity <= 5;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text('In stock: ${item.quantity}',
                    style: TextStyle(
                        color: low ? AppColors.error : AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: low ? FontWeight.w700 : FontWeight.w400)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.remove_circle_outline),
            onPressed: item.productId == null
                ? null
                : () => context
                    .read<AdminInventoryCubit>()
                    .adjust(item.productId!, -1, reason: 'manual'),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline,
                color: AppColors.primary),
            onPressed: item.productId == null
                ? null
                : () => context
                    .read<AdminInventoryCubit>()
                    .adjust(item.productId!, 1, reason: 'manual'),
          ),
          TextButton(
            onPressed: item.productId == null
                ? null
                : () => _setStock(context, item),
            child: const Text('Set'),
          ),
        ],
      ),
    );
  }

  Future<void> _setStock(
      BuildContext context, ProductInventoryModel item) async {
    final controller = TextEditingController(text: '${item.quantity}');
    final cubit = context.read<AdminInventoryCubit>();
    final value = await showDialog<int>(
      context: context,
      builder: (dctx) => AlertDialog(
        title: Text('Set stock — ${item.name}'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(labelText: 'Quantity'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dctx),
              child: const Text('Cancel')),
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
