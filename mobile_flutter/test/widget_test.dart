import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:autolocation_mobile/data/datasources/demo_catalog.dart';
import 'package:autolocation_mobile/data/repositories/booking_repository_impl.dart';
import 'package:autolocation_mobile/domain/entities/booking_entity.dart';
import 'package:autolocation_mobile/domain/entities/payment_entity.dart';
import 'package:autolocation_mobile/domain/entities/user_entity.dart';
import 'package:autolocation_mobile/domain/repositories/auth_repository.dart';
import 'package:autolocation_mobile/domain/repositories/booking_repository.dart';
import 'package:autolocation_mobile/domain/repositories/payment_repository.dart';
import 'package:autolocation_mobile/domain/repositories/vehicle_repository.dart';
import 'package:autolocation_mobile/main.dart';

class _FakeAuthRepository implements AuthRepository {
  @override
  AuthSession createDemoSession({String role = 'CLIENT'}) {
    return AuthSession(
      accessToken: 'test-token',
      refreshToken: 'test-refresh',
      isDemoMode: true,
      user: UserEntity(
        id: 'u-1',
        email: 'client@autolocation.test',
        firstName: 'Sheima',
        lastName: 'Dev',
        role: role,
      ),
    );
  }

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async =>
      createDemoSession();

  @override
  Future<AuthSession> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String role,
  }) async =>
      createDemoSession(role: role);

  @override
  void logout() {}
}

class _FakeVehicleRepository implements VehicleRepository {
  @override
  Future<VehicleSearchResult> searchVehicles(VehicleSearchFilter filter) async {
    return DemoCatalog.filter(filter);
  }
}

class _FakeBookingRepository implements BookingRepository {
  final List<BookingEntity> _items = [];

  @override
  Future<PriceEstimateEntity> estimatePrice({
    required double baseDailyPrice,
    required DateTime startDate,
    required DateTime endDate,
    required bool withChauffeur,
  }) async {
    return BookingRepositoryImpl.computeLocalEstimate(
      baseDailyPrice: baseDailyPrice,
      startDate: startDate,
      endDate: endDate,
      withChauffeur: withChauffeur,
    );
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
    final est = BookingRepositoryImpl.computeLocalEstimate(
      baseDailyPrice: baseDailyPrice,
      startDate: startDate,
      endDate: endDate,
      withChauffeur: withChauffeur,
    );
    final booking = BookingEntity(
      id: 'bk-test-1',
      vehicleId: vehicleId,
      vehicleName: vehicleName,
      withChauffeur: withChauffeur,
      startDate: startDate,
      endDate: endDate,
      rentalDays: est.rentalDays,
      pickupCity: pickupCity,
      dropoffCity: dropoffCity,
      totalAmount: est.totalAmount,
      cautionAmount: est.cautionAmount,
      currency: est.currency,
      status: 'PENDING_PAYMENT',
    );
    _items.insert(0, booking);
    return booking;
  }

  @override
  Future<BookingEntity> confirmBooking(BookingEntity booking) async {
    return booking.copyWith(status: 'CONFIRMED');
  }

  @override
  Future<BookingEntity> cancelBooking(BookingEntity booking) async {
    return booking.copyWith(status: 'CANCELLED');
  }

  @override
  Future<List<BookingEntity>> getMyBookings() async => _items;
}

class _FakePaymentRepository implements PaymentRepository {
  @override
  Future<DigitalReceiptEntity> payAndConfirm({
    required String bookingId,
    required double rentalAmount,
    required double cautionAmount,
    String currency = 'EUR',
  }) async {
    return DigitalReceiptEntity(
      receiptNumber: 'REC-2026-TEST01',
      paymentId: 'pay-test-1',
      bookingId: bookingId,
      rentalAmount: rentalAmount,
      cautionHoldAmount: cautionAmount,
      totalAuthorized: rentalAmount + cautionAmount,
      currency: currency,
      stripePaymentIntentId: 'pi_test_123456',
      status: 'SUCCEEDED',
      issuedAt: DateTime(2026, 12, 20),
    );
  }
}

void main() {
  testWidgets('Full vertical flow: Demo Login -> Search -> Vehicle Detail -> Stripe Receipt',
      (tester) async {
    await tester.pumpWidget(AutoLocationApp(
      authRepository: _FakeAuthRepository(),
      vehicleRepository: _FakeVehicleRepository(),
      bookingRepository: _FakeBookingRepository(),
      paymentRepository: _FakePaymentRepository(),
    ));

    // 1. Login in Demo Mode
    expect(find.text('AutoLocation'), findsOneWidget);
    await tester.tap(find.byKey(const Key('demo_mode_button')));
    await tester.pumpAndSettle();

    // 2. Filter by LUXURY and open Mercedes-Benz S-Class 580
    await tester.tap(find.widgetWithText(ChoiceChip, 'LUXURY'));
    await tester.pumpAndSettle();
    expect(find.text('Mercedes-Benz S-Class 580'), findsOneWidget);
    expect(find.text('Peugeot 208 GT'), findsNothing);

    await tester.tap(find.text('Mercedes-Benz S-Class 580'));
    await tester.pumpAndSettle();

    // 3. Vehicle Detail & Dynamic Price Breakdown
    expect(find.text('Dynamic Price Breakdown'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('reserve_and_pay_button')),
      200,
    );
    await tester.tap(find.byKey(const Key('reserve_and_pay_button')));
    await tester.pumpAndSettle();

    // 4. Stripe Checkout -> Confirm Payment -> Digital Receipt
    expect(find.text('Stripe Checkout'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirm_stripe_payment_button')));
    await tester.pumpAndSettle();

    expect(find.text('Booking Confirmed!'), findsOneWidget);
    expect(find.text('Digital Receipt REC-2026-TEST01'), findsOneWidget);
  });
}
