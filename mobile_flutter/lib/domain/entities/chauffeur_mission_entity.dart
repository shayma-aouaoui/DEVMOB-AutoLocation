import 'package:equatable/equatable.dart';

class ChauffeurMissionEntity extends Equatable {
  const ChauffeurMissionEntity({
    required this.id,
    required this.vehicleName,
    required this.pickupCity,
    required this.dropoffCity,
    required this.rentalDays,
    required this.earningsTnd,
    required this.status,
  });

  final String id;
  final String vehicleName;
  final String pickupCity;
  final String dropoffCity;
  final int rentalDays;
  final double earningsTnd;
  final String status; // AVAILABLE, ACCEPTED, IN_PROGRESS, COMPLETED

  ChauffeurMissionEntity copyWith({String? status}) {
    return ChauffeurMissionEntity(
      id: id,
      vehicleName: vehicleName,
      pickupCity: pickupCity,
      dropoffCity: dropoffCity,
      rentalDays: rentalDays,
      earningsTnd: earningsTnd,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [
        id,
        vehicleName,
        pickupCity,
        dropoffCity,
        rentalDays,
        earningsTnd,
        status,
      ];
}
