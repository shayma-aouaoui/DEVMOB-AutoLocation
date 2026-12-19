package com.autolocation.booking.controller;

import com.autolocation.booking.dto.BookingDtos.*;
import com.autolocation.booking.exception.ApiException;
import com.autolocation.booking.service.BookingService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1")
@Tag(name = "Bookings & Analytics", description = "Dynamic pricing, availability conflict checks, booking lifecycle, and KPIs")
public class BookingController {

    private final BookingService bookingService;

    public BookingController(BookingService bookingService) {
        this.bookingService = bookingService;
    }

    @PostMapping("/bookings/estimate")
    @Operation(summary = "Estimate rental cost with dynamic pricing, chauffeur option, and caution deposit")
    public ResponseEntity<PriceEstimateResponse> estimate(@Valid @RequestBody PriceEstimateRequest request) {
        return ResponseEntity.ok(bookingService.estimatePrice(request));
    }

    @PostMapping("/bookings")
    @Operation(summary = "Create a new booking (checks date availability and publishes Kafka event)")
    public ResponseEntity<BookingResponse> createBooking(
            @RequestHeader(value = "X-User-Id", required = false) String userIdHeader,
            @Valid @RequestBody CreateBookingRequest request
    ) {
        UUID userId = parseUserId(userIdHeader);
        return ResponseEntity.status(HttpStatus.CREATED).body(bookingService.createBooking(userId, request));
    }

    @GetMapping("/bookings/me")
    @Operation(summary = "List bookings belonging to the authenticated user")
    public ResponseEntity<List<BookingResponse>> getMyBookings(
            @RequestHeader(value = "X-User-Id", required = false) String userIdHeader
    ) {
        return ResponseEntity.ok(bookingService.getUserBookings(parseUserId(userIdHeader)));
    }

    @GetMapping("/bookings/{id}")
    @Operation(summary = "Get booking details by ID")
    public ResponseEntity<BookingResponse> getById(@PathVariable UUID id) {
        return ResponseEntity.ok(bookingService.getById(id));
    }

    @PatchMapping("/bookings/{id}/confirm")
    @Operation(summary = "Confirm a booking after payment succeeds")
    public ResponseEntity<BookingResponse> confirm(@PathVariable UUID id) {
        return ResponseEntity.ok(bookingService.confirmBooking(id));
    }

    @PatchMapping("/bookings/{id}/cancel")
    @Operation(summary = "Cancel a booking")
    public ResponseEntity<BookingResponse> cancel(@PathVariable UUID id) {
        return ResponseEntity.ok(bookingService.cancelBooking(id));
    }

    @GetMapping("/bookings/chauffeur/missions")
    @Operation(summary = "List confirmed/active chauffeur missions")
    public ResponseEntity<List<BookingResponse>> getChauffeurMissions() {
        return ResponseEntity.ok(bookingService.getChauffeurMissions());
    }

    @GetMapping("/analytics/bookings")
    @Operation(summary = "Operational booking KPIs for the Admin Dashboard")
    public ResponseEntity<BookingAnalyticsResponse> getAnalytics() {
        return ResponseEntity.ok(bookingService.getAnalytics());
    }

    private UUID parseUserId(String header) {
        if (header == null || header.isBlank()) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "Missing X-User-Id identity header");
        }
        try {
            return UUID.fromString(header.trim());
        } catch (IllegalArgumentException ex) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Invalid X-User-Id UUID");
        }
    }
}
