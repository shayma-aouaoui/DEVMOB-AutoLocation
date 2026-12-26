# OpenAPI 3.0 & API Conventions — DEVMOB-AutoLocation

All Spring Boot microservices expose OpenAPI 3.0 documentation via `springdoc-openapi-starter-webmvc-ui`, aggregated through the **API Gateway** at:
- `http://localhost:8080/swagger-ui.html`

## 1. URL Routing Structure (Through API Gateway `:8080`)

| Service | Base Path | Responsibilities |
| :--- | :--- | :--- |
| `user-service` | `/api/v1/auth/**`, `/api/v1/users/**` | Register, Login, JWT refresh, RBAC, KYC/license verification, RGPD export/delete |
| `fleet-service` | `/api/v1/vehicles/**`, `/api/v1/maintenance/**` | Geolocated search, vehicle CRUD, availability, maintenance alerts, geofencing |
| `booking-service` | `/api/v1/bookings/**`, `/api/v1/analytics/**` | Cost estimation, dynamic pricing, booking lifecycle, chauffeur missions, KPIs |
| `payment-notification-service` | `/api/v1/payments/**`, `/api/v1/notifications/**` | Stripe Test Mode PaymentIntent, caution hold, digital receipts, user alerts |

## 2. Authentication & Security Headers
- Every protected endpoint requires: `Authorization: Bearer <JWT_ACCESS_TOKEN>`
- Roles encoded in JWT claim `role`: `CLIENT`, `CHAUFFEUR`, `FLEET_MANAGER`, `ADMIN`

## 3. Standard Error Response Envelope
```json
{
  "timestamp": "2026-12-16T21:30:00Z",
  "status": 400,
  "error": "BAD_REQUEST",
  "message": "Driver license is expired or restricted",
  "path": "/api/v1/bookings"
}
```

## 4. Pagination Format
List endpoints (such as `GET /api/v1/vehicles`) accept `?page=0&size=20&sort=prixJour,asc` and return Spring `Page<T>` metadata (`content`, `totalElements`, `totalPages`, `number`, `size`).

## 5. Kafka Event Naming Convention
- Topic format: `autolocation.<domain>.<event>` (e.g., `autolocation.booking.created`, `autolocation.booking.confirmed`, `autolocation.payment.succeeded`, `autolocation.maintenance.due`).
- All payloads are JSON with `eventId`, `occurredAt`, `correlationId`, and `data`.
