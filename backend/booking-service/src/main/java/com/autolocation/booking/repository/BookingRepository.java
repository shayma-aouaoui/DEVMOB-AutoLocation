package com.autolocation.booking.repository;

import com.autolocation.booking.domain.model.Booking;
import com.autolocation.booking.domain.model.BookingStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.Collection;
import java.util.List;
import java.util.UUID;

public interface BookingRepository extends JpaRepository<Booking, UUID> {

    List<Booking> findByUserIdOrderByCreatedAtDesc(UUID userId);

    List<Booking> findByWithChauffeurTrueAndStatusInOrderByStartDateAsc(Collection<BookingStatus> statuses);

    @Query("""
            SELECT COUNT(b) > 0 FROM Booking b
            WHERE b.vehicleId = :vehicleId
              AND b.status IN :blockingStatuses
              AND b.startDate <= :endDate
              AND b.endDate >= :startDate
            """)
    boolean existsOverlappingBooking(
            @Param("vehicleId") UUID vehicleId,
            @Param("startDate") LocalDate startDate,
            @Param("endDate") LocalDate endDate,
            @Param("blockingStatuses") Collection<BookingStatus> blockingStatuses
    );

    long countByStatus(BookingStatus status);

    long countByWithChauffeurTrue();

    @Query("SELECT COALESCE(SUM(b.totalAmount), 0) FROM Booking b WHERE b.status IN ('CONFIRMED', 'ACTIVE', 'COMPLETED')")
    BigDecimal sumConfirmedRevenue();
}
