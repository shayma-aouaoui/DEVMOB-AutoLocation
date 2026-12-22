package com.autolocation.fleet.controller;

import com.autolocation.fleet.dto.MaintenanceDtos.*;
import com.autolocation.fleet.service.MaintenanceGeofenceService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1")
@Tag(name = "Maintenance & Geofencing", description = "Preventive maintenance scheduling, mileage alerts, and GPS geofencing")
public class MaintenanceController {

    private final MaintenanceGeofenceService service;

    public MaintenanceController(MaintenanceGeofenceService service) {
        this.service = service;
    }

    @GetMapping("/maintenance")
    @Operation(summary = "List all scheduled and completed maintenance records")
    public ResponseEntity<List<MaintenanceResponse>> listAll() {
        return ResponseEntity.ok(service.listAllRecords());
    }

    @PostMapping("/maintenance")
    @Operation(summary = "Schedule vehicle maintenance (automatically marks vehicle MAINTENANCE)")
    public ResponseEntity<MaintenanceResponse> schedule(@Valid @RequestBody CreateMaintenanceRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED).body(service.scheduleMaintenance(request));
    }

    @PatchMapping("/maintenance/{id}/complete")
    @Operation(summary = "Mark maintenance completed and restore vehicle to AVAILABLE")
    public ResponseEntity<MaintenanceResponse> complete(@PathVariable UUID id) {
        return ResponseEntity.ok(service.completeMaintenance(id));
    }

    @GetMapping("/maintenance/alerts")
    @Operation(summary = "List vehicles requiring maintenance (high mileage or currently in service)")
    public ResponseEntity<List<MaintenanceAlertResponse>> alerts() {
        return ResponseEntity.ok(service.getMaintenanceAlerts());
    }

    @PostMapping("/vehicles/{id}/geofence")
    @Operation(summary = "Validate if a vehicle's GPS coordinates are inside its authorized geofence zone")
    public ResponseEntity<GeofenceCheckResponse> checkGeofence(
            @PathVariable UUID id,
            @Valid @RequestBody GeofenceCheckRequest request
    ) {
        return ResponseEntity.ok(service.checkGeofence(id, request));
    }
}
