import '../entities/chauffeur_mission_entity.dart';

abstract class ChauffeurRepository {
  Future<List<ChauffeurMissionEntity>> getMissions();
  Future<ChauffeurMissionEntity> advanceMissionStatus(
    ChauffeurMissionEntity mission,
  );
}
