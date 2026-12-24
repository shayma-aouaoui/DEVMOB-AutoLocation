package com.autolocation.fleet.dto;

import com.autolocation.fleet.domain.model.FuelType;
import com.autolocation.fleet.domain.model.VehicleCategory;

import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;

public final class RecommendationDtos {

    private RecommendationDtos() {}

    public record RecommendedVehicleResponse(
            UUID vehicleId,
            String brand,
            String model,
            int modelYear,
            VehicleCategory category,
            FuelType fuelType,
            int seats,
            BigDecimal dailyPriceTnd,
            String currency,
            String city,
            boolean chauffeurAvailable,
            int matchScore,
            List<String> matchReasons
    ) {}
}
