import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/auth_repository.dart';
import '../blocs/auth/auth_bloc.dart';
import '../blocs/profile/profile_bloc.dart';
import '../themes/app_theme.dart';

class ProfileKycScreen extends StatefulWidget {
  const ProfileKycScreen({super.key, required this.session});

  final AuthSession session;

  @override
  State<ProfileKycScreen> createState() => _ProfileKycScreenState();
}

class _ProfileKycScreenState extends State<ProfileKycScreen> {
  final _licenseController = TextEditingController(text: 'TN-2026-884422');
  final _countryController = TextEditingController(text: 'TN');
  String _category = 'B';

  @override
  void initState() {
    super.initState();
    context.read<ProfileBloc>().add(const ProfileLicenseCheckRequested());
  }

  @override
  void dispose() {
    _licenseController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.session.user;

    return BlocListener<ProfileBloc, ProfileState>(
      listener: (context, state) {
        if (state.accountErased) {
          context.read<AuthBloc>().add(const AuthLogoutRequested());
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Profile, KYC & RGPD')),
        body: BlocBuilder<ProfileBloc, ProfileState>(
          builder: (context, state) {
            final verification = state.licenseVerification;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primaryNavy,
                      child: Text(
                        user.firstName.isNotEmpty
                            ? user.firstName[0].toUpperCase()
                            : 'U',
                        style: const TextStyle(color: AppColors.pureWhite),
                      ),
                    ),
                    title: Text(
                      user.fullName,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${user.email} • ${user.role}',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Driver License KYC (verifierPermis)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                if (verification != null)
                  Container(
                    padding: const EdgeInsets.all(14),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: (verification.eligible
                              ? AppColors.emeraldAccent
                              : AppColors.warningAmber)
                          .withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: verification.eligible
                            ? AppColors.emeraldAccent
                            : AppColors.warningAmber,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          verification.eligible
                              ? Icons.verified_user
                              : Icons.warning_amber_rounded,
                          color: verification.eligible
                              ? AppColors.emeraldAccent
                              : AppColors.warningAmber,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                verification.eligible
                                    ? 'Eligible to Drive (${verification.status ?? 'VERIFIED'})'
                                    : 'Verification Needed',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                verification.reason,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          key: const Key('license_number_field'),
                          controller: _licenseController,
                          decoration: const InputDecoration(
                            labelText: 'Driver License Number',
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _countryController,
                                decoration: const InputDecoration(
                                  labelText: 'Country (e.g. TN, FR)',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _category,
                                decoration: const InputDecoration(
                                  labelText: 'Category',
                                ),
                                items: const [
                                  DropdownMenuItem(value: 'B', child: Text('B (Car)')),
                                  DropdownMenuItem(value: 'D', child: Text('D (Chauffeur)')),
                                ],
                                onChanged: (val) {
                                  if (val != null) setState(() => _category = val);
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        ElevatedButton.icon(
                          key: const Key('verify_license_button'),
                          onPressed: state.loading
                              ? null
                              : () {
                                  final now = DateTime.now();
                                  context.read<ProfileBloc>().add(
                                        ProfileLicenseSubmitted(
                                          licenseNumber: _licenseController.text,
                                          issuingCountry: _countryController.text,
                                          category: _category,
                                          issueDate: DateTime(now.year - 3, now.month, now.day),
                                          expiryDate: DateTime(now.year + 5, now.month, now.day),
                                        ),
                                      );
                                },
                          icon: const Icon(Icons.badge_outlined),
                          label: const Text('Submit & Verify License'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Privacy & RGPD Rights',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  key: const Key('rgpd_export_button'),
                  onPressed: () {
                    context
                        .read<ProfileBloc>()
                        .add(const ProfileRgpdExportRequested());
                  },
                  icon: const Icon(Icons.download_outlined),
                  label: const Text('Export My Personal Data (RGPD Art. 15/20)'),
                ),
                if (state.rgpdExport != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.slateSurface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.slateBorder),
                    ),
                    child: Text(
                      const JsonEncoder.withIndent('  ')
                          .convert(state.rgpdExport),
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        color: AppColors.emeraldAccent,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  key: const Key('rgpd_erase_button'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.dangerCrimson,
                    side: const BorderSide(color: AppColors.dangerCrimson),
                  ),
                  onPressed: () {
                    context
                        .read<ProfileBloc>()
                        .add(const ProfileRgpdEraseRequested());
                  },
                  icon: const Icon(Icons.delete_forever_outlined),
                  label: const Text('Erase My Account (RGPD Art. 17)'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
