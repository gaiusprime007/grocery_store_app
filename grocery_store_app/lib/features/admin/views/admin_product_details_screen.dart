import 'package:flutter/material.dart';
import '../../../core/widgets/media_carousel.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/theme/theme_x.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../models/products/product_model.dart';
import '../cubit/admin_categories_cubit.dart';
import '../cubit/admin_inventory_cubit.dart';
import '../cubit/admin_products_cubit.dart';

/// A farm's own view of one product — details, and its stock.
///
/// Stock used to live in a separate "Stock" tab, which meant looking after one
/// product took two screens that never referenced each other. The counter now
/// sits on the product itself.
class AdminProductDetailsScreen extends StatelessWidget {
  const AdminProductDetailsScreen({
    super.key,
    required this.product,
    required this.onEdit,
  });

  final ProductModel product;

  /// Opens the same edit sheet the list uses, so there's one editor.
  final void Function(BuildContext context, ProductModel product) onEdit;

  @override
  Widget build(BuildContext context) {
    // Track this product in the products list so the page reflects an edit
    // without being popped and reopened.
    final p = context.select<AdminProductsCubit, ProductModel>((c) {
      final s = c.state;
      if (s is AdminProductsLoaded) {
        return s.products.firstWhere(
          (x) => x.id == product.id,
          orElse: () => product,
        );
      }
      return product;
    });

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        title: Text(p.name ?? 'Product'),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
            onPressed: () => onEdit(context, p),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            // Every photo and clip on the product, not just the cover.
            MediaCarousel(media: p.media, fallbackUrl: p.coverUrl),
            const SizedBox(height: 16),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    p.name ?? '—',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary,
                    ),
                  ),
                ),
                if (p.isOrganic) const OrganicBadge(),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${Format.money(p.price)}${p.unit != null ? ' / ${p.unit}' : ''}',
              style: const TextStyle(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 20),
            _StockCard(productId: p.id),

            const SizedBox(height: 20),
            _Section(
              title: 'Details',
              children: [
                _Row(label: 'Category', value: _categoryName(context, p)),
                _Row(label: 'Unit', value: p.unit ?? '—'),
                _Row(label: 'Price', value: Format.money(p.price)),
                _Row(label: 'Organic', value: p.isOrganic ? 'Yes' : 'No'),
                _Row(
                  label: 'Rating',
                  value: p.ratingCount == 0
                      ? 'No reviews yet'
                      : '${p.ratingAvg.toStringAsFixed(1)} '
                            '(${p.ratingCount} review'
                            '${p.ratingCount == 1 ? '' : 's'})',
                ),
              ],
            ),

            if ((p.description ?? '').isNotEmpty) ...[
              const SizedBox(height: 16),
              _Section(
                title: 'Description',
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      p.description!,
                      style: TextStyle(
                        color: context.textSecondary,
                        fontSize: 14,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Resolves the product's category id to its name, when the categories are
  /// loaded — the product payload only carries the id.
  String _categoryName(BuildContext context, ProductModel p) {
    if (p.categoryId == null) return 'Uncategorised';
    final state = context.watch<AdminCategoriesCubit>().state;
    if (state is! AdminCategoriesLoaded) return '—';
    final match = state.categories.where((c) => c.id == p.categoryId);
    return match.isEmpty ? 'Uncategorised' : (match.first.name ?? '—');
  }
}

/// A titled block of label/value rows, rendered straight onto the page —
/// boxing them added a frame around information that reads fine as a list.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15.5,
            color: context.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        ...children,
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label.isNotEmpty)
            Expanded(
              flex: 2,
              child: Text(
                label,
                style: TextStyle(fontSize: 13.5, color: context.textSecondary),
              ),
            ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: label.isEmpty ? TextAlign.start : TextAlign.end,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: context.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Stock counter for this product, reading the same inventory cubit the old
/// Stock tab used — so a change here is the change everywhere.
class _StockCard extends StatefulWidget {
  const _StockCard({required this.productId});
  final String? productId;

  @override
  State<_StockCard> createState() => _StockCardState();
}

/// Stock counter for this product.
///
/// The steppers stage a change locally and an **Update** button commits it,
/// rather than firing a request per tap: setting stock to 40 used to mean 40
/// round trips, each one a chance to half-apply.
class _StockCardState extends State<_StockCard> {
  /// The staged figure. Null means "showing the server's value, untouched".
  int? _draft;
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AdminInventoryCubit, AdminInventoryState>(
      // A change from elsewhere (or a rollback) resets anything staged here,
      // so the card can't keep showing a figure the server rejected.
      listenWhen: (prev, curr) => curr is AdminInventoryLoaded,
      listener: (context, state) {
        if (!_saving) return;
        setState(() {
          _saving = false;
          _draft = null;
        });
      },
      builder: (context, state) {
        if (state is AdminInventoryLoading) {
          return const ListRowSkeletonCard();
        }

        final item = state is AdminInventoryLoaded
            ? state.items
                  .where((i) => i.productId == widget.productId)
                  .firstOrNull
            : null;

        final serverQty = item?.quantity ?? 0;
        final qty = _draft ?? serverQty;
        final dirty = _draft != null && _draft != serverQty;
        final busy =
            _saving ||
            (state is AdminInventoryLoaded &&
                state.isPending(widget.productId));
        final canTap = widget.productId != null && !busy;

        // One compact row: label and state on the left, the stepper on the
        // right. The Update button only appears once something is staged.
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Stock',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15.5,
                          color: context.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        dirty
                            // What it is now, so Update isn't committing an
                            // unexplained number.
                            ? 'Was $serverQty'
                            : item == null
                            ? 'Not tracked yet'
                            : qty == 0
                            ? 'Out of stock — hidden from shoppers'
                            : '$qty unit${qty == 1 ? '' : 's'} available',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: dirty
                              ? AppColors.primary
                              : qty == 0 && item != null
                              ? AppColors.error
                              : context.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                _StepButton(
                  icon: Icons.remove,
                  enabled: canTap && qty > 0,
                  onTap: () => setState(() => _draft = qty - 1),
                ),
                GestureDetector(
                  onTap: widget.productId == null
                      ? null
                      : () => _setExactly(context, qty),
                  child: Container(
                    width: 48,
                    alignment: Alignment.center,
                    child: Text(
                      '$qty',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: dirty ? AppColors.primary : context.textPrimary,
                      ),
                    ),
                  ),
                ),
                _StepButton(
                  icon: Icons.add,
                  enabled: canTap,
                  filled: true,
                  onTap: () => setState(() => _draft = qty + 1),
                ),
              ],
            ),

            if (dirty) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  SizedBox(
                    height: 36,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        textStyle: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onPressed: busy ? null : () => _commit(context, qty),
                      child: busy
                          ? const SizedBox(
                              height: 16,
                              width: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Update'),
                    ),
                  ),
                  TextButton(
                    onPressed: busy
                        ? null
                        : () => setState(() => _draft = null),
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  /// Commits the staged figure as an absolute quantity — one request, whatever
  /// the customer tapped.
  void _commit(BuildContext context, int qty) {
    final id = widget.productId;
    if (id == null) return;
    setState(() => _saving = true);
    context.read<AdminInventoryCubit>().setStock(id, qty);
  }

  Future<void> _setExactly(BuildContext context, int current) async {
    final controller = TextEditingController(text: '$current');
    final value = await showDialog<int>(
      context: context,
      builder: (dctx) => AlertDialog(
        title: const Text('Set stock'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Quantity'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dctx, int.tryParse(controller.text.trim())),
            child: const Text('Set'),
          ),
        ],
      ),
    );
    // Staged like a tap — still needs Update, so there is one way to commit.
    if (value != null && value >= 0) setState(() => _draft = value);
  }
}

/// Minus is an outlined red circle; plus is solid green with a white glyph,
/// in both themes.
class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;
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
              ? Colors.white
              : AppColors.error,
        ),
      ),
    );
  }
}

/// Placeholder while inventory loads.
class ListRowSkeletonCard extends StatelessWidget {
  const ListRowSkeletonCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.border),
      ),
    );
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
