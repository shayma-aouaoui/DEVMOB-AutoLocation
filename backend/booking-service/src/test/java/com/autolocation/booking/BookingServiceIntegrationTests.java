package com.autolocation.booking;

import com.autolocation.booking.dto.BookingDtos.CreateBookingRequest;
import com.autolocation.booking.dto.BookingDtos.PriceEstimateRequest;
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
import java.time.LocalDate;
import java.util.UUID;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class BookingServiceIntegrationTests {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Test
    void estimateCreateConflictConfirmAndAnalyticsLifecycle() throws Exception {
        UUID userId = UUID.randomUUID();
        UUID vehicleId = UUID.randomUUID();

        // 1. Estimate 7-day rental with chauffeur (weekly -10% discount applies)
        var estimateReq = new PriceEstimateRequest(
                BigDecimal.valueOf(100),
                LocalDate.of(2026, 12, 21),
                LocalDate.of(2026, 12, 27),
                true
        );

        mockMvc.perform(post("/api/v1/bookings/estimate")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(estimateReq)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.rentalDays").value(7))
                .andExpect(jsonPath("$.dynamicMultiplier").value(0.90))
                .andExpect(jsonPath("$.chauffeurFee").value(315.00))
                .andExpect(jsonPath("$.totalAmount").value(945.00));

        // 2. Create booking -> 201 CREATED
        var createReq = new CreateBookingRequest(
                vehicleId,
                BigDecimal.valueOf(100),
                LocalDate.of(2026, 12, 21),
                LocalDate.of(2026, 12, 27),
                true,
                "Tunis",
                "Hammamet"
        );

        MvcResult created = mockMvc.perform(post("/api/v1/bookings")
                        .header("X-User-Id", userId.toString())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(createReq)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.status").value("PENDING_PAYMENT"))
                .andReturn();

        String bookingId = objectMapper.readTree(created.getResponse().getContentAsString()).get("id").asText();

        // 3. Double-booking overlapping dates on same vehicle -> 409 CONFLICT
        var overlapReq = new CreateBookingRequest(
                vehicleId,
                BigDecimal.valueOf(100),
                LocalDate.of(2026, 12, 24),
                LocalDate.of(2026, 12, 29),
                false,
                "Tunis",
                "Tunis"
        );

        mockMvc.perform(post("/api/v1/bookings")
                        .header("X-User-Id", UUID.randomUUID().toString())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(overlapReq)))
                .andExpect(status().isConflict());

        // 4. Confirm booking -> CONFIRMED & visible in chauffeur missions + analytics
        mockMvc.perform(patch("/api/v1/bookings/" + bookingId + "/confirm"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("CONFIRMED"));

        mockMvc.perform(get("/api/v1/bookings/chauffeur/missions"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].id").value(bookingId));

        mockMvc.perform(get("/api/v1/analytics/bookings"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.confirmedBookings").value(1))
                .andExpect(jsonPath("$.totalConfirmedRevenue").value(945.00));
    }
}
