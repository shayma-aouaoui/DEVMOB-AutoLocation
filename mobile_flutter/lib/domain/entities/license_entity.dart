import 'package:equatable/equatable.dart';

class LicenseVerificationEntity extends Equatable {
  const LicenseVerificationEntity({
    required this.eligible,
    required this.reason,
    this.licenseNumber,
    this.status,
    this.expiryDate,
  });

  final bool eligible;
  final String reason;
  final String? licenseNumber;
  final String? status;
  final DateTime? expiryDate;

  @override
  List<Object?> get props => [eligible, reason, licenseNumber, status, expiryDate];
}
