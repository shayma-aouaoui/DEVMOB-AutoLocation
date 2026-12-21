import '../entities/license_entity.dart';

abstract class ProfileRepository {
  Future<LicenseVerificationEntity> verifyDriverLicense();

  Future<LicenseVerificationEntity> submitDriverLicense({
    required String licenseNumber,
    required String issuingCountry,
    required String category,
    required DateTime issueDate,
    required DateTime expiryDate,
  });

  Future<Map<String, dynamic>> exportRgpdData();

  Future<void> eraseRgpdAccount();
}
