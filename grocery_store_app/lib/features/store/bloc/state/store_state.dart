import 'package:equatable/equatable.dart';

import '../../../../models/products/category_model.dart';
import '../../../../models/products/product_model.dart';

/// Store screen modes. (Rewritten to API-accurate models; the old version
/// referenced invented fields and a `CartItemsModel` that didn't belong here.)
sealed class StoreState extends Equatable {
  const StoreState();
  @override
  List<Object?> get props => [];
}

class StoreLoading extends StoreState {
  const StoreLoading();
}

/// Loaded — shows the (filtered) catalogue. Loading-more and empty are flags
/// *inside* this state so the user keeps seeing the list during pagination.
class StoreLoaded extends StoreState {
  final List<ProductModel> products;
  final List<CategoryModel> categories;
  final String? selectedCategoryId;
  final String query;
  final bool isLoadingMore;
  final bool hasReachedEnd;

  const StoreLoaded({
    required this.products,
    required this.categories,
    this.selectedCategoryId,
    this.query = '',
    this.isLoadingMore = false,
    this.hasReachedEnd = false,
  });

  /// Catalogue filtered by the current search query (category filtering is done
  /// server-side via `category_id`).
  List<ProductModel> get visibleProducts {
    if (query.trim().isEmpty) return products;
    final q = query.toLowerCase();
    return products
        .where((p) => (p.name ?? '').toLowerCase().contains(q))
        .toList();
  }

  bool get isEmpty => visibleProducts.isEmpty;

  StoreLoaded copyWith({
    List<ProductModel>? products,
    List<CategoryModel>? categories,
    String? selectedCategoryId,
    bool resetCategory = false,
    String? query,
    bool? isLoadingMore,
    bool? hasReachedEnd,
  }) {
    return StoreLoaded(
      products: products ?? this.products,
      categories: categories ?? this.categories,
      selectedCategoryId: resetCategory
          ? null
          : (selectedCategoryId ?? this.selectedCategoryId),
      query: query ?? this.query,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasReachedEnd: hasReachedEnd ?? this.hasReachedEnd,
    );
  }

  @override
  List<Object?> get props => [
    products,
    categories,
    selectedCategoryId,
    query,
    isLoadingMore,
    hasReachedEnd,
  ];
}

class StoreError extends StoreState {
  final String message;
  const StoreError(this.message);
  @override
  List<Object?> get props => [message];
}
