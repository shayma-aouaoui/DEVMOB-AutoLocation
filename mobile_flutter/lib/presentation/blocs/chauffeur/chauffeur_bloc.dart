import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/chauffeur_mission_entity.dart';
import '../../../domain/repositories/chauffeur_repository.dart';

// --- Events ---
sealed class ChauffeurEvent extends Equatable {
  const ChauffeurEvent();
  @override
  List<Object?> get props => [];
}

final class ChauffeurMissionsRequested extends ChauffeurEvent {
  const ChauffeurMissionsRequested();
}

final class ChauffeurMissionAdvanced extends ChauffeurEvent {
  const ChauffeurMissionAdvanced(this.mission);
  final ChauffeurMissionEntity mission;

  @override
  List<Object?> get props => [mission];
}

// --- State ---
class ChauffeurState extends Equatable {
  const ChauffeurState({
    this.missions = const [],
    this.loading = false,
  });

  final List<ChauffeurMissionEntity> missions;
  final bool loading;

  int get completedCount =>
      missions.where((m) => m.status == 'COMPLETED').length;

  double get totalEarningsTnd => missions
      .where((m) => m.status != 'AVAILABLE')
      .fold(0.0, (sum, m) => sum + m.earningsTnd);

  ChauffeurState copyWith({
    List<ChauffeurMissionEntity>? missions,
    bool? loading,
  }) {
    return ChauffeurState(
      missions: missions ?? this.missions,
      loading: loading ?? this.loading,
    );
  }

  @override
  List<Object?> get props => [missions, loading];
}

// --- BLoC ---
class ChauffeurBloc extends Bloc<ChauffeurEvent, ChauffeurState> {
  ChauffeurBloc(this._repository) : super(const ChauffeurState()) {
    on<ChauffeurMissionsRequested>(_onLoad);
    on<ChauffeurMissionAdvanced>(_onAdvance);
  }

  final ChauffeurRepository _repository;

  Future<void> _onLoad(
    ChauffeurMissionsRequested event,
    Emitter<ChauffeurState> emit,
  ) async {
    emit(state.copyWith(loading: true));
    final items = await _repository.getMissions();
    emit(state.copyWith(missions: items, loading: false));
  }

  Future<void> _onAdvance(
    ChauffeurMissionAdvanced event,
    Emitter<ChauffeurState> emit,
  ) async {
    final updated = await _repository.advanceMissionStatus(event.mission);
    final nextList = state.missions
        .map((m) => m.id == updated.id ? updated : m)
        .toList();
    emit(state.copyWith(missions: nextList));
  }
}
