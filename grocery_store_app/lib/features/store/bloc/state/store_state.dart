// Idle mode for showing all the feed
// User will scroll therefore requires loading
// Feed can be empty

//  Ilde --> Loading --> Resullt(Feed/No feed/ error)(3 STates)
// Scrolling required so it's a bloc

import 'package:equatable/equatable.dart';
import 'package:grocery_store_app/models/cart/cart_items_model.dart';
import 'package:grocery_store_app/models/cart/cart_model.dart';
import 'package:grocery_store_app/models/products/product_model.dart';

sealed class StoreState extends Equatable {
  @override
  List<Object?> get props => [];
}

// Idle state
class IdleStoreState extends StoreState {}

// Processing Store state
class LoadingStoreState extends StoreState {}

// StoreITems State
class StoreProductsLoaded extends StoreState {
  final List<ProductModel>? products;
  final String? likeStatus;
  final CartItemsModel? addToCart;

  StoreProductsLoaded({this.products, this.likeStatus, this.addToCart});

  StoreProductsLoaded copywith({
    String? likeStatus,
    final CartItemsModel? addToCart,
  }) {
    return StoreProductsLoaded(
      products: products,
      likeStatus: likeStatus ?? this.likeStatus,
      addToCart: addToCart ?? this.addToCart ,
    );
  }

  @override
  List<Object?> get props => [products];
}

// Nothnig to fetch
class NoStoreItemsState extends StoreState {
  final String message;

  NoStoreItemsState(this.message);

  @override
  List<Object?> get props => [message];
}

// Failed due to error
class FailedStoreState extends StoreState {
  final String message;

  FailedStoreState(this.message);

  @override
  List<Object?> get props => [message];
}
