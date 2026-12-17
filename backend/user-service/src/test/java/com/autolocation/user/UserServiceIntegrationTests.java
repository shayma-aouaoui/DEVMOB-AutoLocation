package com.autolocation.user;

import com.autolocation.user.domain.model.Role;
import com.autolocation.user.dto.AuthDtos.*;
import com.autolocation.user.dto.UserDtos.DriverLicenseRequest;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import java.time.LocalDate;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class UserServiceIntegrationTests {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Test
    void fullAuthKycRbacAndRgpdLifecycle() throws Exception {
        // 1. Register CLIENT
        var registerReq = new RegisterRequest(
                "alice@autolocation.test",
                "StrongPass123!",
                "Alice",
                "Martin",
                "+21655000111",
                Role.CLIENT
        );

        MvcResult registerResult = mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(registerReq)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.accessToken").isNotEmpty())
                .andExpect(jsonPath("$.refreshToken").isNotEmpty())
                .andExpect(jsonPath("$.user.role").value("CLIENT"))
                .andReturn();

        JsonNode authJson = objectMapper.readTree(registerResult.getResponse().getContentAsString());
        String accessToken = authJson.get("accessToken").asText();
        String refreshToken = authJson.get("refreshToken").asText();

        // 2. Refresh token works
        mockMvc.perform(post("/api/v1/auth/refresh")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(new RefreshRequest(refreshToken))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.accessToken").isNotEmpty());

        // 3. Unauthenticated /me returns 401
        mockMvc.perform(get("/api/v1/users/me"))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.error").value("UNAUTHORIZED"));

        // 4. Authenticated /me returns profile
        mockMvc.perform(get("/api/v1/users/me")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + accessToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.email").value("alice@autolocation.test"));

        // 5. RBAC: CLIENT cannot list all users (403 FORBIDDEN)
        mockMvc.perform(get("/api/v1/users")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + accessToken))
                .andExpect(status().isForbidden());

        // 6. KYC verifierPermis before submitting license -> eligible = false
        mockMvc.perform(get("/api/v1/users/me/license/verify")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + accessToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.eligible").value(false));

        // 7. Submit valid driver license -> verifierPermis returns eligible = true
        var validLicense = new DriverLicenseRequest(
                "TN-2026-998877",
                "TN",
                "B",
                LocalDate.now().minusYears(3),
                LocalDate.now().plusYears(5)
        );
        mockMvc.perform(post("/api/v1/users/me/license")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + accessToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(validLicense)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("VERIFIED"));

        mockMvc.perform(get("/api/v1/users/me/license/verify")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + accessToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.eligible").value(true))
                .andExpect(jsonPath("$.status").value("VERIFIED"));

        // 8. RGPD Export (Art. 15/20)
        mockMvc.perform(get("/api/v1/users/me/export")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + accessToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.profile.email").value("alice@autolocation.test"))
                .andExpect(jsonPath("$.profile.driverLicense.licenseNumber").value("TN-2026-998877"));

        // 9. RGPD Erasure (Art. 17) -> account anonymized and login rejected
        mockMvc.perform(delete("/api/v1/users/me")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + accessToken))
                .andExpect(status().isNoContent());

        var loginReq = new LoginRequest("alice@autolocation.test", "StrongPass123!");
        mockMvc.perform(post("/api/v1/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(loginReq)))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void selfRegistrationAsAdminShouldBeRejected() throws Exception {
        var adminAttempt = new RegisterRequest(
                "hacker@autolocation.test",
                "StrongPass123!",
                "Bad",
                "Actor",
                null,
                Role.ADMIN
        );

        mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(adminAttempt)))
                .andExpect(status().isForbidden());
    }

    @Test
    void expiredDriverLicenseShouldFailVerifierPermis() throws Exception {
        var registerReq = new RegisterRequest(
                "bob@autolocation.test",
                "StrongPass123!",
                "Bob",
                "Expired",
                null,
                Role.CLIENT
        );

        MvcResult res = mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(registerReq)))
                .andExpect(status().isCreated())
                .andReturn();

        String token = objectMapper.readTree(res.getResponse().getContentAsString()).get("accessToken").asText();

        var expiredLicense = new DriverLicenseRequest(
                "FR-1999-001122",
                "FR",
                "B",
                LocalDate.now().minusYears(12),
                LocalDate.now().minusDays(1)
        );

        mockMvc.perform(post("/api/v1/users/me/license")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(expiredLicense)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("EXPIRED"));

        mockMvc.perform(get("/api/v1/users/me/license/verify")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.eligible").value(false))
                .andExpect(jsonPath("$.status").value("EXPIRED"));
    }
}
