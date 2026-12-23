import { CommonModule } from '@angular/common';
import { Component, OnInit, computed, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';

import {
  AdminVehicle,
  BookingAnalytics,
  FleetStats,
  GeofenceCheckResult,
  MaintenanceAlert,
} from './models/admin.models';
import { AdminApiService } from './services/admin-api.service';

type AdminTab = 'overview' | 'fleet' | 'maintenance' | 'geofence';

@Component({
  selector: 'app-root',
  standalone: true,
  imports: [CommonModule, FormsModule],
  templateUrl: './app.component.html',
  styleUrl: './app.component.scss',
})
export class AppComponent implements OnInit {
  private readonly api = inject(AdminApiService);

  readonly activeTab = signal<AdminTab>('overview');
  readonly isDemoMode = this.api.isDemoMode;

  readonly fleetStats = signal<FleetStats | null>(null);
  readonly analytics = signal<BookingAnalytics | null>(null);
  readonly vehicles = signal<AdminVehicle[]>([]);
  readonly alerts = signal<MaintenanceAlert[]>([]);
  readonly searchQuery = signal('');

  // Geofence interactive state
  selectedVehicleId = 'veh-101';
  testLat = 36.81;
  testLng = 10.18;
  allowedRadiusKm = 50;
  readonly geofenceResult = signal<GeofenceCheckResult | null>(null);

  readonly filteredVehicles = computed(() => {
    const q = this.searchQuery().trim().toLowerCase();
    if (!q) return this.vehicles();
    return this.vehicles().filter(
      (v) =>
        v.brand.toLowerCase().includes(q) ||
        v.model.toLowerCase().includes(q) ||
        v.city.toLowerCase().includes(q) ||
        v.licensePlate.toLowerCase().includes(q),
    );
  });

  readonly availabilityPercent = computed(() => {
    const s = this.fleetStats();
    if (!s || s.totalVehicles === 0) return 0;
    return Math.round((s.availableVehicles / s.totalVehicles) * 100);
  });

  async ngOnInit(): Promise<void> {
    const [stats, analytics, vehicles, alerts] = await Promise.all([
      this.api.getFleetStats(),
      this.api.getBookingAnalytics(),
      this.api.getVehicles(),
      this.api.getMaintenanceAlerts(),
    ]);
    this.fleetStats.set(stats);
    this.analytics.set(analytics);
    this.vehicles.set(vehicles);
    this.alerts.set(alerts);
    if (vehicles.length > 0) {
      this.selectedVehicleId = vehicles[0].id;
    }
  }

  toggleVehicleMaintenance(vehicle: AdminVehicle): void {
    const nextStatus = vehicle.status === 'MAINTENANCE' ? 'AVAILABLE' : 'MAINTENANCE';
    this.vehicles.update((list) =>
      list.map((v) => (v.id === vehicle.id ? { ...v, status: nextStatus } : v)),
    );
    this.alerts.set(
      this.vehicles()
        .filter((v) => v.status === 'MAINTENANCE' || v.mileageKm >= 60000)
        .map((v) => ({
          vehicleId: v.id,
          vehicleName: `${v.brand} ${v.model}`,
          licensePlate: v.licensePlate,
          mileageKm: v.mileageKm,
          status: v.status,
          reason:
            v.status === 'MAINTENANCE'
              ? 'Vehicle currently in maintenance'
              : 'High mileage (>= 60,000 km) — inspection recommended',
        })),
    );
  }

  applyGeoPreset(lat: number, lng: number): void {
    this.testLat = lat;
    this.testLng = lng;
    this.runGeofenceCheck();
  }

  async runGeofenceCheck(): Promise<void> {
    const vehicle = this.vehicles().find((v) => v.id === this.selectedVehicleId);
    if (!vehicle) return;
    const result = await this.api.checkGeofence(
      vehicle,
      Number(this.testLat),
      Number(this.testLng),
      Number(this.allowedRadiusKm),
    );
    this.geofenceResult.set(result);
  }
}
