import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/booking_entity.dart';
import '../../../domain/entities/payment_entity.dart';
import '../../../domain/entities/vehicle_entity.dart';
import '../../../domain/repositories/booking_repository.dart';
import '../../../domain/repositories/payment_repository.dart';

// --- Events ---
sealed class BookingEvent extends Equatable {
  const BookingEvent();
  @override
  List<Object?> get props => [];
}

final class BookingEstimateRequested extends BookingEvent {
  const BookingEstimateRequested({
    required this.baseDailyPrice,
    required this.startDate,
    required this.endDate,
    required this.withChauffeur,
  });

  final double baseDailyPrice;
  final DateTime startDate;
  final DateTime endDate;
  final bool withChauffeur;

  @override
  List<Object?> get props => [baseDailyPrice, startDate, endDate, withChauffeur];
}

final class BookingCreateRequested extends BookingEvent {
  const BookingCreateRequested({
    required this.vehicle,
    required this.startDate,
    required this.endDate,
    required this.withChauffeur,
    required this.pickupCity,
    required this.dropoffCity,
  });

  final VehicleEntity vehicle;
  final DateTime startDate;
  final DateTime endDate;
  final bool withChauffeur;
  final String pickupCity;
  final String dropoffCity;

  @override
  List<Object?> get props => [
        vehicle,
        startDate,
        endDate,
        withChauffeur,
        pickupCity,
        dropoffCity,
      ];
}

final class BookingCheckoutRequested extends BookingEvent {
  const BookingCheckoutRequested(this.booking);
  final BookingEntity booking;

  @override
  List<Object?> get props => [booking];
}

final class BookingHistoryRequested extends BookingEvent {
  const BookingHistoryRequested();
}

final class BookingCancelRequested extends BookingEvent {
  const BookingCancelRequested(this.booking);
  final BookingEntity booking;

  @override
  List<Object?> get props => [booking];
}

// --- State ---
enum BookingFlowStatus {
  idle,
  estimating,
  estimated,
  creating,
  awaitingPayment,
  paying,
  paid,
  failure,
}

class BookingState extends Equatable {
  const BookingState({
    this.status = BookingFlowStatus.idle,
    this.estimate,
    this.activeBooking,
    this.receipt,
    this.history = const [],
    this.errorMessage,
  });

  final BookingFlowStatus status;
  final PriceEstimateEntity? estimate;
  final BookingEntity? activeBooking;
  final DigitalReceiptEntity? receipt;
  final List<BookingEntity> history;
  final String? errorMessage;

  BookingState copyWith({
    BookingFlowStatus? status,
    PriceEstimateEntity? estimate,
    BookingEntity? activeBooking,
    DigitalReceiptEntity? receipt,
    bool clearReceipt = false,
    List<BookingEntity>? history,
    String? errorMessage,
  }) {
    return BookingState(
      status: status ?? this.status,
      estimate: estimate ?? this.estimate,
      activeBooking: activeBooking ?? this.activeBooking,
      receipt: clearReceipt ? null : (receipt ?? this.receipt),
      history: history ?? this.history,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        estimate,
        activeBooking,
        receipt,
        history,
        errorMessage,
      ];
}

// --- BLoC ---
class BookingBloc extends Bloc<BookingEvent, BookingState> {
  BookingBloc({
    required BookingRepository bookingRepository,
    required PaymentRepository paymentRepository,
  })  : _bookingRepository = bookingRepository,
        _paymentRepository = paymentRepository,
        super(const BookingState()) {
    on<BookingEstimateRequested>(_onEstimate);
    on<BookingCreateRequested>(_onCreate);
    on<BookingCheckoutRequested>(_onCheckout);
    on<BookingHistoryRequested>(_onHistory);
    on<BookingCancelRequested>(_onCancel);
  }

  final BookingRepository _bookingRepository;
  final PaymentRepository _paymentRepository;

  Future<void> _onEstimate(
    BookingEstimateRequested event,
    Emitter<BookingState> emit,
  ) async {
    emit(state.copyWith(status: BookingFlowStatus.estimating));
    try {
      final estimate = await _bookingRepository.estimatePrice(
        baseDailyPrice: event.baseDailyPrice,
        startDate: event.startDate,
        endDate: event.endDate,
        withChauffeur: event.withChauffeur,
      );
      emit(state.copyWith(
        status: BookingFlowStatus.estimated,
        estimate: estimate,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: BookingFlowStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onCreate(
    BookingCreateRequested event,
    Emitter<BookingState> emit,
  ) async {
    emit(state.copyWith(
      status: BookingFlowStatus.creating,
      clearReceipt: true,
    ));
    try {
      final booking = await _bookingRepository.createBooking(
        vehicleId: event.vehicle.id,
        vehicleName: event.vehicle.displayName,
        baseDailyPrice: event.vehicle.dailyPrice,
        startDate: event.startDate,
        endDate: event.endDate,
        withChauffeur: event.withChauffeur,
        pickupCity: event.pickupCity,
        dropoffCity: event.dropoffCity,
      );
      final updatedHistory = await _bookingRepository.getMyBookings();
      emit(state.copyWith(
        status: BookingFlowStatus.awaitingPayment,
        activeBooking: booking,
        history: updatedHistory,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: BookingFlowStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onCheckout(
    BookingCheckoutRequested event,
    Emitter<BookingState> emit,
  ) async {
    emit(state.copyWith(status: BookingFlowStatus.paying));
    try {
      final receipt = await _paymentRepository.payAndConfirm(
        bookingId: event.booking.id,
        rentalAmount: event.booking.totalAmount,
        cautionAmount: event.booking.cautionAmount,
        currency: event.booking.currency,
      );
      final confirmedBooking =
          await _bookingRepository.confirmBooking(event.booking);
      final updatedHistory = await _bookingRepository.getMyBookings();

      emit(state.copyWith(
        status: BookingFlowStatus.paid,
        activeBooking: confirmedBooking,
        receipt: receipt,
        history: updatedHistory,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: BookingFlowStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onHistory(
    BookingHistoryRequested event,
    Emitter<BookingState> emit,
  ) async {
    try {
      final bookings = await _bookingRepository.getMyBookings();
      emit(state.copyWith(history: bookings));
    } catch (e) {
      emit(state.copyWith(
        status: BookingFlowStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onCancel(
    BookingCancelRequested event,
    Emitter<BookingState> emit,
  ) async {
    try {
      await _bookingRepository.cancelBooking(event.booking);
      final updatedHistory = await _bookingRepository.getMyBookings();
      emit(state.copyWith(history: updatedHistory));
    } catch (e) {
      emit(state.copyWith(
        status: BookingFlowStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }
}
