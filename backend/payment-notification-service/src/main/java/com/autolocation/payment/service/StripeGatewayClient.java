package com.autolocation.payment.service;

import com.stripe.Stripe;
import com.stripe.exception.StripeException;
import com.stripe.model.PaymentIntent;
import com.stripe.param.PaymentIntentCreateParams;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.util.UUID;

/**
 * Stripe Test Mode integration wrapper.
 * Uses the live Stripe Test API when a valid `sk_test_...` key is provided,
 * and falls back to a deterministic Test Mode simulator when running locally or in CI.
 */
@Component
public class StripeGatewayClient {

    private static final Logger log = LoggerFactory.getLogger(StripeGatewayClient.class);

    public record StripeIntentResult(String paymentIntentId, String clientSecret, boolean simulated) {}

    private final String stripeSecretKey;

    public StripeGatewayClient(@Value("${app.stripe.secret-key:}") String stripeSecretKey) {
        this.stripeSecretKey = stripeSecretKey;
    }

    public StripeIntentResult createTestPaymentIntent(
            UUID bookingId,
            BigDecimal amount,
            String currency
    ) {
        boolean hasRealTestKey = stripeSecretKey != null
                && stripeSecretKey.startsWith("sk_test_")
                && !stripeSecretKey.contains("replace_with");

        if (hasRealTestKey) {
            try {
                Stripe.apiKey = stripeSecretKey;
                long amountInCents = amount.multiply(BigDecimal.valueOf(100)).longValue();
                PaymentIntentCreateParams params = PaymentIntentCreateParams.builder()
                        .setAmount(amountInCents)
                        .setCurrency(currency.toLowerCase())
                        .putMetadata("bookingId", bookingId.toString())
                        .setAutomaticPaymentMethods(
                                PaymentIntentCreateParams.AutomaticPaymentMethods.builder()
                                        .setEnabled(true)
                                        .build()
                        )
                        .build();
                PaymentIntent intent = PaymentIntent.create(params);
                return new StripeIntentResult(intent.getId(), intent.getClientSecret(), false);
            } catch (StripeException ex) {
                log.warn("Stripe Test API call failed, falling back to local simulator: {}", ex.getMessage());
            }
        }

        String shortId = UUID.randomUUID().toString().replace("-", "").substring(0, 16);
        String intentId = "pi_test_" + shortId;
        String clientSecret = intentId + "_secret_" + shortId;
        return new StripeIntentResult(intentId, clientSecret, true);
    }
}
