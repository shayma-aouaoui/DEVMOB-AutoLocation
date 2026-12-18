package com.autolocation.fleet.dto;

import com.autolocation.fleet.domain.model.FuelType;
import com.autolocation.fleet.domain.model.TransmissionType;
import com.autolocation.fleet.domain.model.VehicleCategory;
import com.autolocation.fleet.domain.model.VehicleStatus;
import jakarta.validation.constraints.*;

import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;

public final class VehicleDtos {

    private VehicleDtos() {}

    public record VehicleResponse(
            UUID id,
            String brand,
            String model,
            int modelYear,
            String licensePlate,
            VehicleCategory category,
            TransmissionType transmission,
            FuelType fuelType,
            int seats,
            BigDecimal dailyPrice,
            boolean chauffeurAvailable,
            String city,
            double latitude,
            double longitude,
            int mileageKm,
            VehicleStatus status,
            String imageUrl,
            Double distanceKm
    ) {}

    public record VehiclePageResponse(
            List<VehicleResponse> content,
            long totalElements,
            int totalPages,
            int number,
            int size
    ) {}

    public record CreateVehicleRequest(
            @NotBlank(message = "Brand is required")
            String brand,

            @NotBlank(message = "Model is required")
            String model,

            @Min(value = 2010, message = "Model year must be >= 2010")
            @Max(value = 2030, message = "Model year must be <= 2030")
            int modelYear,

            @NotBlank(message = "License plate is required")
            String licensePlate,

            @NotNull(message = "Category is required")
            VehicleCategory category,

            @NotNull(message = "Transmission is required")
            TransmissionType transmission,

            @NotNull(message = "Fuel type is required")
            FuelType fuelType,

            @Min(value = 2, message = "Seats must be at least 2")
            @Max(value = 15, message = "Seats must be at most 15")
            int seats,

            @NotNull(message = "Daily price is required")
            @DecimalMin(value = "10.0", message = "Daily price must be >= 10.0")
            BigDecimal dailyPrice,

            boolean chauffeurAvailable,

            @NotBlank(message = "City is required")
            String city,

            double latitude,
            double longitude,

            @Min(value = 0, message = "Mileage cannot be negative")
            int mileageKm,

            String imageUrl
    ) {}

    public record UpdateVehicleStatusRequest(
            @NotNull(message = "Vehicle status is required")
            VehicleStatus status
    ) {}

    public record FleetStatsResponse(
            long totalVehicles,
            long availableVehicles,
            long rentedVehicles,
            long maintenanceVehicles
    ) {}
}
