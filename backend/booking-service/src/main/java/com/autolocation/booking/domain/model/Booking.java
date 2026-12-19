package com.autolocation.booking.domain.model;

import jakarta.persistence.*;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

@Entity
@Table(
        name = "bookings",
        indexes = {
                @Index(name = "idx_bookings_user_id", columnList = "user_id"),
                @Index(name = "idx_bookings_vehicle_dates", columnList = "vehicle_id,start_date,end_date"),
                @Index(name = "idx_bookings_status", columnList = "status")
        }
)
public class Booking {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @Column(name = "user_id", nullable = false)
    private UUID userId;

    @Column(name = "vehicle_id", nullable = false)
    private UUID vehicleId;

    @Column(name = "chauffeur_id")
    private UUID chauffeurId;

    @Column(name = "with_chauffeur", nullable = false)
    private boolean withChauffeur;

    @Column(name = "start_date", nullable = false)
    private LocalDate startDate;

    @Column(name = "end_date", nullable = false)
    private LocalDate endDate;

    @Column(name = "pickup_city", nullable = false, length = 80)
    private String pickupCity;

    @Column(name = "dropoff_city", nullable = false, length = 80)
    private String dropoffCity;

    @Column(name = "base_daily_price", nullable = false, precision = 10, scale = 2)
    private BigDecimal baseDailyPrice;

    @Column(name = "chauffeur_fee", nullable = false, precision = 10, scale = 2)
    private BigDecimal chauffeurFee;

    @Column(name = "dynamic_multiplier", nullable = false, precision = 5, scale = 2)
    private BigDecimal dynamicMultiplier;

    @Column(name = "total_amount", nullable = false, precision = 10, scale = 2)
    private BigDecimal totalAmount;

    @Column(name = "caution_amount", nullable = false, precision = 10, scale = 2)
    private BigDecimal cautionAmount;

    @Column(nullable = false, length = 10)
    private String currency = "EUR";

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 25)
    private BookingStatus status = BookingStatus.PENDING_PAYMENT;

    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt;

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt;

    @PrePersist
    void onCreate() {
        Instant now = Instant.now();
        this.createdAt = now;
        this.updatedAt = now;
    }

    @PreUpdate
    void onUpdate() {
        this.updatedAt = Instant.now();
    }

    public UUID getId() { return id; }
    public void setId(UUID id) { this.id = id; }

    public UUID getUserId() { return userId; }
    public void setUserId(UUID userId) { this.userId = userId; }

    public UUID getVehicleId() { return vehicleId; }
    public void setVehicleId(UUID vehicleId) { this.vehicleId = vehicleId; }

    public UUID getChauffeurId() { return chauffeurId; }
    public void setChauffeurId(UUID chauffeurId) { this.chauffeurId = chauffeurId; }

    public boolean isWithChauffeur() { return withChauffeur; }
    public void setWithChauffeur(boolean withChauffeur) { this.withChauffeur = withChauffeur; }

    public LocalDate getStartDate() { return startDate; }
    public void setStartDate(LocalDate startDate) { this.startDate = startDate; }

    public LocalDate getEndDate() { return endDate; }
    public void setEndDate(LocalDate endDate) { this.endDate = endDate; }

    public String getPickupCity() { return pickupCity; }
    public void setPickupCity(String pickupCity) { this.pickupCity = pickupCity; }

    public String getDropoffCity() { return dropoffCity; }
    public void setDropoffCity(String dropoffCity) { this.dropoffCity = dropoffCity; }

    public BigDecimal getBaseDailyPrice() { return baseDailyPrice; }
    public void setBaseDailyPrice(BigDecimal baseDailyPrice) { this.baseDailyPrice = baseDailyPrice; }

    public BigDecimal getChauffeurFee() { return chauffeurFee; }
    public void setChauffeurFee(BigDecimal chauffeurFee) { this.chauffeurFee = chauffeurFee; }

    public BigDecimal getDynamicMultiplier() { return dynamicMultiplier; }
    public void setDynamicMultiplier(BigDecimal dynamicMultiplier) { this.dynamicMultiplier = dynamicMultiplier; }

    public BigDecimal getTotalAmount() { return totalAmount; }
    public void setTotalAmount(BigDecimal totalAmount) { this.totalAmount = totalAmount; }

    public BigDecimal getCautionAmount() { return cautionAmount; }
    public void setCautionAmount(BigDecimal cautionAmount) { this.cautionAmount = cautionAmount; }

    public String getCurrency() { return currency; }
    public void setCurrency(String currency) { this.currency = currency; }

    public BookingStatus getStatus() { return status; }
    public void setStatus(BookingStatus status) { this.status = status; }

    public Instant getCreatedAt() { return createdAt; }
    public Instant getUpdatedAt() { return updatedAt; }
}
