import '../../domain/entities/vehicle_entity.dart';

class VehicleModel extends VehicleEntity {
  const VehicleModel({
    required super.id,
    required super.brand,
    required super.model,
    required super.modelYear,
    required super.category,
    required super.transmission,
    required super.fuelType,
    required super.seats,
    required super.dailyPrice,
    required super.chauffeurAvailable,
    required super.city,
    required super.status,
    super.distanceKm,
  });

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      id: json['id']?.toString() ?? '',
      brand: json['brand']?.toString() ?? '',
      model: json['model']?.toString() ?? '',
      modelYear: (json['modelYear'] as num?)?.toInt() ?? 2025,
      category: json['category']?.toString() ?? 'ECONOMY',
      transmission: json['transmission']?.toString() ?? 'AUTOMATIC',
      fuelType: json['fuelType']?.toString() ?? 'PETROL',
      seats: (json['seats'] as num?)?.toInt() ?? 5,
      dailyPrice: (json['dailyPrice'] as num?)?.toDouble() ?? 0.0,
      chauffeurAvailable: json['chauffeurAvailable'] as bool? ?? false,
      city: json['city']?.toString() ?? 'Tunis',
      status: json['status']?.toString() ?? 'AVAILABLE',
      distanceKm: (json['distanceKm'] as num?)?.toDouble(),
    );
  }
}
