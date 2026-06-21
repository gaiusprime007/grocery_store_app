import 'package:equatable/equatable.dart';
import 'package:grocery_store_app/models/products/product_model.dart';

sealed class StoreEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

// Store in loading state
class StoreLoading extends StoreEvent {}

//Loaded successfully

class StoreLoaded extends StoreEvent {
  final List<ProductModel>? products;

  StoreLoaded(this.products);

   @override
  List<Object?> get props => [products];
}


// Loaded but empty
class StoreLoadedWithNoData extends StoreEvent {}


// Failed to Load
class StoreFailedToLoad extends StoreEvent {
  final String? message;

  StoreFailedToLoad(this.message);

   @override
  List<Object?> get props => [message];
}
