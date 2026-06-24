import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_api_services/flutter_api_services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stream_transform/stream_transform.dart';

import '../../../models/products/category_model.dart';
import '../../../models/products/product_model.dart';
import '../data/product_repository.dart';
import 'event/store_event.dart';
import 'state/store_state.dart';

/// Catalogue browsing. A Bloc because search is debounced and the list
/// paginates — both timing-sensitive (per the team's BLoC guide).
class StoreBloc extends Bloc<StoreEvent, StoreState> {
  StoreBloc({required this.repo}) : super(const StoreLoading()) {
    on<StoreStarted>(_onStarted);
    on<StoreRefreshed>(_onRefreshed);
    on<StoreCategorySelected>(_onCategorySelected);
    on<StoreLoadMore>(_onLoadMore, transformer: droppable());
    on<StoreSearchChanged>(
      _onSearchChanged,
      transformer: (events, mapper) =>
          events.debounce(const Duration(milliseconds: 300)).switchMap(mapper),
    );
  }

  final ProductRepository repo;
  static const _pageSize = 20;
  int _page = 1;

  Future<void> _loadInitial(
    Emitter<StoreState> emit, {
    String? categoryId,
    String query = '',
    List<CategoryModel>? knownCategories,
  }) async {
    _page = 1;
    try {
      final categories =
          knownCategories ?? await repo.fetchCategories();
      final products = await repo.fetchProducts(
        categoryId: categoryId,
        page: _page,
        limit: _pageSize,
      );
      emit(
        StoreLoaded(
          products: products,
          categories: categories,
          selectedCategoryId: categoryId,
          query: query,
          hasReachedEnd: products.length < _pageSize,
        ),
      );
    } on ApiException catch (e) {
      emit(StoreError(e.message));
    } catch (_) {
      emit(const StoreError('Could not load products.'));
    }
  }

  Future<void> _onStarted(StoreStarted event, Emitter<StoreState> emit) {
    emit(const StoreLoading());
    return _loadInitial(emit);
  }

  Future<void> _onRefreshed(StoreRefreshed event, Emitter<StoreState> emit) {
    final s = state;
    return _loadInitial(
      emit,
      categoryId: s is StoreLoaded ? s.selectedCategoryId : null,
      query: s is StoreLoaded ? s.query : '',
    );
  }

  Future<void> _onCategorySelected(
    StoreCategorySelected event,
    Emitter<StoreState> emit,
  ) {
    final s = state;
    final categories = s is StoreLoaded ? s.categories : null;
    emit(const StoreLoading());
    return _loadInitial(
      emit,
      categoryId: event.categoryId,
      knownCategories: categories,
    );
  }

  void _onSearchChanged(StoreSearchChanged event, Emitter<StoreState> emit) {
    final s = state;
    if (s is StoreLoaded) emit(s.copyWith(query: event.query));
  }

  Future<void> _onLoadMore(
    StoreLoadMore event,
    Emitter<StoreState> emit,
  ) async {
    final s = state;
    if (s is! StoreLoaded || s.isLoadingMore || s.hasReachedEnd) return;
    // Pagination is meaningless while actively searching client-side.
    if (s.query.trim().isNotEmpty) return;

    emit(s.copyWith(isLoadingMore: true));
    try {
      final next = await repo.fetchProducts(
        categoryId: s.selectedCategoryId,
        page: _page + 1,
        limit: _pageSize,
      );
      _page += 1;
      emit(
        s.copyWith(
          products: <ProductModel>[...s.products, ...next],
          isLoadingMore: false,
          hasReachedEnd: next.length < _pageSize,
        ),
      );
    } catch (_) {
      emit(s.copyWith(isLoadingMore: false));
    }
  }
}
