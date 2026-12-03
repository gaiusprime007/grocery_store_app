import 'package:equatable/equatable.dart';
import 'package:flutter_api_services/flutter_api_services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../models/delivery/delivery_zone.dart';
import '../data/delivery_zone_repository.dart';

sealed class DeliveryZonesState extends Equatable {
  const DeliveryZonesState();
  @override
  List<Object?> get props => [];
}

class DeliveryZonesLoading extends DeliveryZonesState {
  const DeliveryZonesLoading();
}

class DeliveryZonesLoaded extends DeliveryZonesState {
  final List<DeliveryZone> zones;
  final List<Region> regions;
  const DeliveryZonesLoaded({required this.zones, required this.regions});

  /// With no zones the farm still delivers everywhere at its flat rate — the
  /// screen says so, because the first zone changes that.
  bool get isUnrestricted => zones.isEmpty;

  @override
  List<Object?> get props => [zones, regions];
}

class DeliveryZonesError extends DeliveryZonesState {
  final String message;
  const DeliveryZonesError(this.message);
  @override
  List<Object?> get props => [message];
}

class DeliveryZonesCubit extends Cubit<DeliveryZonesState> {
  DeliveryZonesCubit({required this.repo})
    : super(const DeliveryZonesLoading());

  final DeliveryZoneRepository repo;
  List<Region> _regions = const [];

  Future<void> load() async {
    emit(const DeliveryZonesLoading());
    try {
      // The region list rarely changes; fetch once and keep it.
      if (_regions.isEmpty) _regions = await repo.regions();
      emit(DeliveryZonesLoaded(zones: await repo.list(), regions: _regions));
    } on ApiException catch (e) {
      emit(DeliveryZonesError(e.message));
    } catch (e) {
      emit(DeliveryZonesError('Could not load delivery areas. ($e)'));
    }
  }

  Future<String?> save({
    required String region,
    String? city,
    required double fee,
  }) async {
    try {
      await repo.save(region: region, city: city, fee: fee);
      await load();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> remove(String id) async {
    try {
      await repo.remove(id);
      await load();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }
}
