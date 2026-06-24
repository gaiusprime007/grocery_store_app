import 'package:equatable/equatable.dart';
import 'package:flutter_api_services/flutter_api_services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../models/orders/address_model.dart';
import '../data/address_repository.dart';

sealed class AddressState extends Equatable {
  const AddressState();
  @override
  List<Object?> get props => [];
}

class AddressLoading extends AddressState {
  const AddressLoading();
}

class AddressLoaded extends AddressState {
  final List<AddressModel> addresses;
  final bool isMutating;
  const AddressLoaded(this.addresses, {this.isMutating = false});

  AddressModel? get defaultAddress => addresses.isEmpty
      ? null
      : addresses.firstWhere((a) => a.isDefault, orElse: () => addresses.first);

  @override
  List<Object?> get props => [addresses, isMutating];
}

class AddressError extends AddressState {
  final String message;
  const AddressError(this.message);
  @override
  List<Object?> get props => [message];
}

class AddressCubit extends Cubit<AddressState> {
  AddressCubit({required this.repo}) : super(const AddressLoading());

  final AddressRepository repo;

  Future<void> load() async {
    emit(const AddressLoading());
    try {
      emit(AddressLoaded(await repo.fetchAddresses()));
    } on ApiException catch (e) {
      emit(AddressError(e.message));
    } catch (_) {
      emit(const AddressError('Could not load your addresses.'));
    }
  }

  Future<void> add(AddressModel address) async {
    await _mutate(() => repo.addAddress(address));
  }

  Future<void> remove(String id) async {
    await _mutate(() => repo.deleteAddress(id));
  }

  Future<void> setDefault(String id) async {
    await _mutate(() => repo.setDefault(id));
  }

  Future<void> _mutate(Future<void> Function() action) async {
    final current = state;
    if (current is AddressLoaded) {
      emit(AddressLoaded(current.addresses, isMutating: true));
    }
    try {
      await action();
      emit(AddressLoaded(await repo.fetchAddresses()));
    } on ApiException catch (e) {
      emit(AddressError(e.message));
    }
  }
}
