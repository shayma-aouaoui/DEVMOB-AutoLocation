export interface FleetStats {
  totalVehicles: number;
  availableVehicles: number;
  rentedVehicles: number;
  maintenanceVehicles: number;
}

export interface BookingAnalytics {
  totalBookings: number;
  pendingBookings: number;
  confirmedBookings: number;
  activeBookings: number;
  completedBookings: number;
  cancelledBookings: number;
  chauffeurBookings: number;
  totalConfirmedRevenue: number;
  currency: string;
}

export interface AdminVehicle {
  id: string;
  brand: string;
  model: string;
  modelYear: number;
  licensePlate: string;
  category: string;
  city: string;
  dailyPrice: number;
  mileageKm: number;
  status: 'AVAILABLE' | 'RENTED' | 'MAINTENANCE';
  chauffeurAvailable: boolean;
  latitude: number;
  longitude: number;
}

export interface MaintenanceAlert {
  vehicleId: string;
  vehicleName: string;
  licensePlate: string;
  mileageKm: number;
  status: string;
  reason: string;
}

export interface GeofenceCheckResult {
  vehicleId: string;
  hubCity: string;
  distanceFromHubKm: number;
  allowedRadiusKm: number;
  insideZone: boolean;
  alertMessage: string;
}
