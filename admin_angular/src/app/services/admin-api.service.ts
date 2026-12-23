import { Injectable, inject, signal } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { catchError, firstValueFrom, of } from 'rxjs';

import {
  AdminVehicle,
  BookingAnalytics,
  FleetStats,
  GeofenceCheckResult,
  MaintenanceAlert,
} from '../models/admin.models';

@Injectable({ providedIn: 'root' })
export class AdminApiService {
  private readonly http = inject(HttpClient);
  private readonly gatewayUrl = 'http://localhost:8080';

  readonly isDemoMode = signal(false);

  private readonly demoVehicles: AdminVehicle[] = [
    {
      id: 'veh-101',
      brand: 'Tesla',
      model: 'Model 3 Highland',
      modelYear: 2025,
      licensePlate: 'AL-0001-TN',
      category: 'ELECTRIC',
      city: 'Tunis',
      dailyPrice: 115,
      mileageKm: 18400,
      status: 'AVAILABLE',
      chauffeurAvailable: true,
      latitude: 36.8065,
      longitude: 10.1815,
    },
    {
      id: 'veh-102',
      brand: 'Mercedes-Benz',
      model: 'S-Class 580',
      modelYear: 2026,
      licensePlate: 'AL-0002-TN',
      category: 'LUXURY',
      city: 'Tunis',
      dailyPrice: 290,
      mileageKm: 64200,
      status: 'MAINTENANCE',
      chauffeurAvailable: true,
      latitude: 36.8188,
      longitude: 10.1658,
    },
    {
      id: 'veh-103',
      brand: 'BMW',
      model: 'X5 xDrive',
      modelYear: 2025,
      licensePlate: 'AL-0003-TN',
      category: 'SUV',
      city: 'Hammamet',
      dailyPrice: 165,
      mileageKm: 61800,
      status: 'AVAILABLE',
      chauffeurAvailable: true,
      latitude: 36.4,
      longitude: 10.6167,
    },
    {
      id: 'veh-104',
      brand: 'Peugeot',
      model: '208 GT',
      modelYear: 2024,
      licensePlate: 'AL-0004-TN',
      category: 'ECONOMY',
      city: 'Sousse',
      dailyPrice: 45,
      mileageKm: 32500,
      status: 'RENTED',
      chauffeurAvailable: false,
      latitude: 35.8256,
      longitude: 10.6084,
    },
    {
      id: 'veh-105',
      brand: 'Mercedes-Benz',
      model: 'V-Class VIP',
      modelYear: 2025,
      licensePlate: 'AL-0005-TN',
      category: 'VAN',
      city: 'Djerba',
      dailyPrice: 210,
      mileageKm: 42100,
      status: 'AVAILABLE',
      chauffeurAvailable: true,
      latitude: 33.8076,
      longitude: 10.8451,
    },
  ];

  async getFleetStats(): Promise<FleetStats> {
    const res = await firstValueFrom(
      this.http
        .get<FleetStats>(`${this.gatewayUrl}/api/v1/vehicles/stats`)
        .pipe(catchError(() => of(null))),
    );
    if (res) {
      this.isDemoMode.set(false);
      return res;
    }
    this.isDemoMode.set(true);
    return {
      totalVehicles: 1050,
      availableVehicles: 968,
      rentedVehicles: 42,
      maintenanceVehicles: 40,
    };
  }

  async getBookingAnalytics(): Promise<BookingAnalytics> {
    const res = await firstValueFrom(
      this.http
        .get<BookingAnalytics>(`${this.gatewayUrl}/api/v1/analytics/bookings`)
        .pipe(catchError(() => of(null))),
    );
    if (res) return res;
    return {
      totalBookings: 184,
      pendingBookings: 11,
      confirmedBookings: 96,
      activeBookings: 24,
      completedBookings: 45,
      cancelledBookings: 8,
      chauffeurBookings: 68,
      totalConfirmedRevenue: 48650,
      currency: 'TND',
    };
  }

  async getVehicles(): Promise<AdminVehicle[]> {
    const res = await firstValueFrom(
      this.http
        .get<{ content: AdminVehicle[] }>(`${this.gatewayUrl}/api/v1/vehicles?size=30`)
        .pipe(catchError(() => of(null))),
    );
    if (res?.content?.length) return res.content;
    return [...this.demoVehicles];
  }

  async getMaintenanceAlerts(): Promise<MaintenanceAlert[]> {
    const res = await firstValueFrom(
      this.http
        .get<MaintenanceAlert[]>(`${this.gatewayUrl}/api/v1/maintenance/alerts`)
        .pipe(catchError(() => of(null))),
    );
    if (res) return res;
    return this.demoVehicles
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
      }));
  }

  async checkGeofence(
    vehicle: AdminVehicle,
    currentLatitude: number,
    currentLongitude: number,
    allowedRadiusKm = 50,
  ): Promise<GeofenceCheckResult> {
    const res = await firstValueFrom(
      this.http
        .post<GeofenceCheckResult>(
          `${this.gatewayUrl}/api/v1/vehicles/${vehicle.id}/geofence`,
          { currentLatitude, currentLongitude, allowedRadiusKm },
        )
        .pipe(catchError(() => of(null))),
    );
    if (res) return res;

    // Local Haversine calculation for Demo Mode parity
    const distance = this.haversineKm(
      vehicle.latitude,
      vehicle.longitude,
      currentLatitude,
      currentLongitude,
    );
    const rounded = Math.round(distance * 10) / 10;
    const insideZone = rounded <= allowedRadiusKm;
    return {
      vehicleId: vehicle.id,
      hubCity: vehicle.city,
      distanceFromHubKm: rounded,
      allowedRadiusKm,
      insideZone,
      alertMessage: insideZone
        ? `Vehicle is operating within its authorized ${vehicle.city} geofence zone.`
        : `GEOFENCE BREACH: Vehicle is ${rounded} km from ${vehicle.city} hub (limit: ${allowedRadiusKm} km).`,
    };
  }

  private haversineKm(lat1: number, lon1: number, lat2: number, lon2: number): number {
    const toRad = (deg: number) => (deg * Math.PI) / 180;
    const dLat = toRad(lat2 - lat1);
    const dLon = toRad(lon2 - lon1);
    const a =
      Math.sin(dLat / 2) ** 2 +
      Math.cos(toRad(lat1)) * Math.cos(toRad(lat2)) * Math.sin(dLon / 2) ** 2;
    return 6371 * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  }
}
