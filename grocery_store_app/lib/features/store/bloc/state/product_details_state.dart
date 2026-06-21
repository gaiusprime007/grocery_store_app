// MODES
// Idle mode
// user can view --
// Add to cart, change counter items
// Requires loading state
// Result state 4 states

// Cubit

import 'package:equatable/equatable.dart';
import 'package:grocery_store_app/models/products/product_model.dart';

enum CartStatus { initial, adding, success, failed }

sealed class ProductDetailsState extends Equatable {
  @override
  List<Object?> get props => [];
}

// isLoading state
class LoadingProductDetailsState extends ProductDetailsState {}

// PRoductsFethcedState
// Counter and add to cart button will not render a new screen, so nes
class ProductsDetailsLoaded extends ProductDetailsState {
  final ProductModel product;
  final int? quantity;
  final CartStatus? cartStatus;
  final String? message;

  ProductsDetailsLoaded({
    required this.product,
    this.quantity,
    this.cartStatus,
    this.message,
  });

  ProductsDetailsLoaded copywith({
    int? quantity,
    CartStatus? cartStatus,
    String? message,
  }) {
    return ProductsDetailsLoaded(
      product: product,
      quantity: quantity ?? this.quantity,
      cartStatus: cartStatus ?? this.cartStatus,
    );
  }

  @override
  List<Object?> get props => [product, quantity, cartStatus, message];
}

class FailedToLoadProductDetails extends ProductDetailsState {
  final String message;

  FailedToLoadProductDetails(this.message);

  @override
  List<Object?> get props => [message];
}

