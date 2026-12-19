package com.autolocation.booking.service;

import com.autolocation.booking.dto.BookingDtos.PriceEstimateResponse;
import com.autolocation.booking.exception.ApiException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;

/**
 * Dynamic pricing engine:
 * - Weekend peak demand surge (+15% when starting Fri-Sun)
 * - Long-stay discounts (-10% for 7+ days, -15% for 14+ days)
 * - Optional Chauffeur service (+45 EUR/day)
 * - Refundable security deposit (20% of total, minimum 150 EUR)
 */
@Service
public class DynamicPricingService {

    private static final BigDecimal CHAUFFEUR_DAILY_FEE = BigDecimal.valueOf(45);
    private static final BigDecimal MIN_CAUTION = BigDecimal.valueOf(150);

    public PriceEstimateResponse estimate(
            BigDecimal baseDailyPrice,
            LocalDate startDate,
            LocalDate endDate,
            boolean withChauffeur
    ) {
        if (endDate.isBefore(startDate)) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "End date cannot be before start date");
        }

        long days = ChronoUnit.DAYS.between(startDate, endDate) + 1;
        BigDecimal multiplier = BigDecimal.ONE;
        String note = "Standard daily rate";

        DayOfWeek startDow = startDate.getDayOfWeek();
        boolean isWeekendStart = startDow == DayOfWeek.FRIDAY
                || startDow == DayOfWeek.SATURDAY
                || startDow == DayOfWeek.SUNDAY;

        if (days >= 14) {
            multiplier = new BigDecimal("0.85");
            note = "Long-stay discount (-15% for 14+ days)";
        } else if (days >= 7) {
            multiplier = new BigDecimal("0.90");
            note = "Weekly discount (-10% for 7+ days)";
        } else if (isWeekendStart) {
            multiplier = new BigDecimal("1.15");
            note = "Weekend peak demand (+15%)";
        }

        BigDecimal rentalSubtotal = baseDailyPrice
                .multiply(BigDecimal.valueOf(days))
                .multiply(multiplier)
                .setScale(2, RoundingMode.HALF_UP);

        BigDecimal chauffeurFee = withChauffeur
                ? CHAUFFEUR_DAILY_FEE.multiply(BigDecimal.valueOf(days)).setScale(2, RoundingMode.HALF_UP)
                : BigDecimal.ZERO.setScale(2, RoundingMode.HALF_UP);

        BigDecimal totalAmount = rentalSubtotal.add(chauffeurFee).setScale(2, RoundingMode.HALF_UP);

        BigDecimal computedCaution = totalAmount.multiply(new BigDecimal("0.20")).setScale(2, RoundingMode.HALF_UP);
        BigDecimal cautionAmount = computedCaution.max(MIN_CAUTION).setScale(2, RoundingMode.HALF_UP);

        return new PriceEstimateResponse(
                days,
                baseDailyPrice.setScale(2, RoundingMode.HALF_UP),
                multiplier,
                rentalSubtotal,
                chauffeurFee,
                totalAmount,
                cautionAmount,
                "EUR",
                note
        );
    }
}
