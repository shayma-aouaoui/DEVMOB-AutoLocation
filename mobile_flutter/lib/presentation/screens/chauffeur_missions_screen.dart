import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/chauffeur_mission_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../blocs/auth/auth_bloc.dart';
import '../blocs/chauffeur/chauffeur_bloc.dart';
import '../themes/app_theme.dart';

class ChauffeurMissionsScreen extends StatefulWidget {
  const ChauffeurMissionsScreen({super.key, required this.session});

  final AuthSession session;

  @override
  State<ChauffeurMissionsScreen> createState() => _ChauffeurMissionsScreenState();
}

class _ChauffeurMissionsScreenState extends State<ChauffeurMissionsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ChauffeurBloc>().add(const ChauffeurMissionsRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Chauffeur Missions'),
            Text(
              'Driver: ${widget.session.user.fullName}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.emeraldAccent,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Sign Out',
            icon: const Icon(Icons.logout),
            onPressed: () =>
                context.read<AuthBloc>().add(const AuthLogoutRequested()),
          ),
        ],
      ),
      body: BlocBuilder<ChauffeurBloc, ChauffeurState>(
        builder: (context, state) {
          if (state.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: _KpiTile(
                      label: 'Active / Total',
                      value: '${state.missions.length}',
                      color: AppColors.electricCobalt,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _KpiTile(
                      label: 'Completed',
                      value: '${state.completedCount}',
                      color: AppColors.emeraldAccent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _KpiTile(
                      label: 'Earnings',
                      value: '${state.totalEarningsTnd.toStringAsFixed(0)} TND',
                      color: AppColors.emeraldAccent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              for (final mission in state.missions)
                _MissionCard(mission: mission),
            ],
          );
        },
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MissionCard extends StatelessWidget {
  const _MissionCard({required this.mission});

  final ChauffeurMissionEntity mission;

  String _actionLabel(String status) {
    return switch (status) {
      'AVAILABLE' => 'Accept Mission',
      'ACCEPTED' => 'Start Trip',
      'IN_PROGRESS' => 'Complete Trip',
      _ => 'Completed',
    };
  }

  @override
  Widget build(BuildContext context) {
    final isDone = mission.status == 'COMPLETED';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    mission.vehicleName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '+${mission.earningsTnd.toStringAsFixed(0)} TND',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.emeraldAccent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${mission.pickupCity} → ${mission.dropoffCity} • ${mission.rentalDays} days',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Chip(label: Text(mission.status)),
                ElevatedButton(
                  key: Key('mission_action_${mission.id}'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(140, 40),
                  ),
                  onPressed: isDone
                      ? null
                      : () => context
                          .read<ChauffeurBloc>()
                          .add(ChauffeurMissionAdvanced(mission)),
                  child: Text(_actionLabel(mission.status)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
