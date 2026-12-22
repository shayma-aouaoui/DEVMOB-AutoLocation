import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import '../../domain/entities/chauffeur_mission_entity.dart';
import '../../domain/repositories/chauffeur_repository.dart';

class ChauffeurRepositoryImpl implements ChauffeurRepository {
  ChauffeurRepositoryImpl(this._apiClient);

  final ApiClient _apiClient;

  final List<ChauffeurMissionEntity> _demoMissions = [
    const ChauffeurMissionEntity(
      id: 'mis-1',
      vehicleName: 'Mercedes-Benz S-Class 580',
      pickupCity: 'Tunis Carthage Airport',
      dropoffCity: 'Hammamet Yasmine',
      rentalDays: 4,
      earningsTnd: 180.0,
      status: 'AVAILABLE',
    ),
    const ChauffeurMissionEntity(
      id: 'mis-2',
      vehicleName: 'BMW X5 xDrive',
      pickupCity: 'Lac 2, Tunis',
      dropoffCity: 'Sousse Port El Kantaoui',
      rentalDays: 3,
      earningsTnd: 135.0,
      status: 'ACCEPTED',
    ),
    const ChauffeurMissionEntity(
      id: 'mis-3',
      vehicleName: 'Mercedes-Benz V-Class VIP',
      pickupCity: 'Tunis Centre',
      dropoffCity: 'Djerba Midoun',
      rentalDays: 6,
      earningsTnd: 270.0,
      status: 'AVAILABLE',
    ),
  ];

  @override
  Future<List<ChauffeurMissionEntity>> getMissions() async {
    try {
      final response = await _apiClient.dio
          .get<List<dynamic>>('/api/v1/bookings/chauffeur/missions');
      final list = response.data ?? const [];
      if (list.isEmpty) {
        return List<ChauffeurMissionEntity>.unmodifiable(_demoMissions);
      }
      return list.map((raw) {
        final m = Map<String, dynamic>.from(raw as Map);
        return ChauffeurMissionEntity(
          id: m['id']?.toString() ?? '',
          vehicleName: 'Chauffeur Vehicle',
          pickupCity: m['pickupCity']?.toString() ?? 'Tunis',
          dropoffCity: m['dropoffCity']?.toString() ?? 'Hammamet',
          rentalDays: (m['rentalDays'] as num?)?.toInt() ?? 1,
          earningsTnd: (m['chauffeurFee'] as num?)?.toDouble() ?? 45.0,
          status: m['status']?.toString() == 'ACTIVE' ? 'IN_PROGRESS' : 'AVAILABLE',
        );
      }).toList();
    } on DioException {
      return List<ChauffeurMissionEntity>.unmodifiable(_demoMissions);
    }
  }

  @override
  Future<ChauffeurMissionEntity> advanceMissionStatus(
    ChauffeurMissionEntity mission,
  ) async {
    final nextStatus = switch (mission.status) {
      'AVAILABLE' => 'ACCEPTED',
      'ACCEPTED' => 'IN_PROGRESS',
      'IN_PROGRESS' => 'COMPLETED',
      _ => 'COMPLETED',
    };
    final updated = mission.copyWith(status: nextStatus);
    final idx = _demoMissions.indexWhere((m) => m.id == mission.id);
    if (idx != -1) {
      _demoMissions[idx] = updated;
    }
    return updated;
  }
}
