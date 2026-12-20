import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import '../../domain/entities/booking_entity.dart';
import '../../domain/repositories/booking_repository.dart';

class BookingRepositoryImpl implements BookingRepository {
  BookingRepositoryImpl(this._apiClient);

  final ApiClient _apiClient;
  final List<BookingEntity> _localBookings = [];

  @override
  Future<PriceEstimateEntity> estimatePrice({
    required double baseDailyPrice,
    required DateTime startDate,
    required DateTime endDate,
    required bool withChauffeur,
  }) async {
    try {
      final response = await _apiClient.dio.post<Map<String, dynamic>>(
        '/api/v1/bookings/estimate',
        data: {
          'baseDailyPrice': baseDailyPrice,
          'startDate': _formatDate(startDate),
          'endDate': _formatDate(endDate),
          'withChauffeur': withChauffeur,
        },
      );
      final data = response.data!;
      return PriceEstimateEntity(
        rentalDays: (data['rentalDays'] as num).toInt(),
        baseDailyPrice: (data['baseDailyPrice'] as num).toDouble(),
        dynamicMultiplier: (data['dynamicMultiplier'] as num).toDouble(),
        rentalSubtotal: (data['rentalSubtotal'] as num).toDouble(),
        chauffeurFee: (data['chauffeurFee'] as num).toDouble(),
        totalAmount: (data['totalAmount'] as num).toDouble(),
        cautionAmount: (data['cautionAmount'] as num).toDouble(),
        currency: data['currency']?.toString() ?? 'EUR',
        pricingNote: data['pricingNote']?.toString() ?? 'Standard daily rate',
      );
    } on DioException {
      return computeLocalEstimate(
        baseDailyPrice: baseDailyPrice,
        startDate: startDate,
        endDate: endDate,
        withChauffeur: withChauffeur,
      );
    }
  }

  @override
  Future<BookingEntity> createBooking({
    required String vehicleId,
    required String vehicleName,
    required double baseDailyPrice,
    required DateTime startDate,
    required DateTime endDate,
    required bool withChauffeur,
    required String pickupCity,
    required String dropoffCity,
  }) async {
    try {
      final response = await _apiClient.dio.post<Map<String, dynamic>>(
        '/api/v1/bookings',
        data: {
          'vehicleId': vehicleId,
          'baseDailyPrice': baseDailyPrice,
          'startDate': _formatDate(startDate),
          'endDate': _formatDate(endDate),
          'withChauffeur': withChauffeur,
          'pickupCity': pickupCity,
          'dropoffCity': dropoffCity,
        },
      );
      final booking = _parseBooking(response.data!, vehicleName: vehicleName);
      _localBookings.insert(0, booking);
      return booking;
    } on DioException {
      final estimate = computeLocalEstimate(
        baseDailyPrice: baseDailyPrice,
        startDate: startDate,
        endDate: endDate,
        withChauffeur: withChauffeur,
      );
      final booking = BookingEntity(
        id: 'bk-${DateTime.now().millisecondsSinceEpoch}',
        vehicleId: vehicleId,
        vehicleName: vehicleName,
        withChauffeur: withChauffeur,
        startDate: startDate,
        endDate: endDate,
        rentalDays: estimate.rentalDays,
        pickupCity: pickupCity,
        dropoffCity: dropoffCity,
        totalAmount: estimate.totalAmount,
        cautionAmount: estimate.cautionAmount,
        currency: estimate.currency,
        status: 'PENDING_PAYMENT',
      );
      _localBookings.insert(0, booking);
      return booking;
    }
  }

  @override
  Future<BookingEntity> confirmBooking(BookingEntity booking) async {
    try {
      await _apiClient.dio.patch<Map<String, dynamic>>(
        '/api/v1/bookings/${booking.id}/confirm',
      );
    } on DioException {
      // Offline demo mode fallback
    }
    final updated = booking.copyWith(status: 'CONFIRMED');
    _replaceLocal(updated);
    return updated;
  }

