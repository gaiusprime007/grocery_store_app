import 'package:equatable/equatable.dart';
import 'package:flutter_api_services/flutter_api_services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../models/cart/cart_model.dart';
import '../data/cart_repository.dart';

sealed class CartState extends Equatable {
  const CartState();
  @override
  List<Object?> get props => [];
}

class CartLoading extends CartState {
  const CartLoading();
}

class CartLoaded extends CartState {
  final CartModel cart;

  /// True while a mutation (add/update/remove) is in flight — the UI keeps the
  /// current cart visible and just shows a subtle busy indicator.
  final bool isMutating;
  const CartLoaded(this.cart, {this.isMutating = false});

  CartLoaded copyWith({CartModel? cart, bool? isMutating}) =>
      CartLoaded(cart ?? this.cart, isMutating: isMutating ?? this.isMutating);

  @override
  List<Object?> get props => [cart, isMutating];
}

class CartError extends CartState {
  final String message;
  const CartError(this.message);
  @override
  List<Object?> get props => [message];
}

/// Owns the shopping cart. Shared app-wide so the badge and screens stay in
/// sync — provided high in the widget tree for authenticated users.
class CartCubit extends Cubit<CartState> {
  CartCubit({required this.repo}) : super(const CartLoading());

  final CartRepository repo;

  Future<void> load() async {
    emit(const CartLoading());
    try {
      emit(CartLoaded(await repo.getCart()));
    } on ApiException catch (e) {
      emit(CartError(e.message));
    } catch (_) {
      emit(const CartError('Could not load your cart.'));
    }
  }

  /// Clears the in-memory cart on logout so the badge/screen don't briefly
  /// show the previous user's items before the next login loads a fresh one.
  void reset() => emit(const CartLoading());

  Future<void> addItem(String productId, {int quantity = 1}) =>
      _mutate(() => repo.addItem(productId: productId, quantity: quantity));

  Future<void> updateQuantity(String itemId, int quantity) {
    if (quantity <= 0) return removeItem(itemId);
    return _mutate(() => repo.updateItem(itemId: itemId, quantity: quantity));
  }

  Future<void> removeItem(String itemId) =>
      _mutate(() => repo.removeItem(itemId));

  Future<void> _mutate(Future<CartModel> Function() action) async {
    final current = state;
    if (current is CartLoaded) emit(current.copyWith(isMutating: true));
    try {
      emit(CartLoaded(await action()));
    } on ApiException catch (e) {
      // Keep the cart on screen, surface the error.
      if (current is CartLoaded) {
        emit(current.copyWith(isMutating: false));
      }
      emit(CartError(e.message));
      if (current is CartLoaded) emit(current.copyWith(isMutating: false));
    }
  }

  int get itemCount {
    final s = state;
    return s is CartLoaded ? s.cart.itemCount : 0;
  }
}
