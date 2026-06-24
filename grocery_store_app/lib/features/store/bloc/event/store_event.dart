import 'package:equatable/equatable.dart';

/// Things that happen on the store screen. (Rewritten — the old file modelled
/// *states* as events, e.g. `StoreLoaded`. A Bloc is right here: search needs
/// debounce and the list paginates.)
sealed class StoreEvent extends Equatable {
  const StoreEvent();
  @override
  List<Object?> get props => [];
}

/// First load — fetch categories + first page of products.
class StoreStarted extends StoreEvent {
  const StoreStarted();
}

/// Pull-to-refresh.
class StoreRefreshed extends StoreEvent {
  const StoreRefreshed();
}

/// A category chip was tapped (`null` = "All").
class StoreCategorySelected extends StoreEvent {
  final String? categoryId;
  const StoreCategorySelected(this.categoryId);
  @override
  List<Object?> get props => [categoryId];
}

/// Search box text changed (debounced in the bloc).
class StoreSearchChanged extends StoreEvent {
  final String query;
  const StoreSearchChanged(this.query);
  @override
  List<Object?> get props => [query];
}

/// Reached the end of the list — load the next page.
class StoreLoadMore extends StoreEvent {
  const StoreLoadMore();
}
