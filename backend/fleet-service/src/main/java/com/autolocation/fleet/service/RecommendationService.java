package com.autolocation.fleet.service;

import com.autolocation.fleet.domain.model.FuelType;
import com.autolocation.fleet.domain.model.Vehicle;
import com.autolocation.fleet.domain.model.VehicleStatus;
import com.autolocation.fleet.dto.RecommendationDtos.RecommendedVehicleResponse;
import com.autolocation.fleet.repository.VehicleRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;

/**
 * Explainable weighted AI scoring engine (0-100) that ranks available vehicles
 * based on user budget (TND), city, eco preference, chauffeur option, and vehicle freshness.
 */
@Service
public class RecommendationService {

    private final VehicleRepository vehicleRepository;

    public RecommendationService(VehicleRepository vehicleRepository) {
        this.vehicleRepository = vehicleRepository;
    }

    @Transactional(readOnly = true)
    public List<RecommendedVehicleResponse> recommend(
            String city,
            BigDecimal maxBudgetTnd,
            Integer minSeats,
            boolean withChauffeur,
            boolean preferEco,
            int limit
    ) {
        int safeLimit = Math.min(Math.max(limit, 1), 20);
        int seatsNeeded = minSeats != null ? minSeats : 4;

        return vehicleRepository.findAll().stream()
                .filter(v -> v.getStatus() == VehicleStatus.AVAILABLE)
                .filter(v -> v.getSeats() >= seatsNeeded)
                .map(v -> scoreVehicle(v, city, maxBudgetTnd, withChauffeur, preferEco))
                .sorted(Comparator.comparingInt(RecommendedVehicleResponse::matchScore).reversed())
                .limit(safeLimit)
                .toList();
    }

    private RecommendedVehicleResponse scoreVehicle(
            Vehicle v,
            String city,
            BigDecimal maxBudgetTnd,
            boolean withChauffeur,
            boolean preferEco
    ) {
        int score = 20; // Base score for available + seat capacity fit
        List<String> reasons = new ArrayList<>();

        // 1. Budget fit (up to +30 pts)
        if (maxBudgetTnd != null) {
            if (v.getDailyPrice().compareTo(maxBudgetTnd) <= 0) {
                score += 30;
                reasons.add("Within " + maxBudgetTnd + " TND/day budget");
            } else {
                score += 5;
            }
        } else {
            score += 15;
        }

        // 2. City proximity match (up to +25 pts)
        if (city != null && !city.isBlank() && v.getCity().equalsIgnoreCase(city.trim())) {
            score += 25;
            reasons.add("Available locally in " + v.getCity());
        }

        // 3. Eco preference (up to +15 pts)
        boolean isEco = v.getFuelType() == FuelType.ELECTRIC || v.getFuelType() == FuelType.HYBRID;
        if (preferEco && isEco) {
            score += 15;
            reasons.add("Eco-friendly " + v.getFuelType().name());
        } else if (isEco) {
            score += 5;
        }

        // 4. Chauffeur readiness (up to +15 pts)
        if (withChauffeur && v.isChauffeurAvailable()) {
            score += 15;
            reasons.add("Chauffeur-ready vehicle");
        } else if (!withChauffeur) {
            score += 5;
        }

        // 5. Fleet freshness & low mileage (up to +10 pts)
        if (v.getModelYear() >= 2025 && v.getMileageKm() < 30_000) {
            score += 10;
            reasons.add("Recent " + v.getModelYear() + " model with low mileage");
        }

        int cappedScore = Math.min(score, 100);
        if (reasons.isEmpty()) {
            reasons.add("Available and meets seating requirements");
        }

        return new RecommendedVehicleResponse(
                v.getId(),
                v.getBrand(),
                v.getModel(),
                v.getModelYear(),
                v.getCategory(),
                v.getFuelType(),
                v.getSeats(),
                v.getDailyPrice(),
                "TND",
                v.getCity(),
                v.isChauffeurAvailable(),
                cappedScore,
                reasons
        );
    }
}
