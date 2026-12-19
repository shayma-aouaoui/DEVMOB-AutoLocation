package com.autolocation.payment.dto;

import com.autolocation.payment.domain.model.NotificationChannel;
import com.autolocation.payment.domain.model.PaymentStatus;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotNull;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

public final class PaymentDtos {

    private PaymentDtos() {}

    public record CreatePaymentIntentRequest(
            @NotNull(message = "Booking ID is required")
            UUID bookingId,

            @NotNull(message = "Amount is required")
            @DecimalMin(value = "1.0", message = "Amount must be >= 1.0")
            BigDecimal amount,

            @NotNull(message = "Caution amount is required")
            @DecimalMin(value = "0.0", message = "Caution amount cannot be negative")
            BigDecimal cautionAmount,

            String currency
    ) {}

    public record PaymentResponse(
            UUID id,
            UUID bookingId,
            UUID userId,
            BigDecimal amount,
            BigDecimal cautionAmount,
            String currency,
            String stripePaymentIntentId,
            String clientSecret,
            String receiptNumber,
            PaymentStatus status,
            boolean stripeTestMode,
            Instant createdAt,
            Instant confirmedAt
    ) {}

    public record DigitalReceiptResponse(
            String receiptNumber,
            UUID paymentId,
            UUID bookingId,
            BigDecimal rentalAmount,
            BigDecimal cautionHoldAmount,
            BigDecimal totalAuthorized,
            String currency,
            String stripePaymentIntentId,
            PaymentStatus status,
            Instant issuedAt
    ) {}

    public record NotificationResponse(
            UUID id,
            UUID userId,
            UUID bookingId,
            NotificationChannel channel,
            String title,
            String message,
            boolean read,
            Instant createdAt
    ) {}
}
