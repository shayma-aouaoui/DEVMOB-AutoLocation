package com.autolocation.fleet.repository;

import com.autolocation.fleet.domain.model.Vehicle;
import com.autolocation.fleet.domain.model.VehicleStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

import java.util.UUID;

public interface VehicleRepository extends JpaRepository<Vehicle, UUID>, JpaSpecificationExecutor<Vehicle> {
    boolean existsByLicensePlateIgnoreCase(String licensePlate);
    long countByStatus(VehicleStatus status);
}
