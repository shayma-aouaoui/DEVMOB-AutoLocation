package com.autolocation.user.domain.model;

/**
 * KYC verification lifecycle for a user's driver license.
 */
public enum LicenseStatus {
    PENDING,
    VERIFIED,
    REJECTED,
    EXPIRED
}
