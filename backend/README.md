# Backend Microservices (`backend/`)

Spring Boot 3.x + Java 17 microservices behind a Spring Cloud API Gateway:
- `api-gateway/` — Edge router, CORS, JWT validation filter, centralized Swagger/OpenAPI UI (`:8080`)
- `user-service/` — Authentication (JWT access + refresh), RBAC, KYC/driver license verification (`verifierPermis`), RGPD export & erasure (`:8081`)
- `fleet-service/` — Vehicles, geolocated search + Redis cache, 1,000+ seeder, maintenance & geofencing (`:8082`) *(Day 3)*
- `booking-service/` — Availability, dynamic pricing, bookings, Kafka producer, KPI analytics (`:8083`) *(Increment 2)*
- `payment-notification-service/` — Stripe Test Mode, caution hold, receipts, Kafka consumer (`:8084`) *(Increment 2)*

## Running & Testing Locally (Java 17+)

1. Start the infrastructure stack:
   ```bash
   docker compose -f infra/docker-compose.yml up -d
   ```
2. Run unit & integration tests (uses in-memory H2 for `user-service`, no DB required):
   ```bash
   mvn -f backend/api-gateway/pom.xml test
   mvn -f backend/user-service/pom.xml test
   ```
3. Start services locally:
   ```bash
   mvn -f backend/user-service/pom.xml spring-boot:run
   mvn -f backend/api-gateway/pom.xml spring-boot:run
   ```
4. Open centralized Swagger UI at: `http://localhost:8080/swagger-ui.html`
