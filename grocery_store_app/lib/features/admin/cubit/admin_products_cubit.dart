import 'package:equatable/equatable.dart';
import 'package:flutter_api_services/flutter_api_services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../models/products/category_model.dart';
import '../../../models/products/product_model.dart';
import '../data/admin_repository.dart';

sealed class AdminProductsState extends Equatable {
  const AdminProductsState();
  @override
  List<Object?> get props => [];
}

class AdminProductsLoading extends AdminProductsState {
  const AdminProductsLoading();
}

class AdminProductsLoaded extends AdminProductsState {
  final List<ProductModel> products;
  final List<CategoryModel> categories;
  final bool isMutating;
  const AdminProductsLoaded(
    this.products,
    this.categories, {
    this.isMutating = false,
  });
  @override
  List<Object?> get props => [products, categories, isMutating];
}

class AdminProductsError extends AdminProductsState {
  final String message;
  const AdminProductsError(this.message);
  @override
  List<Object?> get props => [message];
}

/// Manages the admin product catalogue (the core "upload your products" flow).
class AdminProductsCubit extends Cubit<AdminProductsState> {
  AdminProductsCubit({required this.repo})
    : super(const AdminProductsLoading());

  final AdminRepository repo;

  Future<void> load() async {
    emit(const AdminProductsLoading());
    try {
      final products = await repo.fetchProducts();
      final categories = await repo.fetchCategories();
      emit(AdminProductsLoaded(products, categories));
    } on ApiException catch (e) {
      emit(AdminProductsError(e.message));
    } catch (_) {
      emit(const AdminProductsError('Could not load products.'));
    }
  }

  Future<bool> create(ProductModel product) =>
      _mutate(() => repo.createProduct(product));

  Future<bool> update(String id, ProductModel product) =>
      _mutate(() => repo.updateProduct(id, product));

  Future<bool> delete(String id) => _mutate(() => repo.deleteProduct(id));

  Future<bool> _mutate(Future<void> Function() action) async {
    final current = state;
    if (current is AdminProductsLoaded) {
      emit(
        AdminProductsLoaded(
          current.products,
          current.categories,
          isMutating: true,
        ),
      );
    }
    try {
      await action();
      final products = await repo.fetchProducts();
      final categories = current is AdminProductsLoaded
          ? current.categories
          : await repo.fetchCategories();
      emit(AdminProductsLoaded(products, categories));
      return true;
    } on ApiException catch (e) {
      emit(AdminProductsError(e.message));
      return false;
    }
  }
}
