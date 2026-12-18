import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import '../../domain/repositories/vehicle_repository.dart';
import '../datasources/demo_catalog.dart';
import '../models/vehicle_model.dart';

class VehicleRepositoryImpl implements VehicleRepository {
  VehicleRepositoryImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<VehicleSearchResult> searchVehicles(VehicleSearchFilter filter) async {
    try {
      final queryParams = <String, dynamic>{
        'page': 0,
        'size': 25,
        if (filter.query != null && filter.query!.trim().isNotEmpty)
          'query': filter.query!.trim(),
        if (filter.category != null && filter.category!.isNotEmpty)
          'category': filter.category,
        if (filter.city != null && filter.city!.trim().isNotEmpty)
          'city': filter.city!.trim(),
        if (filter.maxPrice != null) 'maxPrice': filter.maxPrice,
        if (filter.chauffeurAvailable != null)
          'chauffeurAvailable': filter.chauffeurAvailable,
      };

      final response = await _apiClient.dio.get<Map<String, dynamic>>(
        '/api/v1/vehicles',
        queryParameters: queryParams,
      );

      final data = response.data ?? <String, dynamic>{};
      final rawList = (data['content'] as List<dynamic>?) ?? const [];
      final vehicles = rawList
          .map((item) => VehicleModel.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList();

      return VehicleSearchResult(
        vehicles: vehicles,
        totalElements: (data['totalElements'] as num?)?.toInt() ?? vehicles.length,
      );
    } on DioException {
      // Graceful offline fallback so UI demos always remain interactive
      return DemoCatalog.filter(filter);
    }
  }
}
