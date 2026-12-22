package com.autolocation.booking.service;

import com.autolocation.booking.domain.model.Booking;
import com.autolocation.booking.domain.model.BookingStatus;
import com.autolocation.booking.dto.BookingDtos.*;
import com.autolocation.booking.exception.ApiException;
import com.autolocation.booking.messaging.BookingEventPublisher;
import com.autolocation.booking.repository.BookingRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.UUID;

@Service
public class BookingService {

    private static final List<BookingStatus> BLOCKING_STATUSES = List.of(
            BookingStatus.PENDING_PAYMENT,
            BookingStatus.CONFIRMED,
            BookingStatus.ACTIVE
    );

    private final BookingRepository bookingRepository;
    private final DynamicPricingService pricingService;
    private final BookingEventPublisher eventPublisher;

    public BookingService(
            BookingRepository bookingRepository,
            DynamicPricingService pricingService,
            BookingEventPublisher eventPublisher
    ) {
        this.bookingRepository = bookingRepository;
        this.pricingService = pricingService;
        this.eventPublisher = eventPublisher;
    }

    public PriceEstimateResponse estimatePrice(PriceEstimateRequest request) {
        return pricingService.estimate(
                request.baseDailyPrice(),
                request.startDate(),
                request.endDate(),
                request.withChauffeur()
        );
    }

    @Transactional
    public BookingResponse createBooking(UUID userId, CreateBookingRequest request) {
        PriceEstimateResponse quote = pricingService.estimate(
                request.baseDailyPrice(),
                request.startDate(),
                request.endDate(),
                request.withChauffeur()
        );

        boolean conflict = bookingRepository.existsOverlappingBooking(
                request.vehicleId(),
                request.startDate(),
                request.endDate(),
                BLOCKING_STATUSES
        );
        if (conflict) {
            throw new ApiException(HttpStatus.CONFLICT, "Vehicle is already reserved for the selected dates");
        }

        Booking booking = new Booking();
        booking.setUserId(userId);
        booking.setVehicleId(request.vehicleId());
        booking.setWithChauffeur(request.withChauffeur());
        booking.setStartDate(request.startDate());
        booking.setEndDate(request.endDate());
        booking.setPickupCity(request.pickupCity().trim());
        booking.setDropoffCity(request.dropoffCity().trim());
        booking.setBaseDailyPrice(quote.baseDailyPrice());
        booking.setChauffeurFee(quote.chauffeurFee());
        booking.setDynamicMultiplier(quote.dynamicMultiplier());
        booking.setTotalAmount(quote.totalAmount());
        booking.setCautionAmount(quote.cautionAmount());
        booking.setCurrency(quote.currency());
        booking.setStatus(BookingStatus.PENDING_PAYMENT);

        Booking saved = bookingRepository.save(booking);
        eventPublisher.publish(BookingEventPublisher.TOPIC_BOOKING_CREATED, saved);
        return toResponse(saved);
    }

    @Transactional(readOnly = true)
    public List<BookingResponse> getUserBookings(UUID userId) {
        return bookingRepository.findByUserIdOrderByCreatedAtDesc(userId).stream()
                .map(this::toResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public BookingResponse getById(UUID bookingId) {
        return toResponse(findBooking(bookingId));
    }

    @Transactional
    public BookingResponse confirmBooking(UUID bookingId) {
        Booking booking = findBooking(bookingId);
        if (booking.getStatus() == BookingStatus.CANCELLED) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Cannot confirm a cancelled booking");
        }
        booking.setStatus(BookingStatus.CONFIRMED);
        Booking saved = bookingRepository.save(booking);
        eventPublisher.publish(BookingEventPublisher.TOPIC_BOOKING_CONFIRMED, saved);
        return toResponse(saved);
    }

    @Transactional
    public BookingResponse cancelBooking(UUID bookingId) {
        Booking booking = findBooking(bookingId);
        if (booking.getStatus() == BookingStatus.COMPLETED) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Cannot cancel a completed booking");
        }
        booking.setStatus(BookingStatus.CANCELLED);
        Booking saved = bookingRepository.save(booking);
        eventPublisher.publish(BookingEventPublisher.TOPIC_BOOKING_CANCELLED, saved);
        return toResponse(saved);
    }

    @Transactional(readOnly = true)
    public List<BookingResponse> getChauffeurMissions() {
        return bookingRepository.findByWithChauffeurTrueAndStatusInOrderByStartDateAsc(
                        List.of(BookingStatus.CONFIRMED, BookingStatus.ACTIVE)
                ).stream()
                .map(this::toResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public BookingAnalyticsResponse getAnalytics() {
        return new BookingAnalyticsResponse(
                bookingRepository.count(),
                bookingRepository.countByStatus(BookingStatus.PENDING_PAYMENT),
                bookingRepository.countByStatus(BookingStatus.CONFIRMED),
                bookingRepository.countByStatus(BookingStatus.ACTIVE),
                bookingRepository.countByStatus(BookingStatus.COMPLETED),
                bookingRepository.countByStatus(BookingStatus.CANCELLED),
                bookingRepository.countByWithChauffeurTrue(),
                bookingRepository.sumConfirmedRevenue(),
                "TND"
        );
    }

    private Booking findBooking(UUID id) {
        return bookingRepository.findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Booking not found"));
    }

    private BookingResponse toResponse(Booking b) {
        long days = ChronoUnit.DAYS.between(b.getStartDate(), b.getEndDate()) + 1;
        return new BookingResponse(
                b.getId(),
                b.getUserId(),
                b.getVehicleId(),
                b.getChauffeurId(),
                b.isWithChauffeur(),
                b.getStartDate(),
                b.getEndDate(),
                days,
                b.getPickupCity(),
                b.getDropoffCity(),
                b.getBaseDailyPrice(),
                b.getChauffeurFee(),
                b.getDynamicMultiplier(),
                b.getTotalAmount(),
                b.getCautionAmount(),
                b.getCurrency(),
                b.getStatus(),
                b.getCreatedAt()
        );
    }
}
