package com.autolocation.fleet.controller;

import com.autolocation.fleet.dto.RecommendationDtos.RecommendedVehicleResponse;
import com.autolocation.fleet.service.RecommendationService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.math.BigDecimal;
import java.util.List;

@RestController
@RequestMapping("/api/v1/vehicles")
@Tag(name = "AI Recommendations", description = "Explainable weighted vehicle recommendations in TND")
public class RecommendationController {

    private final RecommendationService recommendationService;

    public RecommendationController(RecommendationService recommendationService) {
        this.recommendationService = recommendationService;
    }

    @GetMapping("/recommendations")
    @Operation(summary = "Get top AI-ranked vehicle recommendations matching budget, city, eco, and chauffeur preferences")
    public ResponseEntity<List<RecommendedVehicleResponse>> recommend(
            @RequestParam(required = false) String city,
            @RequestParam(required = false) BigDecimal maxBudgetTnd,
            @RequestParam(required = false) Integer minSeats,
            @RequestParam(defaultValue = "false") boolean withChauffeur,
            @RequestParam(defaultValue = "true") boolean preferEco,
            @RequestParam(defaultValue = "5") int limit
    ) {
        return ResponseEntity.ok(
                recommendationService.recommend(city, maxBudgetTnd, minSeats, withChauffeur, preferEco, limit)
        );
    }
}
