package com.autolocation.fleet.dto;

import com.autolocation.fleet.domain.model.MaintenanceStatus;
import com.autolocation.fleet.domain.model.MaintenanceType;
import com.autolocation.fleet.domain.model.VehicleStatus;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotNull;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

public final class MaintenanceDtos {

    private MaintenanceDtos() {}

    public record CreateMaintenanceRequest(
            @NotNull(message = "Vehicle ID is required")
            UUID vehicleId,

            @NotNull(message = "Maintenance type is required")
            MaintenanceType type,

            @NotNull(message = "Scheduled date is required")
            LocalDate scheduledDate,

            @NotNull(message = "Cost in TND is required")
            @DecimalMin(value = "0.0", message = "Cost cannot be negative")
            BigDecimal costTnd,

            String notes
    ) {}

    public record MaintenanceResponse(
            UUID id,
            UUID vehicleId,
            MaintenanceType type,
            LocalDate scheduledDate,
            BigDecimal costTnd,
            String currency,
            String notes,
            MaintenanceStatus status,
            Instant createdAt
    ) {}

    public record MaintenanceAlertResponse(
            UUID vehicleId,
            String vehicleName,
            String licensePlate,
            int mileageKm,
            VehicleStatus status,
            String reason
    ) {}

    public record GeofenceCheckRequest(
            double currentLatitude,
            double currentLongitude,
            Double allowedRadiusKm
    ) {}

    public record GeofenceCheckResponse(
            UUID vehicleId,
            String hubCity,
            double distanceFromHubKm,
            double allowedRadiusKm,
            boolean insideZone,
            String alertMessage
    ) {}
}