  @override
  Future<BookingEntity> cancelBooking(BookingEntity booking) async {
    try {
      await _apiClient.dio.patch<Map<String, dynamic>>(
        '/api/v1/bookings/${booking.id}/cancel',
      );
    } on DioException {
      // Offline demo mode fallback
    }
    final updated = booking.copyWith(status: 'CANCELLED');
    _replaceLocal(updated);
    return updated;
  }

  @override
  Future<List<BookingEntity>> getMyBookings() async {
    try {
      final response = await _apiClient.dio.get<List<dynamic>>('/api/v1/bookings/me');
      final list = response.data ?? const [];
      return list
          .map((item) => _parseBooking(Map<String, dynamic>.from(item as Map)))
          .toList();
    } on DioException {
      return List<BookingEntity>.unmodifiable(_localBookings);
    }
  }

  void _replaceLocal(BookingEntity updated) {
    final idx = _localBookings.indexWhere((b) => b.id == updated.id);
    if (idx != -1) {
      _localBookings[idx] = updated;
    } else {
      _localBookings.insert(0, updated);
    }
  }

  BookingEntity _parseBooking(
    Map<String, dynamic> data, {
    String vehicleName = 'Reserved Vehicle',
  }) {
    return BookingEntity(
      id: data['id']?.toString() ?? '',
      vehicleId: data['vehicleId']?.toString() ?? '',
      vehicleName: vehicleName,
      withChauffeur: data['withChauffeur'] as bool? ?? false,
      startDate: DateTime.parse(data['startDate'].toString()),
      endDate: DateTime.parse(data['endDate'].toString()),
      rentalDays: (data['rentalDays'] as num?)?.toInt() ?? 1,
      pickupCity: data['pickupCity']?.toString() ?? 'Tunis',
      dropoffCity: data['dropoffCity']?.toString() ?? 'Tunis',
      totalAmount: (data['totalAmount'] as num?)?.toDouble() ?? 0,
      cautionAmount: (data['cautionAmount'] as num?)?.toDouble() ?? 150,
      currency: data['currency']?.toString() ?? 'EUR',
      status: data['status']?.toString() ?? 'PENDING_PAYMENT',
    );
  }

  /// Mirrors backend DynamicPricingService rules for instant offline/demo parity.
  static PriceEstimateEntity computeLocalEstimate({
    required double baseDailyPrice,
    required DateTime startDate,
    required DateTime endDate,
    required bool withChauffeur,
  }) {
    final days = endDate.difference(startDate).inDays + 1;
    final safeDays = days < 1 ? 1 : days;

    double multiplier = 1.0;
    String note = 'Standard daily rate';
    final isWeekendStart = startDate.weekday == DateTime.friday ||
        startDate.weekday == DateTime.saturday ||
        startDate.weekday == DateTime.sunday;

    if (safeDays >= 14) {
      multiplier = 0.85;
      note = 'Long-stay discount (-15% for 14+ days)';
    } else if (safeDays >= 7) {
      multiplier = 0.90;
      note = 'Weekly discount (-10% for 7+ days)';
    } else if (isWeekendStart) {
      multiplier = 1.15;
      note = 'Weekend peak demand (+15%)';
    }

    final rentalSubtotal =
        double.parse((baseDailyPrice * safeDays * multiplier).toStringAsFixed(2));
    final chauffeurFee = withChauffeur ? 45.0 * safeDays : 0.0;
    final total =
        double.parse((rentalSubtotal + chauffeurFee).toStringAsFixed(2));
    final caution = (total * 0.20) < 150.0
        ? 150.0
        : double.parse((total * 0.20).toStringAsFixed(2));

    return PriceEstimateEntity(
      rentalDays: safeDays,
      baseDailyPrice: baseDailyPrice,
      dynamicMultiplier: multiplier,
      rentalSubtotal: rentalSubtotal,
      chauffeurFee: chauffeurFee,
      totalAmount: total,
      cautionAmount: caution,
      currency: 'EUR',
      pricingNote: note,
    );
  }

  static String _formatDate(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
}
