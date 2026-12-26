# Technical Architecture — DEVMOB-AutoLocation

> **Project**: Multi-platform Vehicle Rental Platform (With & Without Chauffeur)  
> **Version**: `v1.0-final` (Currency: **TND** — Tunisian Dinar)  
> **Methodology**: Scrumban with 4 Vertical Increments (`v0.1-inc1` → `v1.0-final`)

---

## 1. System Topology (Microservices & Clients)

```mermaid
flowchart LR
    subgraph Clients
        FL["Flutter 3.x Mobile App<br/>(Client 7-Screen + Chauffeur Mode)"]
        NG["Angular 18 Admin Web<br/>(Control Tower :4200)"]
    end

    GW["API Gateway :8080<br/>(Spring Cloud Gateway + JWT Filter + Swagger UI)"]

    subgraph Microservices["Spring Boot 3.3.5 / Java 17 Microservices"]
        US["user-service :8081<br/>Auth, RBAC, KYC, RGPD"]
        FS["fleet-service :8082<br/>1,050+ Cars, Search, AI, Maintenance, Geofence"]
        BS["booking-service :8083<br/>Dynamic Pricing, Calendar, Analytics"]
        PS["payment-notification-service :8084<br/>Stripe Test Mode, Receipts, Alerts"]
    end

    subgraph Infrastructure["Docker Infrastructure (autolocation-net)"]
        PG[("PostgreSQL 16<br/>4 Isolated Schemas")]
        RD[("Redis 7<br/>5-min JSON Cache")]
        KF["Apache Kafka 3.8<br/>(KRaft Mode)"]
    end

    FL -->|HTTPS / REST| GW
    NG -->|HTTPS / REST| GW
    GW --> US
    GW --> FS
    GW --> BS
    GW --> PS

    US --> PG
    FS --> PG
    FS --> RD
    BS --> PG
    BS -->|Produce Events| KF
    PS --> PG
    KF -->|Consume Events| PS
    PS -->|Produce Payment Events| KF
```

---

## 2. Database-per-Service Architecture (PostgreSQL 16)

Each microservice owns an isolated schema inside PostgreSQL (`infra/postgres/init-schemas.sql`), eliminating cross-service table coupling:

```mermaid
erDiagram
    USERS {
        uuid id PK
        varchar email UK
        varchar password_hash
        varchar first_name
        varchar last_name
        varchar role
        boolean active
        timestamp deleted_at
    }
    DRIVER_LICENSES {
        uuid id PK
        uuid user_id FK
        varchar license_number UK
        varchar issuing_country
        varchar category
        date issue_date
        date expiry_date
        varchar status
    }
    VEHICLES {
        uuid id PK
        varchar brand
        varchar model
        int model_year
        varchar license_plate UK
        varchar category
        varchar fuel_type
        decimal daily_price
        boolean chauffeur_available
        varchar city
        double latitude
        double longitude
        int mileage_km
        varchar status
    }
    MAINTENANCE_RECORDS {
        uuid id PK
        uuid vehicle_id FK
        varchar type
        date scheduled_date
        decimal cost_tnd
        varchar status
    }
    BOOKINGS {
        uuid id PK
        uuid user_id
        uuid vehicle_id
        boolean with_chauffeur
        date start_date
        date end_date
        decimal dynamic_multiplier
        decimal total_amount
        decimal caution_amount
        varchar currency
        varchar status
    }
    PAYMENTS {
        uuid id PK
        uuid booking_id
        uuid user_id
        decimal amount
        decimal caution_amount
        varchar currency
        varchar stripe_payment_intent_id UK
        varchar receipt_number
        varchar status
    }
    NOTIFICATIONS {
        uuid id PK
        uuid user_id
        uuid booking_id
        varchar channel
        varchar title
        varchar message
        boolean is_read
    }

    USERS ||--o| DRIVER_LICENSES : "owns (user_schema)"
    VEHICLES ||--o{ MAINTENANCE_RECORDS : "serviced (fleet_schema)"
```

