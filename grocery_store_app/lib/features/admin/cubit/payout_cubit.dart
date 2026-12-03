import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../models/payments/payout_bank.dart';
import '../../../models/payments/payout_method_model.dart';
import '../data/payout_repository.dart';

sealed class PayoutState extends Equatable {
  const PayoutState();
  @override
  List<Object?> get props => [];
}

class PayoutLoading extends PayoutState {
  const PayoutLoading();
}

class PayoutLoaded extends PayoutState {
  final List<PayoutMethodModel> methods;
  const PayoutLoaded(this.methods);
  @override
  List<Object?> get props => [methods];
}

class PayoutError extends PayoutState {
  final String message;
  const PayoutError(this.message);
  @override
  List<Object?> get props => [message];
}

/// Farmer payout accounts (settlement). Local-first via [PayoutRepository].
class PayoutCubit extends Cubit<PayoutState> {
  PayoutCubit({required this.repo}) : super(const PayoutLoading());

  final PayoutRepository repo;

  Future<void> load() async {
    emit(const PayoutLoading());
    try {
      emit(PayoutLoaded(await repo.fetch()));
    } catch (_) {
      emit(const PayoutError('Could not load payout methods.'));
    }
  }

  Future<void> add(PayoutMethodModel method) async =>
      emit(PayoutLoaded(await repo.add(method)));

  Future<void> remove(String id) async =>
      emit(PayoutLoaded(await repo.remove(id)));

  Future<void> setDefault(String id) async =>
      emit(PayoutLoaded(await repo.setDefault(id)));

  /// Lookups used by the add form. They don't change list state, so they
  /// return rather than emit.
  Future<List<PayoutBank>> banks(String type) => repo.banks(type);

  Future<String> resolveAccountName({
    required String accountNumber,
    required String bankCode,
    required String type,
  }) => repo.resolveAccountName(
    accountNumber: accountNumber,
    bankCode: bankCode,
    type: type,
  );
}
