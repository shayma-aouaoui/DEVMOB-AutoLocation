package com.autolocation.fleet;

import com.autolocation.fleet.domain.model.*;
import com.autolocation.fleet.dto.MaintenanceDtos.CreateMaintenanceRequest;
import com.autolocation.fleet.dto.MaintenanceDtos.GeofenceCheckRequest;
import com.autolocation.fleet.dto.VehicleDtos.CreateVehicleRequest;
import com.autolocation.fleet.dto.VehicleDtos.UpdateVehicleStatusRequest;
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
class FleetServiceIntegrationTests {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Test
    void createSearchGeolocateAndManageVehicleLifecycle() throws Exception {
        var tesla = new CreateVehicleRequest(
                "Tesla", "Model 3 Highland", 2025, "TEST-EV-001",
                VehicleCategory.ELECTRIC, TransmissionType.AUTOMATIC, FuelType.ELECTRIC,
                5, BigDecimal.valueOf(120), true,
                "Tunis", 36.8065, 10.1815, 12000, null
        );

        // 1. CLIENT cannot create a vehicle (403 FORBIDDEN)
        mockMvc.perform(post("/api/v1/vehicles")
                        .header("X-User-Role", "CLIENT")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(tesla)))
                .andExpect(status().isForbidden());

        // 2. FLEET_MANAGER creates a vehicle (201 CREATED)
        MvcResult created = mockMvc.perform(post("/api/v1/vehicles")
                        .header("X-User-Role", "FLEET_MANAGER")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(tesla)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.brand").value("Tesla"))
                .andExpect(jsonPath("$.status").value("AVAILABLE"))
                .andReturn();

        String vehicleId = objectMapper.readTree(created.getResponse().getContentAsString()).get("id").asText();

        // 3. Public filtered search by category & chauffeur
        mockMvc.perform(get("/api/v1/vehicles")
                        .param("category", "ELECTRIC")
                        .param("chauffeurAvailable", "true")
                        .param("maxPrice", "150"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(1))
                .andExpect(jsonPath("$.content[0].licensePlate").value("TEST-EV-001"));

        // 4. Geolocated search within 15km of Tunis center returns vehicle with distanceKm
        mockMvc.perform(get("/api/v1/vehicles")
                        .param("lat", "36.8100")
                        .param("lng", "10.1800")
                        .param("radiusKm", "15"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(1))
                .andExpect(jsonPath("$.content[0].distanceKm").isNumber());

        // 5. Update status to MAINTENANCE -> excluded from default AVAILABLE search
        mockMvc.perform(patch("/api/v1/vehicles/" + vehicleId + "/status")
                        .header("X-User-Role", "ADMIN")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(new UpdateVehicleStatusRequest(VehicleStatus.MAINTENANCE))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("MAINTENANCE"));

        mockMvc.perform(get("/api/v1/vehicles/stats"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.maintenanceVehicles").value(1));

        // 6. Schedule maintenance in TND, verify alert, then complete maintenance
        var maintReq = new CreateMaintenanceRequest(
                UUID.fromString(vehicleId),
                MaintenanceType.INSPECTION,
                LocalDate.now().plusDays(1),
                BigDecimal.valueOf(250),
                "Annual battery and brake check"
        );
        MvcResult maintRes = mockMvc.perform(post("/api/v1/maintenance")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(maintReq)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.currency").value("TND"))
                .andReturn();

        String maintId = objectMapper.readTree(maintRes.getResponse().getContentAsString()).get("id").asText();

        mockMvc.perform(get("/api/v1/maintenance/alerts"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].vehicleId").value(vehicleId));

        mockMvc.perform(patch("/api/v1/maintenance/" + maintId + "/complete"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("COMPLETED"));

        // 7. Geofence check: far away coordinate -> insideZone = false
        var breachReq = new GeofenceCheckRequest(33.8076, 10.8451, 50.0);
        mockMvc.perform(post("/api/v1/vehicles/" + vehicleId + "/geofence")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(breachReq)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.insideZone").value(false));

        // 8. AI Recommendations: returns available Tesla with high matchScore & TND currency
        mockMvc.perform(get("/api/v1/vehicles/recommendations")
                        .param("city", "Tunis")
                        .param("maxBudgetTnd", "150")
                        .param("withChauffeur", "true")
                        .param("preferEco", "true"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].vehicleId").value(vehicleId))
                .andExpect(jsonPath("$[0].currency").value("TND"))
                .andExpect(jsonPath("$[0].matchScore").value(100));
    }
}
