package com.autolocation.payment;

import com.autolocation.payment.dto.PaymentDtos.CreatePaymentIntentRequest;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import java.math.BigDecimal;
import java.util.UUID;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class PaymentNotificationIntegrationTests {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Test
    void stripeTestIntentConfirmReceiptAndNotificationFlow() throws Exception {
        UUID userId = UUID.randomUUID();
        UUID bookingId = UUID.randomUUID();

        // 1. Create Stripe Test Mode PaymentIntent with caution hold
        var req = new CreatePaymentIntentRequest(
                bookingId,
                BigDecimal.valueOf(350.00),
                BigDecimal.valueOf(150.00),
                "EUR"
        );

        MvcResult intentRes = mockMvc.perform(post("/api/v1/payments/intent")
                        .header("X-User-Id", userId.toString())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(req)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.status").value("REQUIRES_CONFIRMATION"))
                .andExpect(jsonPath("$.stripeTestMode").value(true))
                .andExpect(jsonPath("$.stripePaymentIntentId").isNotEmpty())
                .andReturn();

        String paymentId = objectMapper.readTree(intentRes.getResponse().getContentAsString()).get("id").asText();

        // 2. Confirm payment -> SUCCEEDED + digital receipt generated
        mockMvc.perform(post("/api/v1/payments/" + paymentId + "/confirm"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("SUCCEEDED"))
                .andExpect(jsonPath("$.receiptNumber").isNotEmpty());

        // 3. Fetch digital receipt -> totalAuthorized = 350 + 150 = 500
        mockMvc.perform(get("/api/v1/payments/" + paymentId + "/receipt"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalAuthorized").value(500.00))
                .andExpect(jsonPath("$.status").value("SUCCEEDED"));

        // 4. Verify in-app notification was created and can be marked read
        MvcResult notifRes = mockMvc.perform(get("/api/v1/notifications/me")
                        .header("X-User-Id", userId.toString()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].read").value(false))
                .andReturn();

        String notifId = objectMapper.readTree(notifRes.getResponse().getContentAsString()).get(0).get("id").asText();

        mockMvc.perform(patch("/api/v1/notifications/" + notifId + "/read"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.read").value(true));
    }
}
