import 'package:equatable/equatable.dart';

class VehicleEntity extends Equatable {
  const VehicleEntity({
    required this.id,
    required this.brand,
    required this.model,
    required this.modelYear,
    required this.category,
    required this.transmission,
    required this.fuelType,
    required this.seats,
    required this.dailyPrice,
    required this.chauffeurAvailable,
    required this.city,
    required this.status,
    this.distanceKm,
  });

  final String id;
  final String brand;
  final String model;
  final int modelYear;
  final String category;
  final String transmission;
  final String fuelType;
  final int seats;
  final double dailyPrice;
  final bool chauffeurAvailable;
  final String city;
  final String status;
  final double? distanceKm;

  String get displayName => '$brand $model';

  @override
  List<Object?> get props => [
        id,
        brand,
        model,
        modelYear,
        category,
        transmission,
        fuelType,
        seats,
        dailyPrice,
        chauffeurAvailable,
        city,
        status,
        distanceKm,
      ];
}
