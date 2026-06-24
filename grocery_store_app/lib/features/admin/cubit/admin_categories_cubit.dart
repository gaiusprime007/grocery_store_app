import 'package:equatable/equatable.dart';
import 'package:flutter_api_services/flutter_api_services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../models/products/category_model.dart';
import '../data/admin_repository.dart';

sealed class AdminCategoriesState extends Equatable {
  const AdminCategoriesState();
  @override
  List<Object?> get props => [];
}

class AdminCategoriesLoading extends AdminCategoriesState {
  const AdminCategoriesLoading();
}

class AdminCategoriesLoaded extends AdminCategoriesState {
  final List<CategoryModel> categories;
  final bool isMutating;
  const AdminCategoriesLoaded(this.categories, {this.isMutating = false});
  @override
  List<Object?> get props => [categories, isMutating];
}

class AdminCategoriesError extends AdminCategoriesState {
  final String message;
  const AdminCategoriesError(this.message);
  @override
  List<Object?> get props => [message];
}

class AdminCategoriesCubit extends Cubit<AdminCategoriesState> {
  AdminCategoriesCubit({required this.repo})
      : super(const AdminCategoriesLoading());

  final AdminRepository repo;

  Future<void> load() async {
    emit(const AdminCategoriesLoading());
    try {
      emit(AdminCategoriesLoaded(await repo.fetchCategories()));
    } on ApiException catch (e) {
      emit(AdminCategoriesError(e.message));
    } catch (_) {
      emit(const AdminCategoriesError('Could not load categories.'));
    }
  }

  Future<bool> create(CategoryModel category) =>
      _mutate(() => repo.createCategory(category));

  Future<bool> update(String id, CategoryModel category) =>
      _mutate(() => repo.updateCategory(id, category));

  Future<bool> delete(String id) => _mutate(() => repo.deleteCategory(id));

  Future<bool> _mutate(Future<void> Function() action) async {
    final current = state;
    if (current is AdminCategoriesLoaded) {
      emit(AdminCategoriesLoaded(current.categories, isMutating: true));
    }
    try {
      await action();
      emit(AdminCategoriesLoaded(await repo.fetchCategories()));
      return true;
    } on ApiException catch (e) {
      emit(AdminCategoriesError(e.message));
      return false;
    }
  }
}
