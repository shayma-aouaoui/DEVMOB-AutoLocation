package com.autolocation.fleet.controller;

import com.autolocation.fleet.domain.model.VehicleCategory;
import com.autolocation.fleet.domain.model.VehicleStatus;
import com.autolocation.fleet.dto.VehicleDtos.*;
import com.autolocation.fleet.exception.ApiException;
import com.autolocation.fleet.service.VehicleService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.util.Set;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/vehicles")
@Tag(name = "Fleet & Vehicles", description = "Geolocated vehicle search, Redis-cached catalog, and fleet management")
public class VehicleController {

    private static final Set<String> MANAGER_ROLES = Set.of("ADMIN", "FLEET_MANAGER");

    private final VehicleService vehicleService;

    public VehicleController(VehicleService vehicleService) {
        this.vehicleService = vehicleService;
    }

    @GetMapping
    @Operation(summary = "Search vehicles with filters, pagination, and optional geolocation radius")
    public ResponseEntity<VehiclePageResponse> searchVehicles(
            @RequestParam(required = false) VehicleCategory category,
            @RequestParam(required = false) String city,
            @RequestParam(required = false) BigDecimal maxPrice,
            @RequestParam(required = false) Boolean chauffeurAvailable,
            @RequestParam(required = false) String query,
            @RequestParam(required = false) VehicleStatus status,
            @RequestParam(required = false) Double lat,
            @RequestParam(required = false) Double lng,
            @RequestParam(required = false) Double radiusKm,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(defaultValue = "dailyPrice") String sortBy,
            @RequestParam(defaultValue = "asc") String sortDir
    ) {
        return ResponseEntity.ok(vehicleService.searchVehicles(
                category, city, maxPrice, chauffeurAvailable, query, status,
                lat, lng, radiusKm, page, size, sortBy, sortDir
        ));
    }

    @GetMapping("/stats")
    @Operation(summary = "Get fleet availability and status counts")
    public ResponseEntity<FleetStatsResponse> getStats() {
        return ResponseEntity.ok(vehicleService.getFleetStats());
    }

    @GetMapping("/{id}")
    @Operation(summary = "Get vehicle details by ID")
    public ResponseEntity<VehicleResponse> getById(@PathVariable UUID id) {
        return ResponseEntity.ok(vehicleService.getVehicleById(id));
    }

    @PostMapping
    @Operation(summary = "Add a new vehicle to the fleet (ADMIN / FLEET_MANAGER)")
    public ResponseEntity<VehicleResponse> createVehicle(
            @RequestHeader(value = "X-User-Role", required = false) String role,
            @Valid @RequestBody CreateVehicleRequest request
    ) {
        requireManagerRole(role);
        return ResponseEntity.status(HttpStatus.CREATED).body(vehicleService.createVehicle(request));
    }

    @PatchMapping("/{id}/status")
    @Operation(summary = "Update vehicle status (AVAILABLE / RENTED / MAINTENANCE)")
    public ResponseEntity<VehicleResponse> updateStatus(
            @RequestHeader(value = "X-User-Role", required = false) String role,
            @PathVariable UUID id,
            @Valid @RequestBody UpdateVehicleStatusRequest request
    ) {
        requireManagerRole(role);
        return ResponseEntity.ok(vehicleService.updateStatus(id, request.status()));
    }

    private void requireManagerRole(String role) {
        if (role == null || !MANAGER_ROLES.contains(role.toUpperCase())) {
            throw new ApiException(HttpStatus.FORBIDDEN, "ADMIN or FLEET_MANAGER role is required");
        }
    }
}
