import 'package:equatable/equatable.dart';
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
  OrdersCubit({required this.repo}) : super(const OrdersLoading());

  final OrderRepository repo;

  Future<void> load() async {
    emit(const OrdersLoading());
    try {
      emit(OrdersLoaded(await repo.fetchOrders()));
    } on ApiException catch (e) {
      emit(OrdersError(e.message));
    } catch (_) {
      emit(const OrdersError('Could not load your orders.'));
    }
  }
}
