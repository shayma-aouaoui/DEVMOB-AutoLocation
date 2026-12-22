package com.autolocation.fleet.repository;

import com.autolocation.fleet.domain.model.MaintenanceRecord;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.UUID;

public interface MaintenanceRepository extends JpaRepository<MaintenanceRecord, UUID> {
    List<MaintenanceRecord> findByVehicleIdOrderByScheduledDateDesc(UUID vehicleId);
    List<MaintenanceRecord> findAllByOrderByScheduledDateAsc();
}
