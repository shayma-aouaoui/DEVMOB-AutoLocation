import 'package:flutter/material.dart';

import '../../domain/entities/vehicle_entity.dart';
import '../themes/app_theme.dart';

class VehicleCard extends StatelessWidget {
  const VehicleCard({
    super.key,
    required this.vehicle,
    this.onTap,
  });

  final VehicleEntity vehicle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primaryNavy.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _categoryIcon(vehicle.category),
                      color: AppColors.electricCobalt,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          vehicle.displayName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textLightPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${vehicle.modelYear} • ${vehicle.city}'
                          '${vehicle.distanceKm != null ? ' • ${vehicle.distanceKm!.toStringAsFixed(1)} km' : ''}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${vehicle.dailyPrice.toStringAsFixed(0)} TND',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.emeraldAccent,
                        ),
                      ),
                      const Text(
                        '/ day',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _SpecBadge(label: vehicle.category),
                  _SpecBadge(label: vehicle.transmission),
                  _SpecBadge(label: vehicle.fuelType),
                  _SpecBadge(label: '${vehicle.seats} seats'),
                  if (vehicle.chauffeurAvailable)
                    const _SpecBadge(
                      label: 'Chauffeur Ready',
                      accentColor: AppColors.emeraldAccent,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _categoryIcon(String category) {
    return switch (category) {
      'ELECTRIC' => Icons.electric_car,
      'SUV' => Icons.directions_car_filled,
      'LUXURY' => Icons.workspace_premium,
      'VAN' => Icons.airport_shuttle,
      _ => Icons.directions_car,
    };
  }
}

class _SpecBadge extends StatelessWidget {
  const _SpecBadge({required this.label, this.accentColor});

  final String label;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final color = accentColor ?? AppColors.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: accentColor ?? AppColors.textLightPrimary,
        ),
      ),
    );
  }
}
