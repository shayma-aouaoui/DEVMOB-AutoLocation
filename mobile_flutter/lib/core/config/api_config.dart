/// Central API Gateway endpoint configuration.
/// Override at build time with:
/// `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080`
class ApiConfig {
  ApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080',
  );

  static const Duration connectTimeout = Duration(seconds: 6);
  static const Duration receiveTimeout = Duration(seconds: 8);
}
