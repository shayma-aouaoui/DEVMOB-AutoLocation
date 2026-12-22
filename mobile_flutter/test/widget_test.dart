import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:autolocation_mobile/data/datasources/demo_catalog.dart';
import 'package:autolocation_mobile/data/repositories/booking_repository_impl.dart';
import 'package:autolocation_mobile/domain/entities/booking_entity.dart';
import 'package:autolocation_mobile/domain/entities/chauffeur_mission_entity.dart';
import 'package:autolocation_mobile/domain/entities/license_entity.dart';
import 'package:autolocation_mobile/domain/entities/notification_entity.dart';
import 'package:autolocation_mobile/domain/entities/payment_entity.dart';
import 'package:autolocation_mobile/domain/entities/user_entity.dart';
import 'package:autolocation_mobile/domain/repositories/auth_repository.dart';
import 'package:autolocation_mobile/domain/repositories/booking_repository.dart';
import 'package:autolocation_mobile/domain/repositories/chauffeur_repository.dart';
import 'package:autolocation_mobile/domain/repositories/notification_repository.dart';
import 'package:autolocation_mobile/domain/repositories/payment_repository.dart';
import 'package:autolocation_mobile/domain/repositories/profile_repository.dart';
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
        email: role == 'CHAUFFEUR'
            ? 'chauffeur@autolocation.test'
            : 'client@autolocation.test',
        firstName: role == 'CHAUFFEUR' ? 'Karim' : 'Sheima',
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
    final updated = booking.copyWith(status: 'CONFIRMED');
    _items[0] = updated;
    return updated;
  }

  @override
  Future<BookingEntity> cancelBooking(BookingEntity booking) async {
    final updated = booking.copyWith(status: 'CANCELLED');
    _items[0] = updated;
    return updated;
  }

  @override
  Future<List<BookingEntity>> getMyBookings() async => List.of(_items);
}

class _FakePaymentRepository implements PaymentRepository {
  @override
  Future<DigitalReceiptEntity> payAndConfirm({
    required String bookingId,
    required double rentalAmount,
    required double cautionAmount,
    String currency = 'TND',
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
      issuedAt: DateTime(2026, 12, 22),
    );
  }
}

class _FakeNotificationRepository implements NotificationRepository {
  final List<NotificationEntity> _items = [
    NotificationEntity(
      id: 'n-1',
      title: 'Booking Alert',
      message: 'Welcome to AutoLocation.',
      channel: 'IN_APP',
      read: false,
      createdAt: DateTime(2026, 12, 22),
    ),
  ];

  @override
  Future<List<NotificationEntity>> getMyNotifications() async => List.of(_items);

  @override
  Future<NotificationEntity> markAsRead(NotificationEntity notification) async {
    final updated = notification.copyWith(read: true);
    _items[0] = updated;
    return updated;
  }
}

class _FakeProfileRepository implements ProfileRepository {
  LicenseVerificationEntity _status = const LicenseVerificationEntity(
    eligible: false,
    reason: 'No driver license on file',
  );

  @override
  Future<LicenseVerificationEntity> verifyDriverLicense() async => _status;

  @override
  Future<LicenseVerificationEntity> submitDriverLicense({
    required String licenseNumber,
    required String issuingCountry,
    required String category,
    required DateTime issueDate,
    required DateTime expiryDate,
  }) async {
    _status = LicenseVerificationEntity(
      eligible: true,
      licenseNumber: licenseNumber,
      status: 'VERIFIED',
      reason: 'Driver license is valid and verified',
      expiryDate: expiryDate,
    );
    return _status;
  }

  @override
  Future<Map<String, dynamic>> exportRgpdData() async => {
        'regulation': 'GDPR / RGPD Personal Data Export',
        'eligibleToDrive': _status.eligible,
      };

  @override
  Future<void> eraseRgpdAccount() async {}
}

class _FakeChauffeurRepository implements ChauffeurRepository {
  final List<ChauffeurMissionEntity> _missions = [
    const ChauffeurMissionEntity(
      id: 'mis-1',
      vehicleName: 'Mercedes-Benz S-Class 580',
      pickupCity: 'Tunis Carthage Airport',
      dropoffCity: 'Hammamet Yasmine',
      rentalDays: 4,
      earningsTnd: 180.0,
      status: 'AVAILABLE',
    ),
  ];

  @override
  Future<List<ChauffeurMissionEntity>> getMissions() async => List.of(_missions);

  @override
  Future<ChauffeurMissionEntity> advanceMissionStatus(
    ChauffeurMissionEntity mission,
  ) async {
    final next = switch (mission.status) {
      'AVAILABLE' => 'ACCEPTED',
      'ACCEPTED' => 'IN_PROGRESS',
      _ => 'COMPLETED',
    };
    final updated = mission.copyWith(status: next);
    _missions[0] = updated;
    return updated;
  }
}

AutoLocationApp _buildApp() => AutoLocationApp(
      authRepository: _FakeAuthRepository(),
      vehicleRepository: _FakeVehicleRepository(),
      bookingRepository: _FakeBookingRepository(),
      paymentRepository: _FakePaymentRepository(),
      notificationRepository: _FakeNotificationRepository(),
      profileRepository: _FakeProfileRepository(),
      chauffeurRepository: _FakeChauffeurRepository(),
    );

void main() {
  testWidgets(
      'Client Mode 7-screen flow with TND prices: Auth -> Search -> Detail -> Stripe -> Bookings -> Alerts -> Profile KYC',
      (tester) async {
    await tester.pumpWidget(_buildApp());

    await tester.tap(find.byKey(const Key('demo_mode_button')));
    await tester.pumpAndSettle();

    // Prices display in TND
    expect(find.textContaining('TND'), findsWidgets);

    await tester.tap(find.widgetWithText(ChoiceChip, 'LUXURY'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mercedes-Benz S-Class 580'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const Key('reserve_and_pay_button')),
      200,
    );
    await tester.tap(find.byKey(const Key('reserve_and_pay_button')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('confirm_stripe_payment_button')));
    await tester.pumpAndSettle();
    expect(find.text('Digital Receipt REC-2026-TEST01'), findsOneWidget);

    await tester.tap(find.byKey(const Key('back_to_fleet_button')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bookings'));
    await tester.pumpAndSettle();
    expect(find.text('CONFIRMED'), findsOneWidget);

    await tester.tap(find.text('Alerts'));
    await tester.pumpAndSettle();
    expect(find.text('Booking Alert'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('verify_license_button')));
    await tester.pumpAndSettle();
    expect(find.text('Eligible to Drive (VERIFIED)'), findsOneWidget);
  });

  testWidgets('Chauffeur Mode dual-role flow: Accept -> Start -> Complete mission in TND',
      (tester) async {
    await tester.pumpWidget(_buildApp());

    await tester.tap(find.byKey(const Key('demo_chauffeur_button')));
    await tester.pumpAndSettle();

    expect(find.text('Chauffeur Missions'), findsOneWidget);
    expect(find.text('+180 TND'), findsOneWidget);

    // AVAILABLE -> ACCEPTED -> IN_PROGRESS -> COMPLETED
    await tester.tap(find.byKey(const Key('mission_action_mis-1')));
    await tester.pumpAndSettle();
    expect(find.text('Start Trip'), findsOneWidget);

    await tester.tap(find.byKey(const Key('mission_action_mis-1')));
    await tester.pumpAndSettle();
    expect(find.text('Complete Trip'), findsOneWidget);

    await tester.tap(find.byKey(const Key('mission_action_mis-1')));
    await tester.pumpAndSettle();
    expect(find.text('Completed'), findsWidgets);
  });
}
