import '../entities/user_entity.dart';

class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
    this.isDemoMode = false,
  });

  final String accessToken;
  final String refreshToken;
  final UserEntity user;
  final bool isDemoMode;
}

abstract class AuthRepository {
  Future<AuthSession> login({
    required String email,
    required String password,
  });

  Future<AuthSession> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String role,
  });

  AuthSession createDemoSession({String role = 'CLIENT'});

  void logout();
}
