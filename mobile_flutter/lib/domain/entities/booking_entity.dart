import 'package:equatable/equatable.dart';

class PriceEstimateEntity extends Equatable {
  const PriceEstimateEntity({
    required this.rentalDays,
    required this.baseDailyPrice,
    required this.dynamicMultiplier,
    required this.rentalSubtotal,
    required this.chauffeurFee,
    required this.totalAmount,
    required this.cautionAmount,
    required this.currency,
    required this.pricingNote,
  });

  final int rentalDays;
  final double baseDailyPrice;
  final double dynamicMultiplier;
  final double rentalSubtotal;
  final double chauffeurFee;
  final double totalAmount;
  final double cautionAmount;
  final String currency;
  final String pricingNote;

  @override
  List<Object?> get props => [
        rentalDays,
        baseDailyPrice,
        dynamicMultiplier,
        rentalSubtotal,
        chauffeurFee,
        totalAmount,
        cautionAmount,
        currency,
        pricingNote,
      ];
}

class BookingEntity extends Equatable {
  const BookingEntity({
    required this.id,
    required this.vehicleId,
    required this.vehicleName,
    required this.withChauffeur,
    required this.startDate,
    required this.endDate,
    required this.rentalDays,
    required this.pickupCity,
    required this.dropoffCity,
    required this.totalAmount,
    required this.cautionAmount,
    required this.currency,
    required this.status,
  });

  final String id;
  final String vehicleId;
  final String vehicleName;
  final bool withChauffeur;
  final DateTime startDate;
  final DateTime endDate;
  final int rentalDays;
  final String pickupCity;
  final String dropoffCity;
  final double totalAmount;
  final double cautionAmount;
  final String currency;
  final String status;

  BookingEntity copyWith({String? status}) {
    return BookingEntity(
      id: id,
      vehicleId: vehicleId,
      vehicleName: vehicleName,
      withChauffeur: withChauffeur,
      startDate: startDate,
      endDate: endDate,
      rentalDays: rentalDays,
      pickupCity: pickupCity,
      dropoffCity: dropoffCity,
      totalAmount: totalAmount,
      cautionAmount: cautionAmount,
      currency: currency,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [
        id,
        vehicleId,
        vehicleName,
        withChauffeur,
        startDate,
        endDate,
        rentalDays,
        pickupCity,
        dropoffCity,
        totalAmount,
        cautionAmount,
        currency,
        status,
      ];
}
