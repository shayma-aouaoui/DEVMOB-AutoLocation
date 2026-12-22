package com.autolocation.fleet.service;

import com.autolocation.fleet.domain.model.MaintenanceRecord;
import com.autolocation.fleet.domain.model.MaintenanceStatus;
import com.autolocation.fleet.domain.model.Vehicle;
import com.autolocation.fleet.domain.model.VehicleStatus;
import com.autolocation.fleet.dto.MaintenanceDtos.*;
import com.autolocation.fleet.exception.ApiException;
import com.autolocation.fleet.repository.MaintenanceRepository;
import com.autolocation.fleet.repository.VehicleRepository;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;

@Service
public class MaintenanceGeofenceService {

    private static final int MILEAGE_ALERT_THRESHOLD_KM = 60_000;
    private static final double DEFAULT_GEOFENCE_RADIUS_KM = 50.0;

    private final MaintenanceRepository maintenanceRepository;
    private final VehicleRepository vehicleRepository;

    public MaintenanceGeofenceService(
            MaintenanceRepository maintenanceRepository,
            VehicleRepository vehicleRepository
    ) {
        this.maintenanceRepository = maintenanceRepository;
        this.vehicleRepository = vehicleRepository;
    }

    @CacheEvict(value = {"vehicleSearch", "vehicleById"}, allEntries = true)
    @Transactional
    public MaintenanceResponse scheduleMaintenance(CreateMaintenanceRequest request) {
        Vehicle vehicle = vehicleRepository.findById(request.vehicleId())
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Vehicle not found"));

        MaintenanceRecord record = new MaintenanceRecord();
        record.setVehicleId(vehicle.getId());
        record.setType(request.type());
        record.setScheduledDate(request.scheduledDate());
        record.setCostTnd(request.costTnd());
        record.setNotes(request.notes());
        record.setStatus(MaintenanceStatus.SCHEDULED);

        vehicle.setStatus(VehicleStatus.MAINTENANCE);
        vehicleRepository.save(vehicle);

        return toResponse(maintenanceRepository.save(record));
    }

    @CacheEvict(value = {"vehicleSearch", "vehicleById"}, allEntries = true)
    @Transactional
    public MaintenanceResponse completeMaintenance(UUID recordId) {
        MaintenanceRecord record = maintenanceRepository.findById(recordId)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Maintenance record not found"));

        record.setStatus(MaintenanceStatus.COMPLETED);
        MaintenanceRecord saved = maintenanceRepository.save(record);

        vehicleRepository.findById(record.getVehicleId()).ifPresent(v -> {
            v.setStatus(VehicleStatus.AVAILABLE);
            vehicleRepository.save(v);
        });

        return toResponse(saved);
    }

    @Transactional(readOnly = true)
    public List<MaintenanceResponse> listAllRecords() {
        return maintenanceRepository.findAllByOrderByScheduledDateAsc().stream()
                .map(this::toResponse)
                .toList();
    }

    /**
     * Predictive/threshold maintenance alerts: flags vehicles in MAINTENANCE
     * or exceeding 60,000 km mileage.
     */
    @Transactional(readOnly = true)
    public List<MaintenanceAlertResponse> getMaintenanceAlerts() {
        return vehicleRepository.findAll().stream()
                .filter(v -> v.getStatus() == VehicleStatus.MAINTENANCE
                        || v.getMileageKm() >= MILEAGE_ALERT_THRESHOLD_KM)
                .map(v -> new MaintenanceAlertResponse(
                        v.getId(),
                        v.getBrand() + " " + v.getModel(),
                        v.getLicensePlate(),
                        v.getMileageKm(),
                        v.getStatus(),
                        v.getStatus() == VehicleStatus.MAINTENANCE
                                ? "Vehicle currently in maintenance"
                                : "High mileage (>= " + MILEAGE_ALERT_THRESHOLD_KM + " km) — inspection recommended"
                ))
                .toList();
    }

    /**
     * Geofencing check using Haversine distance from the vehicle's registered city hub.
     */
    @Transactional(readOnly = true)
    public GeofenceCheckResponse checkGeofence(UUID vehicleId, GeofenceCheckRequest request) {
        Vehicle vehicle = vehicleRepository.findById(vehicleId)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Vehicle not found"));

        double allowedRadius = (request.allowedRadiusKm() != null && request.allowedRadiusKm() > 0)
                ? request.allowedRadiusKm()
                : DEFAULT_GEOFENCE_RADIUS_KM;

        double distance = VehicleService.haversineKm(
                vehicle.getLatitude(),
                vehicle.getLongitude(),
                request.currentLatitude(),
                request.currentLongitude()
        );
        double roundedDistance = Math.round(distance * 10.0) / 10.0;
        boolean insideZone = roundedDistance <= allowedRadius;

        String alert = insideZone
                ? "Vehicle is operating within its authorized " + vehicle.getCity() + " geofence zone."
                : "GEOFENCE BREACH: Vehicle is " + roundedDistance + " km from " + vehicle.getCity()
                  + " hub (limit: " + allowedRadius + " km).";

        return new GeofenceCheckResponse(
                vehicle.getId(),
                vehicle.getCity(),
                roundedDistance,
                allowedRadius,
                insideZone,
                alert
        );
    }

    private MaintenanceResponse toResponse(MaintenanceRecord r) {
        return new MaintenanceResponse(
                r.getId(),
                r.getVehicleId(),
                r.getType(),
                r.getScheduledDate(),
                r.getCostTnd(),
                "TND",
                r.getNotes(),
                r.getStatus(),
                r.getCreatedAt()
        );
    }
}
