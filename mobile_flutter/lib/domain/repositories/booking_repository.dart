import '../entities/booking_entity.dart';

abstract class BookingRepository {
  Future<PriceEstimateEntity> estimatePrice({
    required double baseDailyPrice,
    required DateTime startDate,
    required DateTime endDate,
    required bool withChauffeur,
  });

  Future<BookingEntity> createBooking({
    required String vehicleId,
    required String vehicleName,
    required double baseDailyPrice,
    required DateTime startDate,
    required DateTime endDate,
    required bool withChauffeur,
    required String pickupCity,
    required String dropoffCity,
  });

  Future<BookingEntity> confirmBooking(BookingEntity booking);

  Future<BookingEntity> cancelBooking(BookingEntity booking);

  Future<List<BookingEntity>> getMyBookings();
}
