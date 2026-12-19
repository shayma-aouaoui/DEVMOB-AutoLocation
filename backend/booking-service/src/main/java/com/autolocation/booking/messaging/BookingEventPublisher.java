package com.autolocation.booking.messaging;

import com.autolocation.booking.domain.model.Booking;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.stereotype.Component;

import java.time.Instant;
import java.util.Map;
import java.util.UUID;

/**
 * Publishes domain events to Apache Kafka using the standard DEVMOB-AutoLocation envelope.
 */
@Component
public class BookingEventPublisher {

    private static final Logger log = LoggerFactory.getLogger(BookingEventPublisher.class);

    public static final String TOPIC_BOOKING_CREATED = "autolocation.booking.created";
    public static final String TOPIC_BOOKING_CONFIRMED = "autolocation.booking.confirmed";
    public static final String TOPIC_BOOKING_CANCELLED = "autolocation.booking.cancelled";

    private final KafkaTemplate<String, String> kafkaTemplate;
    private final ObjectMapper objectMapper;
    private final boolean kafkaEnabled;

    public BookingEventPublisher(
            KafkaTemplate<String, String> kafkaTemplate,
            ObjectMapper objectMapper,
            @Value("${app.kafka.enabled:true}") boolean kafkaEnabled
    ) {
        this.kafkaTemplate = kafkaTemplate;
        this.objectMapper = objectMapper;
        this.kafkaEnabled = kafkaEnabled;
    }

    public void publish(String topic, Booking booking) {
        if (!kafkaEnabled) {
            log.debug("Kafka disabled — skipping event {} for booking {}", topic, booking.getId());
            return;
        }

        try {
            Map<String, Object> envelope = Map.of(
                    "eventId", UUID.randomUUID().toString(),
                    "eventType", topic,
                    "occurredAt", Instant.now().toString(),
                    "correlationId", booking.getId().toString(),
                    "data", Map.of(
                            "bookingId", booking.getId().toString(),
                            "userId", booking.getUserId().toString(),
                            "vehicleId", booking.getVehicleId().toString(),
                            "withChauffeur", booking.isWithChauffeur(),
                            "totalAmount", booking.getTotalAmount(),
                            "cautionAmount", booking.getCautionAmount(),
                            "status", booking.getStatus().name()
                    )
            );
            String payload = objectMapper.writeValueAsString(envelope);
            kafkaTemplate.send(topic, booking.getId().toString(), payload);
            log.info("Published Kafka event {} for booking {}", topic, booking.getId());
        } catch (Exception ex) {
            // Non-blocking fallback so a transient broker outage doesn't abort booking persistence
            log.warn("Could not publish Kafka event {} for booking {}: {}", topic, booking.getId(), ex.getMessage());
        }
    }
}
