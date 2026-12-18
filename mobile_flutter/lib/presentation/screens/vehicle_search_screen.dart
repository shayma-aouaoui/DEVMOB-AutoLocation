import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/auth_repository.dart';
import '../blocs/auth/auth_bloc.dart';
import '../blocs/vehicle_search/vehicle_search_bloc.dart';
import '../themes/app_theme.dart';
import '../widgets/vehicle_card.dart';

class VehicleSearchScreen extends StatefulWidget {
  const VehicleSearchScreen({super.key, required this.session});

  final AuthSession session;

  @override
  State<VehicleSearchScreen> createState() => _VehicleSearchScreenState();
}

class _VehicleSearchScreenState extends State<VehicleSearchScreen> {
  static const List<String> _categories = [
    'ALL',
    'ELECTRIC',
    'LUXURY',
    'SUV',
    'ECONOMY',
    'VAN',
  ];

  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<VehicleSearchBloc>().add(const VehicleSearchTriggered());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Find Your Ride'),
            Text(
              'Welcome, ${widget.session.user.firstName} (${widget.session.user.role})',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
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
      body: BlocBuilder<VehicleSearchBloc, VehicleSearchState>(
        builder: (context, state) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  key: const Key('vehicle_search_input'),
                  controller: _searchController,
                  onSubmitted: (value) => context
                      .read<VehicleSearchBloc>()
                      .add(VehicleSearchTriggered(query: value)),
                  decoration: InputDecoration(
                    hintText: 'Search brand, model, or city (e.g. Tesla, Tunis)',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.arrow_forward),
                      onPressed: () => context
                          .read<VehicleSearchBloc>()
                          .add(VehicleSearchTriggered(
                            query: _searchController.text,
                          )),
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final isSelected = (cat == 'ALL' &&
                            state.selectedCategory == null) ||
                        state.selectedCategory == cat;

                    return ChoiceChip(
                      label: Text(cat),
                      selected: isSelected,
                      selectedColor: AppColors.electricCobalt,
                      onSelected: (_) {
                        if (cat == 'ALL') {
                          context.read<VehicleSearchBloc>().add(
                                const VehicleSearchTriggered(clearCategory: true),
                              );
                        } else {
                          context.read<VehicleSearchBloc>().add(
                                VehicleSearchTriggered(category: cat),
                              );
                        }
                      },
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${state.totalElements} vehicles available'
                      '${state.isOfflineFallback ? ' (Demo Catalog)' : ''}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    FilterChip(
                      label: const Text('With Chauffeur'),
                      selected: state.chauffeurOnly,
                      selectedColor:
                          AppColors.emeraldAccent.withValues(alpha: 0.25),
                      checkmarkColor: AppColors.emeraldAccent,
                      onSelected: (selected) => context
                          .read<VehicleSearchBloc>()
                          .add(VehicleSearchTriggered(chauffeurOnly: selected)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _buildResultsList(state),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildResultsList(VehicleSearchState state) {
    if (state.status == VehicleSearchStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.status == VehicleSearchStatus.failure) {
      return Center(
        child: Text(
          state.errorMessage ?? 'Could not load vehicles',
          style: const TextStyle(color: AppColors.dangerCrimson),
        ),
      );
    }
    if (state.vehicles.isEmpty) {
      return const Center(
        child: Text(
          'No vehicles match your filters.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: state.vehicles.length,
      itemBuilder: (context, index) {
        final vehicle = state.vehicles[index];
        return VehicleCard(
          vehicle: vehicle,
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Selected ${vehicle.displayName} (€${vehicle.dailyPrice.toStringAsFixed(0)}/day) — Booking flow coming in Increment 2!',
                ),
              ),
            );
          },
        );
      },
    );
  }
}
