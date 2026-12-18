import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiClient.dio.post<Map<String, dynamic>>(
        '/api/v1/auth/login',
        data: {'email': email.trim(), 'password': password},
      );
      return _parseSession(response.data!);
    } on DioException catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  @override
  Future<AuthSession> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String role,
  }) async {
    try {
      final response = await _apiClient.dio.post<Map<String, dynamic>>(
        '/api/v1/auth/register',
        data: {
          'email': email.trim(),
          'password': password,
          'firstName': firstName.trim(),
          'lastName': lastName.trim(),
          'role': role,
        },
      );
      return _parseSession(response.data!);
    } on DioException catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  @override
  AuthSession createDemoSession({String role = 'CLIENT'}) {
    _apiClient.setAccessToken(null);
    return AuthSession(
      accessToken: 'demo-token',
      refreshToken: 'demo-refresh',
      isDemoMode: true,
      user: UserEntity(
        id: 'demo-user-001',
        email: role == 'CHAUFFEUR'
            ? 'chauffeur@autolocation.demo'
            : 'client@autolocation.demo',
        firstName: role == 'CHAUFFEUR' ? 'Karim' : 'Sheima',
        lastName: 'Demo',
        role: role,
      ),
    );
  }

  @override
  void logout() {
    _apiClient.setAccessToken(null);
  }

  AuthSession _parseSession(Map<String, dynamic> data) {
    final accessToken = data['accessToken']?.toString() ?? '';
    final refreshToken = data['refreshToken']?.toString() ?? '';
    final user = UserModel.fromJson(
      Map<String, dynamic>.from(data['user'] as Map),
    );
    _apiClient.setAccessToken(accessToken);
    return AuthSession(
      accessToken: accessToken,
      refreshToken: refreshToken,
      user: user,
    );
  }

  String _extractErrorMessage(DioException e) {
    final body = e.response?.data;
    if (body is Map && body['message'] != null) {
      return body['message'].toString();
    }
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout) {
      return 'Cannot reach API Gateway. Start backend or use Demo Mode.';
    }
    return 'Authentication failed (${e.response?.statusCode ?? 'network error'})';
  }
}
