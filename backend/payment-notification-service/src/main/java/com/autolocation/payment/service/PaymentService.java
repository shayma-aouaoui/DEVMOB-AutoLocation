package com.autolocation.payment.service;

import com.autolocation.payment.domain.model.NotificationChannel;
import com.autolocation.payment.domain.model.Payment;
import com.autolocation.payment.domain.model.PaymentStatus;
import com.autolocation.payment.dto.PaymentDtos.*;
import com.autolocation.payment.exception.ApiException;
import com.autolocation.payment.repository.PaymentRepository;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.time.Year;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
public class PaymentService {

    private static final Logger log = LoggerFactory.getLogger(PaymentService.class);
    public static final String TOPIC_PAYMENT_SUCCEEDED = "autolocation.payment.succeeded";

    private final PaymentRepository paymentRepository;
    private final StripeGatewayClient stripeGatewayClient;
    private final NotificationService notificationService;
    private final KafkaTemplate<String, String> kafkaTemplate;
    private final ObjectMapper objectMapper;
    private final boolean kafkaEnabled;

    public PaymentService(
            PaymentRepository paymentRepository,
            StripeGatewayClient stripeGatewayClient,
            NotificationService notificationService,
            KafkaTemplate<String, String> kafkaTemplate,
            ObjectMapper objectMapper,
            @Value("${app.kafka.enabled:true}") boolean kafkaEnabled
    ) {
        this.paymentRepository = paymentRepository;
        this.stripeGatewayClient = stripeGatewayClient;
        this.notificationService = notificationService;
        this.kafkaTemplate = kafkaTemplate;
        this.objectMapper = objectMapper;
        this.kafkaEnabled = kafkaEnabled;
    }

    @Transactional
    public PaymentResponse createPaymentIntent(UUID userId, CreatePaymentIntentRequest request) {
        String currency = (request.currency() != null && !request.currency().isBlank())
                ? request.currency().trim().toUpperCase()
                : "TND";

        var stripeResult = stripeGatewayClient.createTestPaymentIntent(
                request.bookingId(),
                request.amount(),
                currency
        );

        Payment payment = new Payment();
        payment.setBookingId(request.bookingId());
        payment.setUserId(userId);
        payment.setAmount(request.amount());
        payment.setCautionAmount(request.cautionAmount());
        payment.setCurrency(currency);
        payment.setStripePaymentIntentId(stripeResult.paymentIntentId());
        payment.setClientSecret(stripeResult.clientSecret());
        payment.setStatus(PaymentStatus.REQUIRES_CONFIRMATION);
        payment.setStripeTestMode(true);

        return toResponse(paymentRepository.save(payment));
    }

    @Transactional
    public PaymentResponse confirmPayment(UUID paymentId) {
        Payment payment = findPayment(paymentId);
        if (payment.getStatus() == PaymentStatus.SUCCEEDED) {
            return toResponse(payment);
        }

        payment.setStatus(PaymentStatus.SUCCEEDED);
        payment.setConfirmedAt(Instant.now());
        payment.setReceiptNumber("REC-" + Year.now().getValue() + "-"
                + payment.getId().toString().substring(0, 8).toUpperCase());

        Payment saved = paymentRepository.save(payment);

        notificationService.createNotification(
                saved.getUserId(),
                saved.getBookingId(),
                NotificationChannel.IN_APP,
                "Payment Confirmed — Receipt " + saved.getReceiptNumber(),
                String.format("Your payment of %s %s (plus %s %s caution hold) succeeded.",
                        saved.getAmount(), saved.getCurrency(), saved.getCautionAmount(), saved.getCurrency())
        );

        publishPaymentSucceededEvent(saved);
        return toResponse(saved);
    }

    @Transactional(readOnly = true)
    public DigitalReceiptResponse getReceipt(UUID paymentId) {
        Payment p = findPayment(paymentId);
        if (p.getStatus() != PaymentStatus.SUCCEEDED) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Digital receipt is only available for succeeded payments");
        }
        return new DigitalReceiptResponse(
                p.getReceiptNumber(),
                p.getId(),
                p.getBookingId(),
                p.getAmount(),
                p.getCautionAmount(),
                p.getAmount().add(p.getCautionAmount()),
                p.getCurrency(),
                p.getStripePaymentIntentId(),
                p.getStatus(),
                p.getConfirmedAt()
        );
    }

    @Transactional(readOnly = true)
    public List<PaymentResponse> getUserPayments(UUID userId) {
        return paymentRepository.findByUserIdOrderByCreatedAtDesc(userId).stream()
                .map(this::toResponse)
                .toList();
    }

    private void publishPaymentSucceededEvent(Payment payment) {
        if (!kafkaEnabled) {
            return;
        }
        try {
            Map<String, Object> envelope = Map.of(
                    "eventId", UUID.randomUUID().toString(),
                    "eventType", TOPIC_PAYMENT_SUCCEEDED,
                    "occurredAt", Instant.now().toString(),
                    "correlationId", payment.getBookingId().toString(),
                    "data", Map.of(
                            "paymentId", payment.getId().toString(),
                            "bookingId", payment.getBookingId().toString(),
                            "userId", payment.getUserId().toString(),
                            "receiptNumber", payment.getReceiptNumber(),
                            "amount", payment.getAmount()
                    )
            );
            kafkaTemplate.send(TOPIC_PAYMENT_SUCCEEDED, payment.getBookingId().toString(),
                    objectMapper.writeValueAsString(envelope));
        } catch (Exception ex) {
            log.warn("Could not publish payment succeeded event: {}", ex.getMessage());
        }
    }

    private Payment findPayment(UUID id) {
        return paymentRepository.findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Payment not found"));
    }

    private PaymentResponse toResponse(Payment p) {
        return new PaymentResponse(
                p.getId(),
                p.getBookingId(),
                p.getUserId(),
                p.getAmount(),
                p.getCautionAmount(),
                p.getCurrency(),
                p.getStripePaymentIntentId(),
                p.getClientSecret(),
                p.getReceiptNumber(),
                p.getStatus(),
                p.isStripeTestMode(),
                p.getCreatedAt(),
                p.getConfirmedAt()
        );
    }
}
