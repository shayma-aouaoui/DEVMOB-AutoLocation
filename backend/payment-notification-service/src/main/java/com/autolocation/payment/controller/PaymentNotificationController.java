package com.autolocation.payment.controller;

import com.autolocation.payment.dto.PaymentDtos.*;
import com.autolocation.payment.exception.ApiException;
import com.autolocation.payment.service.NotificationService;
import com.autolocation.payment.service.PaymentService;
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
@Tag(name = "Payments & Notifications", description = "Stripe Test Mode PaymentIntents, caution holds, digital receipts, and alerts")
public class PaymentNotificationController {

    private final PaymentService paymentService;
    private final NotificationService notificationService;

    public PaymentNotificationController(
            PaymentService paymentService,
            NotificationService notificationService
    ) {
        this.paymentService = paymentService;
        this.notificationService = notificationService;
    }

    @PostMapping("/payments/intent")
    @Operation(summary = "Create a Stripe Test Mode PaymentIntent with refundable caution hold")
    public ResponseEntity<PaymentResponse> createIntent(
            @RequestHeader(value = "X-User-Id", required = false) String userIdHeader,
            @Valid @RequestBody CreatePaymentIntentRequest request
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(paymentService.createPaymentIntent(parseUserId(userIdHeader), request));
    }

    @PostMapping("/payments/{id}/confirm")
    @Operation(summary = "Confirm payment, generate digital receipt, and publish Kafka event")
    public ResponseEntity<PaymentResponse> confirm(@PathVariable UUID id) {
        return ResponseEntity.ok(paymentService.confirmPayment(id));
    }

    @GetMapping("/payments/{id}/receipt")
    @Operation(summary = "Retrieve digital receipt for a succeeded payment")
    public ResponseEntity<DigitalReceiptResponse> getReceipt(@PathVariable UUID id) {
        return ResponseEntity.ok(paymentService.getReceipt(id));
    }

    @GetMapping("/payments/me")
    @Operation(summary = "List authenticated user's payment history")
    public ResponseEntity<List<PaymentResponse>> getMyPayments(
            @RequestHeader(value = "X-User-Id", required = false) String userIdHeader
    ) {
        return ResponseEntity.ok(paymentService.getUserPayments(parseUserId(userIdHeader)));
    }

    @GetMapping("/notifications/me")
    @Operation(summary = "List authenticated user's notifications")
    public ResponseEntity<List<NotificationResponse>> getMyNotifications(
            @RequestHeader(value = "X-User-Id", required = false) String userIdHeader
    ) {
        return ResponseEntity.ok(notificationService.getUserNotifications(parseUserId(userIdHeader)));
    }

    @PatchMapping("/notifications/{id}/read")
    @Operation(summary = "Mark a notification as read")
    public ResponseEntity<NotificationResponse> markRead(@PathVariable UUID id) {
        return ResponseEntity.ok(notificationService.markAsRead(id));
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
