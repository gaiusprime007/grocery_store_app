import 'package:equatable/equatable.dart';
import 'dart:async';

import '../../notifications/data/notification_stream.dart';
import 'package:flutter_api_services/flutter_api_services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../models/orders/orders_model.dart';
import '../data/admin_repository.dart';

sealed class AdminOrdersState extends Equatable {
  const AdminOrdersState();
  @override
  List<Object?> get props => [];
}

class AdminOrdersLoading extends AdminOrdersState {
  const AdminOrdersLoading();
}

class AdminOrdersLoaded extends AdminOrdersState {
  final List<OrdersModel> orders;
  final bool isMutating;
  const AdminOrdersLoaded(this.orders, {this.isMutating = false});

  Map<OrderStatus, int> get countsByStatus {
    final map = {for (final s in OrderStatus.values) s: 0};
    for (final o in orders) {
      map[o.status] = (map[o.status] ?? 0) + 1;
    }
    return map;
  }

  @override
  List<Object?> get props => [orders, isMutating];
}

class AdminOrdersError extends AdminOrdersState {
  final String message;
  const AdminOrdersError(this.message);
  @override
  List<Object?> get props => [message];
}

/// Admin order fulfilment — list all orders, advance their status.
class AdminOrdersCubit extends Cubit<AdminOrdersState> {
  AdminOrdersCubit({required this.repo, this.liveStream})
    : super(const AdminOrdersLoading()) {
    // New orders and status moves arrive live, so a farm watching this screen
    // sees them without pulling to refresh.
    if (liveStream != null) {
      liveStream!.connect();
      _live = liveStream!.events
          .where((e) => e.kind == 'order_status')
          .listen((_) => load(silent: true));
    }
  }

  final AdminRepository repo;

  /// Live order-status events. Optional so tests need no socket.
  final NotificationStream? liveStream;

  StreamSubscription<LiveNotification>? _live;

  @override
  Future<void> close() {
    _live?.cancel();
    return super.close();
  }

  Future<void> load({bool silent = false}) async {
    if (!silent) emit(const AdminOrdersLoading());
    try {
      emit(AdminOrdersLoaded(await repo.fetchOrders()));
    } on ApiException catch (e) {
      emit(AdminOrdersError(e.message));
    } catch (_) {
      emit(const AdminOrdersError('Could not load orders.'));
    }
  }

  Future<void> updateStatus(String id, OrderStatus status) async {
    final current = state;
    if (current is AdminOrdersLoaded) {
      emit(AdminOrdersLoaded(current.orders, isMutating: true));
    }
    try {
      await repo.updateOrderStatus(id, status);
      emit(AdminOrdersLoaded(await repo.fetchOrders()));
    } on ApiException catch (e) {
      emit(AdminOrdersError(e.message));
    }
  }
}
