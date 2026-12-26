# DEVMOB-AutoLocation

> **Multi-platform Vehicle Rental Platform (With & Without Chauffeur)**  
> Academic Project (`DEVMOB-ApcPedagogie-23`) — Delivered over 2 weeks (Dec 16 – Dec 30, 2026) using **Scrumban + 4 Vertical Increments**.

## Architecture Overview

| Layer | Technology | Path |
| :--- | :--- | :--- |
| **Mobile App (Client + Chauffeur)** | Flutter 3.x, Dart 3.x, BLoC, Clean Architecture | `mobile_flutter/` |
| **Admin Web Dashboard** | Angular 16+, TypeScript, Angular Material | `admin_angular/` |
| **Backend Microservices** | Spring Boot 3.x, Java 17 (5 services + API Gateway) | `backend/` |
| **Infrastructure & DevOps** | Docker Compose, PostgreSQL 16, Redis 7, Apache Kafka, GitHub Actions | `infra/`, `.github/` |
| **Documentation (Section 12)** | OpenAPI 3.0, Design System, User Manual, Security & PRA Reports | `docs/` |

### Backend Microservices Topology
1. `api-gateway` — Routing, CORS, JWT validation, aggregated OpenAPI/Swagger UI (Port `8080`)
2. `user-service` — Auth/JWT, RBAC, KYC/Driver License check (`verifierPermis`), RGPD export/erasure
3. `fleet-service` — Vehicles, geolocated search + Redis caching, maintenance scheduling & geofencing
4. `booking-service` — Availability checks, dynamic pricing, booking lifecycle, Kafka producer, operational analytics
5. `payment-notification-service` — Stripe Test Mode payments + caution hold, digital receipts, Kafka alert consumer

## 4 Vertical Increments Roadmap (Dec 16 – Dec 30, 2026)

- **Increment 1 (Days 1–3, `v0.1-inc1`)**: Docker infra + API Gateway + Auth/RBAC + Fleet search (1,000+ vehicles) + Runnable Flutter Login & Search slice
- **Increment 2 (Days 4–7, `v0.2-inc2`)**: Booking + Stripe Test payment + Kafka events + Full 7-screen Flutter Client App
- **Increment 3 (Days 8–10, `v0.3-inc3`)**: Maintenance & Analytics APIs + Angular Admin Dashboard + Flutter Chauffeur Mode
- **Increment 4 (Days 11–14, `v1.0-final`)**: AI Dynamic Pricing & Recommendations, Offline Mode, Automated + `k6` Load Tests (`< 500ms`), Production Docker & Full Section 12 Documentation

## Quick Start (Infrastructure)

```bash
# 1. Copy environment template
cp infra/.env.example infra/.env

# 2. Start PostgreSQL, Redis, Kafka, and pgAdmin
docker compose -f infra/docker-compose.yml up -d
```

See [docs/README.md](docs/README.md) for architecture diagrams, OpenAPI conventions, and the Design System.
