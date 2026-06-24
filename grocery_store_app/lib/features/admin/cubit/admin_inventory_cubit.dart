import 'package:equatable/equatable.dart';
import 'package:flutter_api_services/flutter_api_services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../models/products/product_inventory.dart';
import '../data/admin_repository.dart';

sealed class AdminInventoryState extends Equatable {
  const AdminInventoryState();
  @override
  List<Object?> get props => [];
}

class AdminInventoryLoading extends AdminInventoryState {
  const AdminInventoryLoading();
}

class AdminInventoryLoaded extends AdminInventoryState {
  final List<ProductInventoryModel> items;
  final bool isMutating;
  const AdminInventoryLoaded(this.items, {this.isMutating = false});
  @override
  List<Object?> get props => [items, isMutating];
}

class AdminInventoryError extends AdminInventoryState {
  final String message;
  const AdminInventoryError(this.message);
  @override
  List<Object?> get props => [message];
}

/// Admin stock management — view levels, set/adjust quantities.
class AdminInventoryCubit extends Cubit<AdminInventoryState> {
  AdminInventoryCubit({required this.repo})
      : super(const AdminInventoryLoading());

  final AdminRepository repo;

  Future<void> load() async {
    emit(const AdminInventoryLoading());
    try {
      emit(AdminInventoryLoaded(await repo.fetchInventory()));
    } on ApiException catch (e) {
      emit(AdminInventoryError(e.message));
    } catch (_) {
      emit(const AdminInventoryError('Could not load inventory.'));
    }
  }

  Future<void> adjust(String productId, int adjustment, {String? reason}) async {
    await _mutate(() =>
        repo.adjustStock(productId: productId, adjustment: adjustment, reason: reason));
  }

  Future<void> setStock(String productId, int quantity) async {
    await _mutate(() => repo.setStock(productId: productId, quantity: quantity));
  }

  Future<void> _mutate(Future<void> Function() action) async {
    final current = state;
    if (current is AdminInventoryLoaded) {
      emit(AdminInventoryLoaded(current.items, isMutating: true));
    }
    try {
      await action();
      emit(AdminInventoryLoaded(await repo.fetchInventory()));
    } on ApiException catch (e) {
      emit(AdminInventoryError(e.message));
    }
  }
}
