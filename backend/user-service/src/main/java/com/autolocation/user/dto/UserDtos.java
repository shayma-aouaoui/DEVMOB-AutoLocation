package com.autolocation.user.dto;

import com.autolocation.user.domain.model.LicenseStatus;
import com.autolocation.user.domain.model.Role;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

public final class UserDtos {

    private UserDtos() {}

    public record UserProfileResponse(
            UUID id,
            String email,
            String firstName,
            String lastName,
            String phone,
            Role role,
            boolean active,
            Instant createdAt,
            DriverLicenseResponse driverLicense
    ) {}

    public record DriverLicenseRequest(
            @NotBlank(message = "License number is required")
            @Size(min = 5, max = 50, message = "License number must be between 5 and 50 characters")
            String licenseNumber,

            @NotBlank(message = "Issuing country is required")
            String issuingCountry,

            @NotBlank(message = "License category is required (e.g. B, D)")
            String category,

            @NotNull(message = "Issue date is required")
            LocalDate issueDate,

            @NotNull(message = "Expiry date is required")
            LocalDate expiryDate
    ) {}

    public record DriverLicenseResponse(
            UUID id,
            String licenseNumber,
            String issuingCountry,
            String category,
            LocalDate issueDate,
            LocalDate expiryDate,
            LicenseStatus status,
            Instant verifiedAt
    ) {}

    public record LicenseVerificationResponse(
            UUID userId,
            boolean eligible,
            LicenseStatus status,
            String reason,
            LocalDate expiryDate
    ) {}

    public record UpdateLicenseStatusRequest(
            @NotNull(message = "License status is required")
            LicenseStatus status
    ) {}

    public record RgpdExportResponse(
            Instant exportedAt,
            String regulation,
            UserProfileResponse profile
    ) {}
}
