import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import '../../domain/entities/license_entity.dart';
import '../../domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this._apiClient);

  final ApiClient _apiClient;

  LicenseVerificationEntity _demoLicense = const LicenseVerificationEntity(
    eligible: false,
    reason: 'No driver license on file. Submit your license to rent without a chauffeur.',
  );

  @override
  Future<LicenseVerificationEntity> verifyDriverLicense() async {
    try {
      final res = await _apiClient.dio.get<Map<String, dynamic>>(
        '/api/v1/users/me/license/verify',
      );
      final data = res.data!;
      return LicenseVerificationEntity(
        eligible: data['eligible'] as bool? ?? false,
        status: data['status']?.toString(),
        reason: data['reason']?.toString() ?? '',
        expiryDate: data['expiryDate'] != null
            ? DateTime.tryParse(data['expiryDate'].toString())
            : null,
      );
    } on DioException {
      return _demoLicense;
    }
  }

  @override
  Future<LicenseVerificationEntity> submitDriverLicense({
    required String licenseNumber,
    required String issuingCountry,
    required String category,
    required DateTime issueDate,
    required DateTime expiryDate,
  }) async {
    try {
      await _apiClient.dio.post<Map<String, dynamic>>(
        '/api/v1/users/me/license',
        data: {
          'licenseNumber': licenseNumber.trim().toUpperCase(),
          'issuingCountry': issuingCountry.trim().toUpperCase(),
          'category': category.trim().toUpperCase(),
          'issueDate': _fmt(issueDate),
          'expiryDate': _fmt(expiryDate),
        },
      );
      return verifyDriverLicense();
    } on DioException {
      final isExpired = !expiryDate.isAfter(DateTime.now());
      _demoLicense = LicenseVerificationEntity(
        eligible: !isExpired,
        licenseNumber: licenseNumber.trim().toUpperCase(),
        status: isExpired ? 'EXPIRED' : 'VERIFIED',
        reason: isExpired
            ? 'Driver license is expired'
            : 'Driver license is valid and verified',
        expiryDate: expiryDate,
      );
      return _demoLicense;
    }
  }

  @override
  Future<Map<String, dynamic>> exportRgpdData() async {
    try {
      final res = await _apiClient.dio.get<Map<String, dynamic>>(
        '/api/v1/users/me/export',
      );
      return res.data ?? <String, dynamic>{};
    } on DioException {
      return {
        'exportedAt': DateTime.now().toIso8601String(),
        'regulation': 'GDPR / RGPD Personal Data Export (Demo Mode)',
        'licenseStatus': _demoLicense.status ?? 'NONE',
        'eligibleToDrive': _demoLicense.eligible,
      };
    }
  }

  @override
  Future<void> eraseRgpdAccount() async {
    try {
      await _apiClient.dio.delete<void>('/api/v1/users/me');
    } on DioException {
      // Demo mode fallback
    }
    _demoLicense = const LicenseVerificationEntity(
      eligible: false,
      reason: 'Account erased',
    );
  }

  static String _fmt(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
