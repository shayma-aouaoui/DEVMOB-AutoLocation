package com.autolocation.payment.messaging;

import com.autolocation.payment.domain.model.NotificationChannel;
import com.autolocation.payment.service.NotificationService;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Component;

import java.util.UUID;

/**
 * Listens to booking lifecycle events from Apache Kafka and generates
 * real-time user notifications automatically.
 */
@Component
@ConditionalOnProperty(name = "app.kafka.enabled", havingValue = "true", matchIfMissing = true)
public class BookingEventsConsumer {

    private static final Logger log = LoggerFactory.getLogger(BookingEventsConsumer.class);

    private final NotificationService notificationService;
    private final ObjectMapper objectMapper;

    public BookingEventsConsumer(NotificationService notificationService, ObjectMapper objectMapper) {
        this.notificationService = notificationService;
        this.objectMapper = objectMapper;
    }

    @KafkaListener(
            topics = {
                    "autolocation.booking.created",
                    "autolocation.booking.confirmed",
                    "autolocation.booking.cancelled"
            },
            groupId = "payment-notification-service"
    )
    public void onBookingEvent(String payload) {
        try {
            JsonNode root = objectMapper.readTree(payload);
            String eventType = root.path("eventType").asText();
            JsonNode data = root.path("data");
            UUID userId = UUID.fromString(data.path("userId").asText());
            UUID bookingId = UUID.fromString(data.path("bookingId").asText());

            String title = switch (eventType) {
                case "autolocation.booking.confirmed" -> "Booking Confirmed";
                case "autolocation.booking.cancelled" -> "Booking Cancelled";
                default -> "Booking Created — Awaiting Payment";
            };
            String message = switch (eventType) {
                case "autolocation.booking.confirmed" ->
                        "Your reservation " + bookingId + " is confirmed and ready for pickup.";
                case "autolocation.booking.cancelled" ->
                        "Your reservation " + bookingId + " has been cancelled.";
                default ->
                        "Complete your Stripe payment to lock in reservation " + bookingId + ".";
            };

            notificationService.createNotification(userId, bookingId, NotificationChannel.IN_APP, title, message);
            log.info("Processed Kafka event {} for booking {}", eventType, bookingId);
        } catch (Exception ex) {
            log.warn("Failed to process booking Kafka event: {}", ex.getMessage());
        }
    }
}
