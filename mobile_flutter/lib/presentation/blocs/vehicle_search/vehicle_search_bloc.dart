import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/vehicle_entity.dart';
import '../../../domain/repositories/vehicle_repository.dart';

// --- Events ---
sealed class VehicleSearchEvent extends Equatable {
  const VehicleSearchEvent();
  @override
  List<Object?> get props => [];
}

final class VehicleSearchTriggered extends VehicleSearchEvent {
  const VehicleSearchTriggered({
    this.query,
    this.category,
    this.chauffeurOnly,
    this.clearCategory = false,
  });

  final String? query;
  final String? category;
  final bool? chauffeurOnly;
  final bool clearCategory;

  @override
  List<Object?> get props => [query, category, chauffeurOnly, clearCategory];
}

// --- State ---
enum VehicleSearchStatus { initial, loading, loaded, failure }

class VehicleSearchState extends Equatable {
  const VehicleSearchState({
    this.status = VehicleSearchStatus.initial,
    this.vehicles = const [],
    this.totalElements = 0,
    this.query = '',
    this.selectedCategory,
    this.chauffeurOnly = false,
    this.isOfflineFallback = false,
    this.errorMessage,
  });

  final VehicleSearchStatus status;
  final List<VehicleEntity> vehicles;
  final int totalElements;
  final String query;
  final String? selectedCategory;
  final bool chauffeurOnly;
  final bool isOfflineFallback;
  final String? errorMessage;

  VehicleSearchState copyWith({
    VehicleSearchStatus? status,
    List<VehicleEntity>? vehicles,
    int? totalElements,
    String? query,
    String? selectedCategory,
    bool clearCategory = false,
    bool? chauffeurOnly,
    bool? isOfflineFallback,
    String? errorMessage,
  }) {
    return VehicleSearchState(
      status: status ?? this.status,
      vehicles: vehicles ?? this.vehicles,
      totalElements: totalElements ?? this.totalElements,
      query: query ?? this.query,
      selectedCategory:
          clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      chauffeurOnly: chauffeurOnly ?? this.chauffeurOnly,
      isOfflineFallback: isOfflineFallback ?? this.isOfflineFallback,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        vehicles,
        totalElements,
        query,
        selectedCategory,
        chauffeurOnly,
        isOfflineFallback,
        errorMessage,
      ];
}

// --- BLoC ---
class VehicleSearchBloc extends Bloc<VehicleSearchEvent, VehicleSearchState> {
  VehicleSearchBloc(this._vehicleRepository)
      : super(const VehicleSearchState()) {
    on<VehicleSearchTriggered>(_onSearch);
  }

  final VehicleRepository _vehicleRepository;

  Future<void> _onSearch(
    VehicleSearchTriggered event,
    Emitter<VehicleSearchState> emit,
  ) async {
    final nextQuery = event.query ?? state.query;
    final nextCategory =
        event.clearCategory ? null : (event.category ?? state.selectedCategory);
    final nextChauffeur = event.chauffeurOnly ?? state.chauffeurOnly;

    emit(state.copyWith(
      status: VehicleSearchStatus.loading,
      query: nextQuery,
      selectedCategory: nextCategory,
      clearCategory: event.clearCategory,
      chauffeurOnly: nextChauffeur,
    ));

    try {
      final result = await _vehicleRepository.searchVehicles(
        VehicleSearchFilter(
          query: nextQuery,
          category: nextCategory,
          chauffeurAvailable: nextChauffeur ? true : null,
        ),
      );
      emit(state.copyWith(
        status: VehicleSearchStatus.loaded,
        vehicles: result.vehicles,
        totalElements: result.totalElements,
        isOfflineFallback: result.isOfflineFallback,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: VehicleSearchStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }
}
