import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:autolocation_mobile/data/datasources/demo_catalog.dart';
import 'package:autolocation_mobile/domain/entities/user_entity.dart';
import 'package:autolocation_mobile/domain/repositories/auth_repository.dart';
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

void main() {
  testWidgets('Demo Mode opens Vehicle Search and filters by category', (tester) async {
    await tester.pumpWidget(AutoLocationApp(
      authRepository: _FakeAuthRepository(),
      vehicleRepository: _FakeVehicleRepository(),
    ));

    // Starts on LoginScreen
    expect(find.text('AutoLocation'), findsOneWidget);
    expect(find.byKey(const Key('demo_mode_button')), findsOneWidget);

    // Tap Explore Fleet (Demo Mode)
    await tester.tap(find.byKey(const Key('demo_mode_button')));
    await tester.pumpAndSettle();

    // Lands on VehicleSearchScreen with seeded demo vehicles
    expect(find.text('Find Your Ride'), findsOneWidget);
    expect(find.text('Tesla Model 3 Highland'), findsOneWidget);

    // Filter by LUXURY category
    await tester.tap(find.widgetWithText(ChoiceChip, 'LUXURY'));
    await tester.pumpAndSettle();

    expect(find.text('Mercedes-Benz S-Class 580'), findsOneWidget);
    expect(find.text('Peugeot 208 GT'), findsNothing);
  });
}
