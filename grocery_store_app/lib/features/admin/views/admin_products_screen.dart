import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../models/products/category_model.dart';
import '../../../models/products/product_model.dart';
import '../cubit/admin_products_cubit.dart';

/// Admin product catalogue — list, add, edit, delete.
class AdminProductsScreen extends StatelessWidget {
  const AdminProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: BlocBuilder<AdminProductsCubit, AdminProductsState>(
        builder: (context, state) {
          final categories =
              state is AdminProductsLoaded ? state.categories : <CategoryModel>[];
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
              return const Center(child: CircularProgressIndicator());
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
            if (s.products.isEmpty) {
              return const EmptyState(
                icon: Icons.inventory_2_outlined,
                title: 'No products yet',
                message: 'Tap "Add product" to list your first item.',
              );
            }
            return RefreshIndicator(
              onRefresh: () => context.read<AdminProductsCubit>().load(),
              child: ListView.separated(
                padding: EdgeInsets.all(Responsive.pagePadding(context)),
                itemCount: s.products.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) =>
                    _row(context, s.products[i], s.categories),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    ProductModel p,
    List<CategoryModel> categories,
  ) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          AppImage(url: p.imageUrl, width: 56, height: 56, radius: 8),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.name ?? '—',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                Text('${Format.money(p.price)} · stock ${p.stock ?? 0}',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
            onPressed: () =>
                _openForm(context, product: p, categories: categories),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.error),
            onPressed: () => _confirmDelete(context, p),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, ProductModel p) {
    showDialog(
      context: context,
      builder: (dctx) => AlertDialog(
        title: const Text('Delete product'),
        content: Text('Remove "${p.name}"? This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dctx),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(dctx);
              if (p.id != null) {
                context.read<AdminProductsCubit>().delete(p.id!);
              }
            },
            child: const Text('Delete',
                style: TextStyle(color: AppColors.error)),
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
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: _ProductForm(product: product, categories: categories),
      ),
    );
  }
}

class _ProductForm extends StatefulWidget {
  const _ProductForm({this.product, required this.categories});
  final ProductModel? product;
  final List<CategoryModel> categories;

  @override
  State<_ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<_ProductForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _desc;
  late final TextEditingController _price;
  late final TextEditingController _stock;
  late final TextEditingController _image;
  String? _categoryId;
  bool _saving = false;

  bool get _isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _name = TextEditingController(text: p?.name ?? '');
    _desc = TextEditingController(text: p?.description ?? '');
    _price = TextEditingController(text: p?.price?.toString() ?? '');
    _stock = TextEditingController(text: p?.stock?.toString() ?? '');
    _image = TextEditingController(text: p?.imageUrl ?? '');
    _categoryId = p?.categoryId ??
        (widget.categories.isNotEmpty ? widget.categories.first.id : null);
  }

  @override
  void dispose() {
    for (final c in [_name, _desc, _price, _stock, _image]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_isEdit && _categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please choose a category.')));
      return;
    }
    setState(() => _saving = true);
    final model = ProductModel(
      id: widget.product?.id,
      name: _name.text.trim(),
      description: _desc.text.trim(),
      price: double.tryParse(_price.text.trim()),
      categoryId: _categoryId,
      stock: int.tryParse(_stock.text.trim()) ?? 0,
      imageUrl: _image.text.trim().isEmpty ? null : _image.text.trim(),
    );
    final cubit = context.read<AdminProductsCubit>();
    final ok = _isEdit
        ? await cubit.update(widget.product!.id!, model)
        : await cubit.create(model);
    if (mounted) {
      setState(() => _saving = false);
      if (ok) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, bottom + 20),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(_isEdit ? 'Edit product' : 'New product',
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            _field(_name, 'Name', validator: _req),
            _field(_desc, 'Description', maxLines: 2),
            _field(_price, 'Price (GH₵)',
                keyboard: TextInputType.number,
                validator: _req,
                formatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
                ]),
            _field(_stock, 'Stock',
                keyboard: TextInputType.number,
                formatters: [FilteringTextInputFormatter.digitsOnly]),
            if (widget.categories.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DropdownButtonFormField<String>(
                  initialValue: _categoryId,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: widget.categories
                      .map((c) => DropdownMenuItem(
                          value: c.id, child: Text(c.name ?? '—')))
                      .toList(),
                  onChanged: (v) => setState(() => _categoryId = v),
                ),
              ),
            _field(_image, 'Image URL'),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : Text(_isEdit ? 'Save changes' : 'Create product'),
            ),
          ],
        ),
      ),
    );
  }

  String? _req(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  Widget _field(
    TextEditingController c,
    String label, {
    TextInputType? keyboard,
    int maxLines = 1,
    String? Function(String?)? validator,
    List<TextInputFormatter>? formatters,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        keyboardType: keyboard,
        maxLines: maxLines,
        validator: validator,
        inputFormatters: formatters,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}
