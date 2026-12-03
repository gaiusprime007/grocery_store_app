import 'package:flutter/material.dart';
import '../cubit/admin_categories_cubit.dart';
import '../cubit/admin_inventory_cubit.dart';
import 'admin_product_details_screen.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../core/theme/theme_x.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../models/products/category_model.dart';
import '../../../models/products/product_media_model.dart';
import '../../../models/products/product_model.dart';
import '../cubit/admin_products_cubit.dart';
import 'widgets/media_picker_field.dart';

/// Farm catalogue — list, add, edit, delete. Each row shows the product's
/// cover image plus how many photos/clips are attached.
class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  String _query = '';

  List<ProductModel> _filter(List<ProductModel> all) {
    if (_query.trim().isEmpty) return all;
    final q = _query.toLowerCase();
    return all.where((p) => (p.name ?? '').toLowerCase().contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: BlocBuilder<AdminProductsCubit, AdminProductsState>(
        builder: (context, state) {
          final categories = state is AdminProductsLoaded
              ? state.categories
              : <CategoryModel>[];
          return FloatingActionButton.extended(
            onPressed: () => _openForm(context, categories: categories),
            icon: const Icon(Icons.add),
            label: const Text('Add product'),
          );
        },
      ),
      body: SafeArea(
        child: BlocConsumer<AdminProductsCubit, AdminProductsState>(
          listener: (context, state) {
            if (state is AdminProductsError) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            if (state is AdminProductsLoading) {
              return const SkeletonList(itemCount: 4);
            }
            if (state is AdminProductsError) {
              return EmptyState(
                icon: Icons.error_outline,
                title: 'Could not load products',
                message: state.message,
                onRetry: () => context.read<AdminProductsCubit>().load(),
              );
            }
            final s = state as AdminProductsLoaded;
            final visible = _filter(s.products);

            return Column(
              children: [
                _Header(
                  count: s.products.length,
                  onSearch: (v) => setState(() => _query = v),
                ),
                Expanded(
                  child: s.products.isEmpty
                      ? const EmptyState(
                          icon: Icons.inventory_2_outlined,
                          title: 'No products yet',
                          message: 'Tap "Add product" to list your first item.',
                        )
                      : visible.isEmpty
                      ? const EmptyState(
                          icon: Icons.search_off,
                          title: 'No matches',
                          message: 'Try a different search term.',
                        )
                      : RefreshIndicator(
                          onRefresh: () =>
                              context.read<AdminProductsCubit>().load(),
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
                            itemCount: visible.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (_, i) =>
                                _productCard(context, visible[i], s.categories),
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _productCard(
    BuildContext context,
    ProductModel p,
    List<CategoryModel> categories,
  ) {
    // Tapping a product opens its own page, where its stock lives — stock is
    // no longer a separate tab.
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => _openDetails(context, p, categories),
      child: Ink(
        padding: const EdgeInsets.all(12),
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
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AppImage(url: p.coverUrl, width: 66, height: 66, radius: 14),
                if (p.media.isEmpty)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: context.mint,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.image_outlined,
                        color: AppColors.primaryLight,
                        size: 24,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          p.name ?? '—',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w400,
                            fontSize: 15.5,
                          ),
                        ),
                      ),
                      if (p.isOrganic) ...[
                        const SizedBox(width: 6),
                        const OrganicBadge(compact: true),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${Format.money(p.price)}${p.unit != null ? ' / ${p.unit}' : ''}',
                    style: const TextStyle(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w400,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Photo/video counts and the "No media" warning are gone: the
                  // tile already shows the cover image, so counting the gallery
                  // beside it said nothing the farm needed here. Stock is the
                  // one thing worth surfacing on the list.
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [_StockPill(stock: p.stock ?? 0)],
                  ),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  onPressed: () =>
                      _openForm(context, product: p, categories: categories),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppColors.error,
                    size: 20,
                  ),
                  onPressed: () => _confirmDelete(context, p),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Opens the product's page. The cubits live on AdminShell, but a pushed
  /// route resolves to the ROOT navigator and sits outside them — so they are
  /// re-provided explicitly.
  void _openDetails(
    BuildContext context,
    ProductModel p,
    List<CategoryModel> categories,
  ) {
    final products = context.read<AdminProductsCubit>();
    final inventory = context.read<AdminInventoryCubit>();
    // Also needed on the details page, to resolve the product's category id
    // to its name.
    final cats = context.read<AdminCategoriesCubit>();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: products),
            BlocProvider.value(value: inventory),
            BlocProvider.value(value: cats),
          ],
          child: AdminProductDetailsScreen(
            product: p,
            onEdit: (ctx, product) =>
                _openForm(ctx, product: product, categories: categories),
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, ProductModel p) {
    showDialog(
      context: context,
      builder: (dctx) => AlertDialog(
        title: const Text('Delete product'),
        content: Text(
          'Remove "${p.name}"?'
          '${p.media.isNotEmpty ? ' Its ${p.media.length} photo/video file(s) will be deleted too.' : ''}'
          ' This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dctx);
              if (p.id != null)
                context.read<AdminProductsCubit>().delete(p.id!);
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  void _openForm(
    BuildContext context, {
    ProductModel? product,
    required List<CategoryModel> categories,
  }) {
    final cubit = context.read<AdminProductsCubit>();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: ProductFormScreen(product: product, categories: categories),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.count, required this.onSearch});
  final int count;
  final ValueChanged<String> onSearch;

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
            'Products',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            '$count listed',
            style: TextStyle(color: context.textSecondary, fontSize: 14.5),
          ),
          const SizedBox(height: 14),
          TextField(
            onChanged: onSearch,
            decoration: InputDecoration(
              hintText: 'Search your products…',
              prefixIcon: const Icon(Icons.search, size: 20),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              filled: true,
              // Was a hardcoded near-white, which stayed light in dark mode.
              //   fillColor: const Color(0xFFF3F5F3),
              fillColor: context.isDark
                  ? context.surfaceHigh
                  : const Color(0xFFF3F5F3),
              hintStyle: TextStyle(color: context.textDisabled),
              prefixIconColor: context.textSecondary,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StockPill extends StatelessWidget {
  const _StockPill({required this.stock});
  final int stock;

  @override
  Widget build(BuildContext context) {
    final out = stock <= 0;
    final low = !out && stock <= 5;
    final color = out
        ? AppColors.error
        : low
        ? AppColors.warning
        : AppColors.success;
    final label = out ? 'Out of stock' : '$stock in stock';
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
          fontSize: 11.5,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }
}

/// Full-screen product editor — roomier than a bottom sheet, which matters
/// now that the media grid lives in here.
class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key, this.product, required this.categories});
  final ProductModel? product;
  final List<CategoryModel> categories;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _desc;
  late final TextEditingController _price;
  late final TextEditingController _stock;
  late final TextEditingController _unit;
  String? _categoryId;
  bool _isOrganic = false;
  bool _saving = false;
  late List<ProductMediaModel> _media;

  bool get _isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _name = TextEditingController(text: p?.name ?? '');
    _desc = TextEditingController(text: p?.description ?? '');
    _price = TextEditingController(text: p?.price?.toString() ?? '');
    _stock = TextEditingController(text: p?.stock?.toString() ?? '');
    _unit = TextEditingController(text: p?.unit ?? '');
    _categoryId =
        p?.categoryId ??
        (widget.categories.isNotEmpty ? widget.categories.first.id : null);
    _isOrganic = p?.isOrganic ?? false;
    _media = [...?p?.media];
  }

  @override
  void dispose() {
    for (final c in [_name, _desc, _price, _stock, _unit]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _req(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please choose a category.')),
      );
      return;
    }
    setState(() => _saving = true);

    // First image becomes the cover; falls back to a video poster if the farm
    // only attached clips.
    final cover =
        _media.where((m) => !m.isVideo).firstOrNull ??
        (_media.isNotEmpty ? _media.first : null);

    final model = ProductModel(
      id: widget.product?.id,
      name: _name.text.trim(),
      description: _desc.text.trim(),
      price: double.tryParse(_price.text.trim()),
      categoryId: _categoryId,
      stock: int.tryParse(_stock.text.trim()) ?? 0,
      imageUrl: cover?.url,
      unit: _unit.text.trim().isEmpty ? null : _unit.text.trim(),
      isOrganic: _isOrganic,
      media: _media,
    );

    final cubit = context.read<AdminProductsCubit>();
    final ok = _isEdit
        ? await cubit.update(widget.product!.id!, model)
        : await cubit.create(model);

    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(title: Text(_isEdit ? 'Edit product' : 'New product')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: [
              _card(
                child: MediaPickerField(
                  value: _media,
                  onChanged: (v) => setState(() => _media = v),
                ),
              ),
              const SizedBox(height: 16),
              _card(
                child: Column(
                  children: [
                    _field(_name, 'Product name', validator: _req),
                    _field(_desc, 'Description', maxLines: 3),
                    if (widget.categories.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: DropdownButtonFormField<String>(
                          initialValue: _categoryId,
                          decoration: const InputDecoration(
                            labelText: 'Category',
                          ),
                          items: widget.categories
                              .map(
                                (c) => DropdownMenuItem(
                                  value: c.id,
                                  child: Text(c.name ?? '—'),
                                ),
                              )
                              .toList(),
                          onChanged: (v) => setState(() => _categoryId = v),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _card(
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _field(
                            _price,
                            'Price (GH₵)',
                            keyboard: TextInputType.number,
                            validator: _req,
                            formatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9.]'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _field(
                            _unit,
                            'Unit',
                            hint: 'kg, bunch, tuber',
                          ),
                        ),
                      ],
                    ),
                    _field(
                      _stock,
                      'Stock quantity',
                      keyboard: TextInputType.number,
                      formatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                    SwitchListTile(
                      value: _isOrganic,
                      onChanged: (v) => setState(() => _isOrganic = v),
                      title: const Text('Organic'),
                      subtitle: const Text(
                        'Shows an "Organic" tag to shoppers',
                      ),
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: AppColors.primary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(_isEdit ? 'Save changes' : 'Create product'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(18),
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
      child: child,
    );
  }

  Widget _field(
    TextEditingController c,
    String label, {
    TextInputType? keyboard,
    int maxLines = 1,
    String? hint,
    String? Function(String?)? validator,
    List<TextInputFormatter>? formatters,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: c,
        keyboardType: keyboard,
        maxLines: maxLines,
        validator: validator,
        inputFormatters: formatters,
        decoration: InputDecoration(labelText: label, hintText: hint),
      ),
    );
  }
}
