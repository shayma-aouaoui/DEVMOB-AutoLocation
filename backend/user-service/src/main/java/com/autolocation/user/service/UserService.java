package com.autolocation.user.service;

import com.autolocation.user.domain.model.DriverLicense;
import com.autolocation.user.domain.model.LicenseStatus;
import com.autolocation.user.domain.model.User;
import com.autolocation.user.dto.UserDtos.*;
import com.autolocation.user.exception.ApiException;
import com.autolocation.user.repository.DriverLicenseRepository;
import com.autolocation.user.repository.UserRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

@Service
public class UserService {

    private final UserRepository userRepository;
    private final DriverLicenseRepository driverLicenseRepository;

    public UserService(UserRepository userRepository, DriverLicenseRepository driverLicenseRepository) {
        this.userRepository = userRepository;
        this.driverLicenseRepository = driverLicenseRepository;
    }

    @Transactional(readOnly = true)
    public UserProfileResponse getProfile(UUID userId) {
        return toProfileResponse(findActiveUser(userId));
    }

    @Transactional(readOnly = true)
    public List<UserProfileResponse> listAllUsers() {
        return userRepository.findAll().stream()
                .map(this::toProfileResponse)
                .toList();
    }

    @Transactional
    public DriverLicenseResponse submitLicense(UUID userId, DriverLicenseRequest request) {
        User user = findActiveUser(userId);

        if (!request.expiryDate().isAfter(request.issueDate())) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "License expiry date must be after issue date");
        }

        DriverLicense license = driverLicenseRepository.findByUserId(userId).orElseGet(DriverLicense::new);

        String normalizedNumber = request.licenseNumber().trim().toUpperCase();
        if (license.getId() == null && driverLicenseRepository.existsByLicenseNumberIgnoreCase(normalizedNumber)) {
            throw new ApiException(HttpStatus.CONFLICT, "This driver license number is already registered");
        }

        license.setUser(user);
        license.setLicenseNumber(normalizedNumber);
        license.setIssuingCountry(request.issuingCountry().trim().toUpperCase());
        license.setCategory(request.category().trim().toUpperCase());
        license.setIssueDate(request.issueDate());
        license.setExpiryDate(request.expiryDate());

        LocalDate today = LocalDate.now();
        if (!request.expiryDate().isAfter(today)) {
            license.setStatus(LicenseStatus.EXPIRED);
            license.setVerifiedAt(null);
        } else {
            // Auto-verify valid non-expired submission; admins can still override via PATCH
            license.setStatus(LicenseStatus.VERIFIED);
            license.setVerifiedAt(Instant.now());
        }

        DriverLicense saved = driverLicenseRepository.save(license);
        user.setDriverLicense(saved);
        return toLicenseResponse(saved);
    }

    /**
     * Core KYC business rule (`verifierPermis`):
     * Validates whether a user is legally eligible to rent a vehicle without a chauffeur.
     */
    @Transactional
    public LicenseVerificationResponse verifierPermis(UUID userId) {
        findActiveUser(userId);

        DriverLicense license = driverLicenseRepository.findByUserId(userId).orElse(null);
        if (license == null) {
            return new LicenseVerificationResponse(
                    userId, false, null, "No driver license on file", null
            );
        }

        LocalDate today = LocalDate.now();
        if (!license.getExpiryDate().isAfter(today)) {
            if (license.getStatus() != LicenseStatus.EXPIRED) {
                license.setStatus(LicenseStatus.EXPIRED);
                driverLicenseRepository.save(license);
            }
            return new LicenseVerificationResponse(
                    userId, false, LicenseStatus.EXPIRED, "Driver license is expired", license.getExpiryDate()
            );
        }

        if (license.getStatus() == LicenseStatus.REJECTED) {
            return new LicenseVerificationResponse(
                    userId, false, LicenseStatus.REJECTED, "Driver license was rejected during KYC review", license.getExpiryDate()
            );
        }

        if (license.getStatus() == LicenseStatus.PENDING) {
            return new LicenseVerificationResponse(
                    userId, false, LicenseStatus.PENDING, "Driver license verification is still pending", license.getExpiryDate()
            );
        }

        return new LicenseVerificationResponse(
                userId, true, LicenseStatus.VERIFIED, "Driver license is valid and verified", license.getExpiryDate()
        );
    }

    @Transactional
    public DriverLicenseResponse updateLicenseStatus(UUID userId, LicenseStatus newStatus) {
        DriverLicense license = driverLicenseRepository.findByUserId(userId)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Driver license not found for user"));

        license.setStatus(newStatus);
        license.setVerifiedAt(newStatus == LicenseStatus.VERIFIED ? Instant.now() : null);
        return toLicenseResponse(driverLicenseRepository.save(license));
    }

    /**
     * RGPD Art. 15 & 20 — Right of Access & Data Portability.
     */
    @Transactional(readOnly = true)
    public RgpdExportResponse exportUserData(UUID userId) {
        User user = findActiveUser(userId);
        return new RgpdExportResponse(
                Instant.now(),
                "GDPR / RGPD Personal Data Export",
                toProfileResponse(user)
        );
    }

    /**
     * RGPD Art. 17 — Right to Erasure ("Right to be Forgotten").
     * Anonymizes PII while preserving referential integrity for historical invoices/bookings.
     */
    @Transactional
    public void eraseUserAccount(UUID userId) {
        User user = findActiveUser(userId);

        user.setEmail("deleted-" + user.getId() + "@anonymized.local");
        user.setFirstName("Anonymized");
        user.setLastName("User");
        user.setPhone(null);
        user.setPasswordHash("ERASED");
        user.setActive(false);
        user.setDeletedAt(Instant.now());

        if (user.getDriverLicense() != null) {
            user.getDriverLicense().setUser(null);
            user.setDriverLicense(null);
        }

        userRepository.save(user);
    }

    public UserProfileResponse toProfileResponse(User user) {
        DriverLicenseResponse licenseDto = user.getDriverLicense() != null
                ? toLicenseResponse(user.getDriverLicense())
                : null;
        return new UserProfileResponse(
                user.getId(),
                user.getEmail(),
                user.getFirstName(),
                user.getLastName(),
                user.getPhone(),
                user.getRole(),
                user.isActive(),
                user.getCreatedAt(),
                licenseDto
        );
    }

    private DriverLicenseResponse toLicenseResponse(DriverLicense license) {
        return new DriverLicenseResponse(
                license.getId(),
                license.getLicenseNumber(),
                license.getIssuingCountry(),
                license.getCategory(),
                license.getIssueDate(),
                license.getExpiryDate(),
                license.getStatus(),
                license.getVerifiedAt()
        );
    }

    private User findActiveUser(UUID userId) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "User not found"));
        if (!user.isActive() || user.getDeletedAt() != null) {
            throw new ApiException(HttpStatus.FORBIDDEN, "User account is deactivated");
        }
        return user;
    }
}