---

## 3. Event-Driven Architecture (Apache Kafka)

All domain events use the standardized JSON envelope (`eventId`, `eventType`, `occurredAt`, `correlationId`, `data`):

| Topic | Producer | Consumer | Trigger |
| :--- | :--- | :--- | :--- |
| `autolocation.booking.created` | `booking-service` | `payment-notification-service` | New `PENDING_PAYMENT` booking |
| `autolocation.booking.confirmed` | `booking-service` | `payment-notification-service` | Booking confirmed after payment |
| `autolocation.booking.cancelled` | `booking-service` | `payment-notification-service` | Booking cancelled by user/admin |
| `autolocation.payment.succeeded` | `payment-notification-service` | Analytics / Audit consumers | Stripe Test Mode payment confirmed |

```mermaid
sequenceDiagram
    participant App as Flutter App
    participant GW as API Gateway
    participant BS as booking-service
    participant KF as Apache Kafka
    participant PS as payment-notification-service

    App->>GW: POST /api/v1/bookings (Bearer JWT)
    GW->>BS: Forward + verified X-User-Id
    BS->>BS: Check overlap + Dynamic Pricing (TND)
    BS->>KF: Publish autolocation.booking.created
    BS-->>App: 201 Created (PENDING_PAYMENT)
    KF-->>PS: Consume booking.created
    PS->>PS: Store In-App Notification
    App->>GW: POST /api/v1/payments/intent & /confirm
    GW->>PS: Process Stripe Test Mode Payment
    PS->>KF: Publish autolocation.payment.succeeded
    PS-->>App: Digital Receipt (REC-2026-...)
```

---

## 4. Frontend Architectures

### Flutter 3.x Mobile App (`mobile_flutter/`)
- **Clean Architecture**: Strictly separated into `core/` (Dio + JWT interceptor), `domain/` (pure Dart entities & repository interfaces), `data/` (API implementations + offline Demo Mode fallback), and `presentation/` (BLoC + Material 3 automotive dark theme).
- **State Management**: `flutter_bloc` (`AuthBloc`, `VehicleSearchBloc`, `BookingBloc`, `NotificationBloc`, `ProfileBloc`, `ChauffeurBloc`) with immutable `Equatable` states.
- **Dual-Role Routing**: Single binary adapts automatically based on `session.user.role` (`CLIENT` → 4-tab `ClientHomeShell`; `CHAUFFEUR` → 3-tab `ChauffeurHomeShell`).

### Angular 18 Admin Web Dashboard (`admin_angular/`)
- **Standalone Components & Signals**: Reactive state using `signal()` and `computed()` (`filteredVehicles`, `availabilityPercent`).
- **4 Control Tower Views**: Operational Overview (TND KPIs), Fleet Management, Maintenance Alerts (`>= 60,000 km`), and real-time Haversine GPS Geofencing Validator.

---

## 5. Scrumban Delivery Roadmap

| Increment | Tag | Delivered Scope |
| :--- | :--- | :--- |
| **Increment 1** | `v0.1-inc1` | Docker Compose (Postgres/Redis/Kafka), CI/CD, API Gateway, User Service (JWT/RBAC/KYC/RGPD), Fleet Service (1,050+ seeder + Redis), Flutter Login & Search slice |
| **Increment 2** | `v0.2-inc2` | Booking Service (dynamic pricing + conflict checks + Kafka), Payment & Notification Service (Stripe Test Mode + receipts + Kafka), Full 7-screen Flutter Client App |
| **Increment 3** | `v0.3-inc3` | TND currency migration, Dual-Role Flutter Chauffeur Mode, Maintenance & GPS Geofencing APIs, Angular 18 Admin Control Tower |
| **Increment 4** | `v1.0-final` | AI Vehicle Recommendation Engine, `k6` `< 500ms` load test suite, full-stack production Docker Compose, complete Section 12 documentation |
