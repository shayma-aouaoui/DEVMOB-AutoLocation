package com.autolocation.fleet.service;

import com.autolocation.fleet.domain.model.Vehicle;
import com.autolocation.fleet.domain.model.VehicleCategory;
import com.autolocation.fleet.domain.model.VehicleStatus;
import com.autolocation.fleet.dto.VehicleDtos.*;
import com.autolocation.fleet.exception.ApiException;
import com.autolocation.fleet.repository.VehicleRepository;
import jakarta.persistence.criteria.Predicate;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.UUID;

@Service
public class VehicleService {

    private static final double EARTH_RADIUS_KM = 6371.0;

    private final VehicleRepository vehicleRepository;

    public VehicleService(VehicleRepository vehicleRepository) {
        this.vehicleRepository = vehicleRepository;
    }

    /**
     * Multi-criteria + geolocated vehicle search cached in Redis.
     */
    @Cacheable(
            value = "vehicleSearch",
            key = "T(java.util.Objects).hash(#category, #city, #maxPrice, #chauffeurAvailable, #query, #status, #lat, #lng, #radiusKm, #page, #size, #sortBy, #sortDir)"
    )
    @Transactional(readOnly = true)
    public VehiclePageResponse searchVehicles(
            VehicleCategory category,
            String city,
            BigDecimal maxPrice,
            Boolean chauffeurAvailable,
            String query,
            VehicleStatus status,
            Double lat,
            Double lng,
            Double radiusKm,
            int page,
            int size,
            String sortBy,
            String sortDir
    ) {
        int safeSize = Math.min(Math.max(size, 1), 100);
        int safePage = Math.max(page, 0);

        Specification<Vehicle> spec = buildSpecification(category, city, maxPrice, chauffeurAvailable, query, status);

        // If geolocation coordinates are provided, compute Haversine distance & filter by radius
        if (lat != null && lng != null) {
            List<VehicleResponse> matching = vehicleRepository.findAll(spec).stream()
                    .map(v -> {
                        double dist = haversineKm(lat, lng, v.getLatitude(), v.getLongitude());
                        double rounded = Math.round(dist * 10.0) / 10.0;
                        return toResponse(v, rounded);
                    })
                    .filter(v -> radiusKm == null || v.distanceKm() <= radiusKm)
                    .sorted(Comparator.comparingDouble(VehicleResponse::distanceKm))
                    .toList();

            int total = matching.size();
            int fromIndex = Math.min(safePage * safeSize, total);
            int toIndex = Math.min(fromIndex + safeSize, total);
            int totalPages = (int) Math.ceil((double) total / safeSize);

            return new VehiclePageResponse(
                    matching.subList(fromIndex, toIndex),
                    total,
                    totalPages,
                    safePage,
                    safeSize
            );
        }

        String safeSortField = switch (sortBy != null ? sortBy : "dailyPrice") {
            case "modelYear", "brand", "mileageKm", "createdAt" -> sortBy;
            default -> "dailyPrice";
        };
        Sort.Direction direction = "desc".equalsIgnoreCase(sortDir) ? Sort.Direction.DESC : Sort.Direction.ASC;
        Pageable pageable = PageRequest.of(safePage, safeSize, Sort.by(direction, safeSortField));

        Page<Vehicle> resultPage = vehicleRepository.findAll(spec, pageable);
        List<VehicleResponse> content = resultPage.getContent().stream()
                .map(v -> toResponse(v, null))
                .toList();

        return new VehiclePageResponse(
                content,
                resultPage.getTotalElements(),
                resultPage.getTotalPages(),
                resultPage.getNumber(),
                resultPage.getSize()
        );
    }

    @Cacheable(value = "vehicleById", key = "#id")
    @Transactional(readOnly = true)
    public VehicleResponse getVehicleById(UUID id) {
        Vehicle vehicle = vehicleRepository.findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Vehicle not found"));
        return toResponse(vehicle, null);
    }

