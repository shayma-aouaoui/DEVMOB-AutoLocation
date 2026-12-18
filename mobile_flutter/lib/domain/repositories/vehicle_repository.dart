import '../entities/vehicle_entity.dart';

class VehicleSearchFilter {
  const VehicleSearchFilter({
    this.query,
    this.category,
    this.city,
    this.maxPrice,
    this.chauffeurAvailable,
  });

  final String? query;
  final String? category;
  final String? city;
  final double? maxPrice;
  final bool? chauffeurAvailable;
}

class VehicleSearchResult {
  const VehicleSearchResult({
    required this.vehicles,
    required this.totalElements,
    this.isOfflineFallback = false,
  });

  final List<VehicleEntity> vehicles;
  final int totalElements;
  final bool isOfflineFallback;
}

abstract class VehicleRepository {
  Future<VehicleSearchResult> searchVehicles(VehicleSearchFilter filter);
}
