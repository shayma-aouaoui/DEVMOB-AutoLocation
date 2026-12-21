import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/license_entity.dart';
import '../../../domain/repositories/profile_repository.dart';

// --- Events ---
sealed class ProfileEvent extends Equatable {
  const ProfileEvent();
  @override
  List<Object?> get props => [];
}

final class ProfileLicenseCheckRequested extends ProfileEvent {
  const ProfileLicenseCheckRequested();
}

final class ProfileLicenseSubmitted extends ProfileEvent {
  const ProfileLicenseSubmitted({
    required this.licenseNumber,
    required this.issuingCountry,
    required this.category,
    required this.issueDate,
    required this.expiryDate,
  });

  final String licenseNumber;
  final String issuingCountry;
  final String category;
  final DateTime issueDate;
  final DateTime expiryDate;

  @override
  List<Object?> get props => [
        licenseNumber,
        issuingCountry,
        category,
        issueDate,
        expiryDate,
      ];
}

final class ProfileRgpdExportRequested extends ProfileEvent {
  const ProfileRgpdExportRequested();
}

final class ProfileRgpdEraseRequested extends ProfileEvent {
  const ProfileRgpdEraseRequested();
}

// --- State ---
class ProfileState extends Equatable {
  const ProfileState({
    this.loading = false,
    this.licenseVerification,
    this.rgpdExport,
    this.accountErased = false,
  });

  final bool loading;
  final LicenseVerificationEntity? licenseVerification;
  final Map<String, dynamic>? rgpdExport;
  final bool accountErased;

  ProfileState copyWith({
    bool? loading,
    LicenseVerificationEntity? licenseVerification,
    Map<String, dynamic>? rgpdExport,
    bool? accountErased,
  }) {
    return ProfileState(
      loading: loading ?? this.loading,
      licenseVerification: licenseVerification ?? this.licenseVerification,
      rgpdExport: rgpdExport ?? this.rgpdExport,
      accountErased: accountErased ?? this.accountErased,
    );
  }

  @override
  List<Object?> get props => [
        loading,
        licenseVerification,
        rgpdExport,
        accountErased,
      ];
}

// --- BLoC ---
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc(this._repository) : super(const ProfileState()) {
    on<ProfileLicenseCheckRequested>(_onVerify);
    on<ProfileLicenseSubmitted>(_onSubmitLicense);
    on<ProfileRgpdExportRequested>(_onExport);
    on<ProfileRgpdEraseRequested>(_onErase);
  }

  final ProfileRepository _repository;

  Future<void> _onVerify(
    ProfileLicenseCheckRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(loading: true));
    final result = await _repository.verifyDriverLicense();
    emit(state.copyWith(loading: false, licenseVerification: result));
  }

  Future<void> _onSubmitLicense(
    ProfileLicenseSubmitted event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(loading: true));
    final result = await _repository.submitDriverLicense(
      licenseNumber: event.licenseNumber,
      issuingCountry: event.issuingCountry,
      category: event.category,
      issueDate: event.issueDate,
      expiryDate: event.expiryDate,
    );
    emit(state.copyWith(loading: false, licenseVerification: result));
  }

  Future<void> _onExport(
    ProfileRgpdExportRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(loading: true));
    final data = await _repository.exportRgpdData();
    emit(state.copyWith(loading: false, rgpdExport: data));
  }

  Future<void> _onErase(
    ProfileRgpdEraseRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(loading: true));
    await _repository.eraseRgpdAccount();
    emit(state.copyWith(loading: false, accountErased: true));
  }
}
