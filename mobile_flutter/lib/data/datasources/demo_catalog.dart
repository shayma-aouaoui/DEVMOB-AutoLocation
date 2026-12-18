import '../../domain/entities/vehicle_entity.dart';
import '../../domain/repositories/vehicle_repository.dart';

/// Built-in offline fallback catalog so the Flutter slice remains demoable
/// even when the local Spring Boot backend is not started.
class DemoCatalog {
  DemoCatalog._();

  static const List<VehicleEntity> vehicles = [
    VehicleEntity(
      id: 'demo-1',
      brand: 'Tesla',
      model: 'Model 3 Highland',
      modelYear: 2025,
      category: 'ELECTRIC',
      transmission: 'AUTOMATIC',
      fuelType: 'ELECTRIC',
      seats: 5,
      dailyPrice: 115,
      chauffeurAvailable: true,
      city: 'Tunis',
      status: 'AVAILABLE',
      distanceKm: 1.4,
    ),
    VehicleEntity(
      id: 'demo-2',
      brand: 'Mercedes-Benz',
      model: 'S-Class 580',
      modelYear: 2026,
      category: 'LUXURY',
      transmission: 'AUTOMATIC',
      fuelType: 'HYBRID',
      seats: 5,
      dailyPrice: 290,
      chauffeurAvailable: true,
      city: 'Tunis',
      status: 'AVAILABLE',
      distanceKm: 2.1,
    ),
    VehicleEntity(
      id: 'demo-3',
      brand: 'BMW',
      model: 'X5 xDrive',
      modelYear: 2025,
      category: 'SUV',
      transmission: 'AUTOMATIC',
      fuelType: 'DIESEL',
      seats: 5,
      dailyPrice: 165,
      chauffeurAvailable: true,
      city: 'Hammamet',
      status: 'AVAILABLE',
      distanceKm: 4.8,
    ),
    VehicleEntity(
      id: 'demo-4',
      brand: 'Peugeot',
      model: '208 GT',
      modelYear: 2024,
      category: 'ECONOMY',
      transmission: 'MANUAL',
      fuelType: 'PETROL',
      seats: 5,
      dailyPrice: 45,
      chauffeurAvailable: false,
      city: 'Sousse',
      status: 'AVAILABLE',
      distanceKm: 3.2,
    ),
    VehicleEntity(
      id: 'demo-5',
      brand: 'Porsche',
      model: 'Taycan 4S',
      modelYear: 2026,
      category: 'LUXURY',
      transmission: 'AUTOMATIC',
      fuelType: 'ELECTRIC',
      seats: 4,
      dailyPrice: 340,
      chauffeurAvailable: true,
      city: 'Tunis',
      status: 'AVAILABLE',
      distanceKm: 2.9,
    ),
    VehicleEntity(
      id: 'demo-6',
      brand: 'Mercedes-Benz',
      model: 'V-Class VIP',
      modelYear: 2025,
      category: 'VAN',
      transmission: 'AUTOMATIC',
      fuelType: 'DIESEL',
      seats: 8,
      dailyPrice: 210,
      chauffeurAvailable: true,
      city: 'Djerba',
      status: 'AVAILABLE',
      distanceKm: 5.5,
    ),
  ];

  static VehicleSearchResult filter(VehicleSearchFilter filter) {
    final results = vehicles.where((v) {
      if (filter.category != null &&
          filter.category!.isNotEmpty &&
          v.category != filter.category) {
        return false;
      }
      if (filter.chauffeurAvailable == true && !v.chauffeurAvailable) {
        return false;
      }
      if (filter.maxPrice != null && v.dailyPrice > filter.maxPrice!) {
        return false;
      }
      if (filter.query != null && filter.query!.trim().isNotEmpty) {
        final q = filter.query!.trim().toLowerCase();
        final matches = v.brand.toLowerCase().contains(q) ||
            v.model.toLowerCase().contains(q) ||
            v.city.toLowerCase().contains(q);
        if (!matches) return false;
      }
      return true;
    }).toList();

    return VehicleSearchResult(
      vehicles: results,
      totalElements: results.length,
      isOfflineFallback: true,
    );
  }
}
