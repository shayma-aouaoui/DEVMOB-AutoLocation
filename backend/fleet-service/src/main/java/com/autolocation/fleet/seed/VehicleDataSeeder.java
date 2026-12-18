package com.autolocation.fleet.seed;

import com.autolocation.fleet.domain.model.*;
import com.autolocation.fleet.repository.VehicleRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.Random;

/**
 * Seeds 1,050 realistic vehicles on startup (if DB has fewer than target count)
 * to meet the specification's 1,000+ fleet scale and <500ms search benchmark.
 */
@Component
@ConditionalOnProperty(name = "app.seed.enabled", havingValue = "true", matchIfMissing = true)
public class VehicleDataSeeder implements CommandLineRunner {

    private static final Logger log = LoggerFactory.getLogger(VehicleDataSeeder.class);

    private record CarTemplate(
            String brand, String model, VehicleCategory category,
            TransmissionType transmission, FuelType fuelType, int seats,
            int basePrice, boolean chauffeurReady
    ) {}

    private record CityHub(String name, double lat, double lng) {}

    private static final List<CarTemplate> TEMPLATES = List.of(
            new CarTemplate("Peugeot", "208 GT", VehicleCategory.ECONOMY, TransmissionType.MANUAL, FuelType.PETROL, 5, 45, false),
            new CarTemplate("Renault", "Clio V", VehicleCategory.ECONOMY, TransmissionType.MANUAL, FuelType.PETROL, 5, 42, false),
            new CarTemplate("Volkswagen", "Golf 8", VehicleCategory.ECONOMY, TransmissionType.AUTOMATIC, FuelType.HYBRID, 5, 65, false),
            new CarTemplate("Toyota", "RAV4 Hybrid", VehicleCategory.SUV, TransmissionType.AUTOMATIC, FuelType.HYBRID, 5, 95, true),
            new CarTemplate("BMW", "X5 xDrive", VehicleCategory.SUV, TransmissionType.AUTOMATIC, FuelType.DIESEL, 5, 165, true),
            new CarTemplate("Audi", "Q7 Quattro", VehicleCategory.SUV, TransmissionType.AUTOMATIC, FuelType.HYBRID, 7, 180, true),
            new CarTemplate("Mercedes-Benz", "S-Class 580", VehicleCategory.LUXURY, TransmissionType.AUTOMATIC, FuelType.HYBRID, 5, 290, true),
            new CarTemplate("Porsche", "Taycan 4S", VehicleCategory.LUXURY, TransmissionType.AUTOMATIC, FuelType.ELECTRIC, 4, 340, true),
            new CarTemplate("Tesla", "Model 3 Highland", VehicleCategory.ELECTRIC, TransmissionType.AUTOMATIC, FuelType.ELECTRIC, 5, 115, true),
            new CarTemplate("Tesla", "Model Y Long Range", VehicleCategory.ELECTRIC, TransmissionType.AUTOMATIC, FuelType.ELECTRIC, 5, 130, true),
            new CarTemplate("Hyundai", "IONIQ 5", VehicleCategory.ELECTRIC, TransmissionType.AUTOMATIC, FuelType.ELECTRIC, 5, 105, false),
            new CarTemplate("Mercedes-Benz", "V-Class VIP", VehicleCategory.VAN, TransmissionType.AUTOMATIC, FuelType.DIESEL, 8, 210, true)
    );

    private static final List<CityHub> HUBS = List.of(
            new CityHub("Tunis", 36.8065, 10.1815),
            new CityHub("Sousse", 35.8256, 10.6084),
            new CityHub("Sfax", 34.7406, 10.7603),
            new CityHub("Hammamet", 36.4000, 10.6167),
            new CityHub("Djerba", 33.8076, 10.8451),
            new CityHub("Paris", 48.8566, 2.3522),
            new CityHub("Lyon", 45.7640, 4.8357)
    );

    private final VehicleRepository vehicleRepository;
    private final int seedCount;

    public VehicleDataSeeder(
            VehicleRepository vehicleRepository,
            @Value("${app.seed.count:1050}") int seedCount
    ) {
        this.vehicleRepository = vehicleRepository;
        this.seedCount = seedCount;
    }

    @Override
    public void run(String... args) {
        long existing = vehicleRepository.count();
        if (existing >= seedCount) {
            log.info("Fleet already contains {} vehicles — skipping seeding.", existing);
            return;
        }

        int toCreate = (int) (seedCount - existing);
        log.info("Seeding {} vehicles into fleet_schema...", toCreate);

        Random random = new Random(2026L);
        List<Vehicle> batch = new ArrayList<>(100);

        for (int i = 1; i <= toCreate; i++) {
            CarTemplate tpl = TEMPLATES.get(i % TEMPLATES.size());
            CityHub hub = HUBS.get(i % HUBS.size());

            Vehicle v = new Vehicle();
            v.setBrand(tpl.brand());
            v.setModel(tpl.model());
            v.setModelYear(2022 + (i % 5));
            v.setLicensePlate(String.format("AL-%04d-TN", existing + i));
            v.setCategory(tpl.category());
            v.setTransmission(tpl.transmission());
            v.setFuelType(tpl.fuelType());
            v.setSeats(tpl.seats());
            v.setDailyPrice(BigDecimal.valueOf(tpl.basePrice() + (i % 4) * 5L));
            v.setChauffeurAvailable(tpl.chauffeurReady() || (i % 3 == 0));
            v.setCity(hub.name());
            // Slight coordinate jitter (~0-6 km around city hub)
            v.setLatitude(hub.lat() + (random.nextDouble() - 0.5) * 0.08);
            v.setLongitude(hub.lng() + (random.nextDouble() - 0.5) * 0.08);
            v.setMileageKm(5_000 + random.nextInt(75_000));
            v.setStatus(i % 20 == 0 ? VehicleStatus.MAINTENANCE : VehicleStatus.AVAILABLE);

            batch.add(v);
            if (batch.size() == 100) {
                vehicleRepository.saveAll(batch);
                batch.clear();
            }
        }
        if (!batch.isEmpty()) {
            vehicleRepository.saveAll(batch);
        }

        log.info("Fleet seeding complete. Total vehicles: {}", vehicleRepository.count());
    }
}
