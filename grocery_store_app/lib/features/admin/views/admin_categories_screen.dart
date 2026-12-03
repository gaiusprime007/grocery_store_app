import 'package:flutter/material.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../core/theme/theme_x.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../models/products/category_model.dart';
import '../cubit/admin_categories_cubit.dart';

/// Admin category management — list, add, edit, delete.
class AdminCategoriesScreen extends StatelessWidget {
  const AdminCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add category'),
      ),
      body: SafeArea(
        child: BlocConsumer<AdminCategoriesCubit, AdminCategoriesState>(
          listener: (context, state) {
            if (state is AdminCategoriesError) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            if (state is AdminCategoriesLoading) {
              return const SkeletonList(itemCount: 4);
            }
            if (state is AdminCategoriesError) {
              return EmptyState(
                icon: Icons.error_outline,
                title: 'Could not load categories',
                message: state.message,
                onRetry: () => context.read<AdminCategoriesCubit>().load(),
              );
            }
            final cats = (state as AdminCategoriesLoaded).categories;
            if (cats.isEmpty) {
              return const EmptyState(
                icon: Icons.category_outlined,
                title: 'No categories yet',
                message: 'Add categories to organise your products.',
              );
            }
            return RefreshIndicator(
              onRefresh: () => context.read<AdminCategoriesCubit>().load(),
              child: ListView.separated(
                padding: EdgeInsets.all(Responsive.pagePadding(context)),
                itemCount: cats.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) => _row(context, cats[i]),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _row(BuildContext context, CategoryModel c) {
    return Container(
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.border),
      ),
      child: ListTile(
        // Categories no longer carry an image — a letter tile keeps the row
        // aligned without one.
        leading: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            (c.name ?? '?').characters.first.toUpperCase(),
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
              fontSize: 17,
            ),
          ),
        ),
        title: Text(
          c.name ?? '—',
          style: const TextStyle(fontWeight: FontWeight.w400),
        ),
        subtitle: c.description != null ? Text(c.description!) : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
              onPressed: () => _openForm(context, category: c),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.error),
              onPressed: () {
                if (c.id != null) {
                  context.read<AdminCategoriesCubit>().delete(c.id!);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openForm(BuildContext context, {CategoryModel? category}) {
    final cubit = context.read<AdminCategoriesCubit>();
    final name = TextEditingController(text: category?.name ?? '');
    final desc = TextEditingController(text: category?.description ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(sheetCtx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              category == null ? 'New category' : 'Edit category',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w400),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: desc,
              decoration: const InputDecoration(labelText: 'Description'),
            ),

            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                if (name.text.trim().isEmpty) return;
                final model = CategoryModel(
                  id: category?.id,
                  name: name.text.trim(),
                  description: desc.text.trim(),
                );
                final ok = category == null
                    ? await cubit.create(model)
                    : await cubit.update(category.id!, model);
                if (ok && sheetCtx.mounted) Navigator.pop(sheetCtx);
              },
              child: Text(category == null ? 'Create' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }
}
