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

  /// Product ids with an in-flight change. Per-product, not a single global
  /// flag: a global one disabled every stepper on every tile at once, so
  /// tapping one counter made the whole list flicker.
  final Set<String> pending;

  /// Set when a change failed and was rolled back. One-shot: the screen shows
  /// it and the next emit clears it.
  final String? error;

  const AdminInventoryLoaded(this.items, {this.pending = const {}, this.error});

  bool isPending(String? productId) =>
      productId != null && pending.contains(productId);

  AdminInventoryLoaded copyWith({
    List<ProductInventoryModel>? items,
    Set<String>? pending,
    String? error,
  }) => AdminInventoryLoaded(
    items ?? this.items,
    pending: pending ?? this.pending,
    error: error,
  );

  @override
  List<Object?> get props => [items, pending, error];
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

  /// Nudge one product's stock.
  ///
  /// The new quantity is applied locally first and only that product is
  /// marked pending, so the tap feels instant and no other tile rebuilds.
  /// A failure rolls that one tile back — the list is never torn down.
  Future<void> adjust(String productId, int adjustment, {String? reason}) {
    // A product with no inventory row yet can't be *adjusted* — the backend
    // answers "Inventory record not found. Create it first." Setting an
    // absolute quantity upserts the row, so the first tap on a new product
    // creates it instead of failing.
    final s = state;
    final tracked =
        s is AdminInventoryLoaded &&
        s.items.any((i) => i.productId == productId);

    if (!tracked) {
      final start = adjustment > 0 ? adjustment : 0;
      return _mutateOne(
        productId,
        (_) => start,
        () => repo.setStock(productId: productId, quantity: start),
      );
    }

    return _mutateOne(
      productId,
      (q) => q + adjustment,
      () => repo.adjustStock(
        productId: productId,
        adjustment: adjustment,
        reason: reason,
      ),
    );
  }

  Future<void> setStock(String productId, int quantity) => _mutateOne(
    productId,
    (_) => quantity,
    () => repo.setStock(productId: productId, quantity: quantity),
  );

  Future<void> _mutateOne(
    String productId,
    int Function(int current) next,
    Future<void> Function() action,
  ) async {
    final current = state;
    if (current is! AdminInventoryLoaded) return;

    final before = current.items;
    final known = before.any((i) => i.productId == productId);

    final optimistic = [
      for (final it in before)
        if (it.productId == productId)
          it.copyWith(quantity: next(it.quantity).clamp(0, 1 << 31))
        else
          it,
      // A product with no row yet still has to show its new figure, or the
      // tap looks like it did nothing.
      if (!known)
        ProductInventoryModel(
          productId: productId,
          quantity: next(0).clamp(0, 1 << 31),
        ),
    ];

    emit(
      current.copyWith(
        items: optimistic,
        pending: {...current.pending, productId},
      ),
    );

    try {
      await action();

      // A row that has just been created has no server id yet, so pull the
      // real one in. Only on first creation — the common path never refetches.
      if (!known) {
        try {
          final fresh = await repo.fetchInventory();
          emit(
            AdminInventoryLoaded(
              fresh,
              pending: {...?(state as AdminInventoryLoaded?)?.pending}
                ..remove(productId),
            ),
          );
          return;
        } on ApiException {
          // Keep the optimistic row; it's accurate, just missing its id.
        }
      }

      final after = state;
      if (after is AdminInventoryLoaded) {
        emit(after.copyWith(pending: {...after.pending}..remove(productId)));
      }
    } on ApiException catch (e) {
      // Roll back just this product; everything else stays as it was.
      final after = state;
      final items = after is AdminInventoryLoaded ? after.items : optimistic;
      emit(
        AdminInventoryLoaded(
          [
            for (final it in items)
              if (it.productId != productId)
                it
              else if (known)
                before.firstWhere(
                  (b) => b.productId == productId,
                  orElse: () => it,
                ),
          ],
          pending: after is AdminInventoryLoaded
              ? ({...after.pending}..remove(productId))
              : const {},
          error: e.message,
        ),
      );
    }
  }
}