    @CacheEvict(value = {"vehicleSearch", "vehicleById"}, allEntries = true)
    @Transactional
    public VehicleResponse createVehicle(CreateVehicleRequest request) {
        String normalizedPlate = request.licensePlate().trim().toUpperCase();
        if (vehicleRepository.existsByLicensePlateIgnoreCase(normalizedPlate)) {
            throw new ApiException(HttpStatus.CONFLICT, "A vehicle with this license plate already exists");
        }

        Vehicle vehicle = new Vehicle();
        vehicle.setBrand(request.brand().trim());
        vehicle.setModel(request.model().trim());
        vehicle.setModelYear(request.modelYear());
        vehicle.setLicensePlate(normalizedPlate);
        vehicle.setCategory(request.category());
        vehicle.setTransmission(request.transmission());
        vehicle.setFuelType(request.fuelType());
        vehicle.setSeats(request.seats());
        vehicle.setDailyPrice(request.dailyPrice());
        vehicle.setChauffeurAvailable(request.chauffeurAvailable());
        vehicle.setCity(request.city().trim());
        vehicle.setLatitude(request.latitude());
        vehicle.setLongitude(request.longitude());
        vehicle.setMileageKm(request.mileageKm());
        vehicle.setStatus(VehicleStatus.AVAILABLE);
        vehicle.setImageUrl(request.imageUrl());

        return toResponse(vehicleRepository.save(vehicle), null);
    }

    @CacheEvict(value = {"vehicleSearch", "vehicleById"}, allEntries = true)
    @Transactional
    public VehicleResponse updateStatus(UUID id, VehicleStatus status) {
        Vehicle vehicle = vehicleRepository.findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Vehicle not found"));
        vehicle.setStatus(status);
        return toResponse(vehicleRepository.save(vehicle), null);
    }

    @Transactional(readOnly = true)
    public FleetStatsResponse getFleetStats() {
        return new FleetStatsResponse(
                vehicleRepository.count(),
                vehicleRepository.countByStatus(VehicleStatus.AVAILABLE),
                vehicleRepository.countByStatus(VehicleStatus.RENTED),
                vehicleRepository.countByStatus(VehicleStatus.MAINTENANCE)
        );
    }

    private Specification<Vehicle> buildSpecification(
            VehicleCategory category,
            String city,
            BigDecimal maxPrice,
            Boolean chauffeurAvailable,
            String query,
            VehicleStatus status
    ) {
        return (root, cq, cb) -> {
            List<Predicate> predicates = new ArrayList<>();

            VehicleStatus effectiveStatus = status != null ? status : VehicleStatus.AVAILABLE;
            predicates.add(cb.equal(root.get("status"), effectiveStatus));

            if (category != null) {
                predicates.add(cb.equal(root.get("category"), category));
            }
            if (city != null && !city.isBlank()) {
                predicates.add(cb.like(cb.lower(root.get("city")), "%" + city.trim().toLowerCase() + "%"));
            }
            if (maxPrice != null) {
                predicates.add(cb.lessThanOrEqualTo(root.get("dailyPrice"), maxPrice));
            }
            if (chauffeurAvailable != null) {
                predicates.add(cb.equal(root.get("chauffeurAvailable"), chauffeurAvailable));
            }
            if (query != null && !query.isBlank()) {
                String pattern = "%" + query.trim().toLowerCase() + "%";
                predicates.add(cb.or(
                        cb.like(cb.lower(root.get("brand")), pattern),
                        cb.like(cb.lower(root.get("model")), pattern),
                        cb.like(cb.lower(root.get("city")), pattern)
                ));
            }

            return cb.and(predicates.toArray(new Predicate[0]));
        };
    }

    public static double haversineKm(double lat1, double lon1, double lat2, double lon2) {
        double dLat = Math.toRadians(lat2 - lat1);
        double dLon = Math.toRadians(lon2 - lon1);
        double a = Math.sin(dLat / 2) * Math.sin(dLat / 2)
                + Math.cos(Math.toRadians(lat1)) * Math.cos(Math.toRadians(lat2))
                * Math.sin(dLon / 2) * Math.sin(dLon / 2);
        double c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
        return EARTH_RADIUS_KM * c;
    }

    private VehicleResponse toResponse(Vehicle v, Double distanceKm) {
        return new VehicleResponse(
                v.getId(),
                v.getBrand(),
                v.getModel(),
                v.getModelYear(),
                v.getLicensePlate(),
                v.getCategory(),
                v.getTransmission(),
                v.getFuelType(),
                v.getSeats(),
                v.getDailyPrice(),
                v.isChauffeurAvailable(),
                v.getCity(),
                v.getLatitude(),
                v.getLongitude(),
                v.getMileageKm(),
                v.getStatus(),
                v.getImageUrl(),
                distanceKm
        );
    }
}
