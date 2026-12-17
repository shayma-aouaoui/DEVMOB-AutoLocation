package com.autolocation.user.repository;

import com.autolocation.user.domain.model.DriverLicense;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;
import java.util.UUID;

public interface DriverLicenseRepository extends JpaRepository<DriverLicense, UUID> {
    Optional<DriverLicense> findByUserId(UUID userId);
    boolean existsByLicenseNumberIgnoreCase(String licenseNumber);
}
