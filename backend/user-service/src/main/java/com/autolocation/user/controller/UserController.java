package com.autolocation.user.controller;

import com.autolocation.user.dto.UserDtos.*;
import com.autolocation.user.security.AuthenticatedUser;
import com.autolocation.user.service.UserService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/users")
@Tag(name = "Users, KYC & RGPD", description = "User profile, driver license verification (verifierPermis), RBAC, and RGPD")
public class UserController {

    private final UserService userService;

    public UserController(UserService userService) {
        this.userService = userService;
    }

    @GetMapping("/me")
    @Operation(summary = "Get the currently authenticated user's profile")
    public ResponseEntity<UserProfileResponse> getMe(@AuthenticationPrincipal AuthenticatedUser currentUser) {
        return ResponseEntity.ok(userService.getProfile(currentUser.userId()));
    }

    @PostMapping("/me/license")
    @Operation(summary = "Submit or update the authenticated user's driver license for KYC")
    public ResponseEntity<DriverLicenseResponse> submitLicense(
            @AuthenticationPrincipal AuthenticatedUser currentUser,
            @Valid @RequestBody DriverLicenseRequest request
    ) {
        return ResponseEntity.ok(userService.submitLicense(currentUser.userId(), request));
    }

    @GetMapping("/me/license/verify")
    @Operation(summary = "Run verifierPermis KYC check on the authenticated user's driver license")
    public ResponseEntity<LicenseVerificationResponse> verifyMyLicense(
            @AuthenticationPrincipal AuthenticatedUser currentUser
    ) {
        return ResponseEntity.ok(userService.verifierPermis(currentUser.userId()));
    }

    @GetMapping("/{userId}/license/verify")
    @PreAuthorize("hasAnyRole('ADMIN', 'FLEET_MANAGER')")
    @Operation(summary = "Admin/Fleet Manager KYC check (verifierPermis) for any user")
    public ResponseEntity<LicenseVerificationResponse> verifyUserLicense(@PathVariable UUID userId) {
        return ResponseEntity.ok(userService.verifierPermis(userId));
    }

    @PatchMapping("/{userId}/license/status")
    @PreAuthorize("hasAnyRole('ADMIN', 'FLEET_MANAGER')")
    @Operation(summary = "Admin/Fleet Manager override of a user's driver license KYC status")
    public ResponseEntity<DriverLicenseResponse> updateLicenseStatus(
            @PathVariable UUID userId,
            @Valid @RequestBody UpdateLicenseStatusRequest request
    ) {
        return ResponseEntity.ok(userService.updateLicenseStatus(userId, request.status()));
    }

    @GetMapping("/me/export")
    @Operation(summary = "RGPD Art. 15/20 — Export all personal data for the authenticated user")
    public ResponseEntity<RgpdExportResponse> exportMyData(@AuthenticationPrincipal AuthenticatedUser currentUser) {
        return ResponseEntity.ok(userService.exportUserData(currentUser.userId()));
    }

    @DeleteMapping("/me")
    @Operation(summary = "RGPD Art. 17 — Erase and anonymize the authenticated user's account")
    public ResponseEntity<Void> eraseMyAccount(@AuthenticationPrincipal AuthenticatedUser currentUser) {
        userService.eraseUserAccount(currentUser.userId());
        return ResponseEntity.noContent().build();
    }

    @GetMapping
    @PreAuthorize("hasAnyRole('ADMIN', 'FLEET_MANAGER')")
    @Operation(summary = "RBAC-protected endpoint: list all users (ADMIN / FLEET_MANAGER only)")
    public ResponseEntity<List<UserProfileResponse>> listUsers() {
        return ResponseEntity.ok(userService.listAllUsers());
    }
}
