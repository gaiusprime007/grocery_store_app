import 'package:equatable/equatable.dart';
import 'dart:async';

import '../../notifications/data/notification_stream.dart';
import 'package:flutter_api_services/flutter_api_services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../models/orders/orders_model.dart';
import '../data/order_repository.dart';

sealed class OrdersState extends Equatable {
  const OrdersState();
  @override
  List<Object?> get props => [];
}

class OrdersLoading extends OrdersState {
  const OrdersLoading();
}

class OrdersLoaded extends OrdersState {
  final List<OrdersModel> orders;
  const OrdersLoaded(this.orders);
  bool get isEmpty => orders.isEmpty;
  @override
  List<Object?> get props => [orders];
}

class OrdersError extends OrdersState {
  final String message;
  const OrdersError(this.message);
  @override
  List<Object?> get props => [message];
}

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit({required this.repo, this.liveStream})
    : super(const OrdersLoading()) {
    // The shell keeps this tab alive in an IndexedStack, so without this the
    // list is fetched once and then shows a stale status forever — a card
    // could say "Awaiting confirmation" while the order had moved on.
    if (liveStream != null) {
      liveStream!.connect();
      _live = liveStream!.events
          .where((e) => e.kind == 'order_status')
          .listen((_) => load(silent: true));
    }
  }

  final OrderRepository repo;

  /// Live order-status events. Optional so tests need no socket.
  final NotificationStream? liveStream;

  StreamSubscription<LiveNotification>? _live;

  @override
  Future<void> close() {
    _live?.cancel();
    return super.close();
  }

  /// [silent] refreshes in place, without flashing the spinner over a list
  /// that is already on screen.
  Future<void> load({bool silent = false}) async {
    if (!silent) emit(const OrdersLoading());
    try {
      emit(OrdersLoaded(await repo.fetchOrders()));
    } on ApiException catch (e) {
      emit(OrdersError(e.message));
    } catch (_) {
      emit(const OrdersError('Could not load your orders.'));
    }
  }
}
