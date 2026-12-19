package com.autolocation.booking.dto;

import com.autolocation.booking.domain.model.BookingStatus;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

public final class BookingDtos {

    private BookingDtos() {}

    public record PriceEstimateRequest(
            @NotNull(message = "Base daily price is required")
            @DecimalMin(value = "10.0", message = "Daily price must be >= 10.0")
            BigDecimal baseDailyPrice,

            @NotNull(message = "Start date is required")
            LocalDate startDate,

            @NotNull(message = "End date is required")
            LocalDate endDate,

            boolean withChauffeur
    ) {}

    public record PriceEstimateResponse(
            long rentalDays,
            BigDecimal baseDailyPrice,
            BigDecimal dynamicMultiplier,
            BigDecimal rentalSubtotal,
            BigDecimal chauffeurFee,
            BigDecimal totalAmount,
            BigDecimal cautionAmount,
            String currency,
            String pricingNote
    ) {}

    public record CreateBookingRequest(
            @NotNull(message = "Vehicle ID is required")
            UUID vehicleId,

            @NotNull(message = "Base daily price is required")
            @DecimalMin(value = "10.0", message = "Daily price must be >= 10.0")
            BigDecimal baseDailyPrice,

            @NotNull(message = "Start date is required")
            LocalDate startDate,

            @NotNull(message = "End date is required")
            LocalDate endDate,

            boolean withChauffeur,

            @NotBlank(message = "Pickup city is required")
            String pickupCity,

            @NotBlank(message = "Dropoff city is required")
            String dropoffCity
    ) {}

    public record BookingResponse(
            UUID id,
            UUID userId,
            UUID vehicleId,
            UUID chauffeurId,
            boolean withChauffeur,
            LocalDate startDate,
            LocalDate endDate,
            long rentalDays,
            String pickupCity,
            String dropoffCity,
            BigDecimal baseDailyPrice,
            BigDecimal chauffeurFee,
            BigDecimal dynamicMultiplier,
            BigDecimal totalAmount,
            BigDecimal cautionAmount,
            String currency,
            BookingStatus status,
            Instant createdAt
    ) {}

    public record BookingAnalyticsResponse(
            long totalBookings,
            long pendingBookings,
            long confirmedBookings,
            long activeBookings,
            long completedBookings,
            long cancelledBookings,
            long chauffeurBookings,
            BigDecimal totalConfirmedRevenue,
            String currency
    ) {}
}
