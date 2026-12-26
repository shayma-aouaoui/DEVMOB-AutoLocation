# Automated Testing & CI/CD Report — DEVMOB-AutoLocation

> Section 12 Deliverable summarizing unit, integration, widget, static analysis, and CI/CD verification across all tiers.

---

## 1. Automated Test Suite Matrix

| Layer / Service | Framework | Test Scope & Key Assertions | Profile / Environment |
| :--- | :--- | :--- | :--- |
| **`api-gateway`** | JUnit 5 + `WebTestClient` | Public `/actuator/health` (`200 OK`); protected `/api/v1/users/me` without JWT (`401 UNAUTHORIZED` standard JSON envelope) | Spring Boot Random Port |
| **`user-service`** | JUnit 5 + `MockMvc` + H2 | Register/Login/Refresh JWT; `403` on self-registering as `ADMIN`; `401` unauthenticated; `403` RBAC on `CLIENT` listing users; KYC `verifierPermis` (valid vs. expired); RGPD export & erasure | `application-test.yml` (H2 PostgreSQL mode) |
| **`fleet-service`** | JUnit 5 + `MockMvc` + H2 | `403` RBAC on `CLIENT` create; `201` on `FLEET_MANAGER` create; multi-filter search; Haversine geolocated search (`distanceKm`); Maintenance schedule/alerts/complete (TND); GPS geofence breach (`insideZone=false`); AI Recommendations (`matchScore=100`, `TND`) | `application-test.yml` (H2 + `simple` cache) |
| **`booking-service`** | JUnit 5 + `MockMvc` + H2 | 7-day dynamic pricing (`0.90x` weekly discount + chauffeur fee); booking creation (`PENDING_PAYMENT`); overlapping date rejection (`409 CONFLICT`); confirm lifecycle; chauffeur missions; confirmed revenue KPIs (`TND`) | `application-test.yml` (H2 + Kafka disabled) |
| **`payment-notification-service`** | JUnit 5 + `MockMvc` + H2 | Stripe Test Mode PaymentIntent creation (`TND`); payment confirmation (`SUCCEEDED`); digital receipt generation (`totalAuthorized = rental + caution`); notification inbox & mark-as-read | `application-test.yml` (H2 + Stripe Test Simulator) |
| **`mobile_flutter`** | `flutter_test` + `flutter analyze` | **Test 1**: Full 7-screen Client flow in **TND** (Demo Login → LUXURY filter → Mercedes Detail → Stripe Checkout & Digital Receipt → Bookings `CONFIRMED` → Alerts → Profile `verifierPermis`). **Test 2**: Dual-role Chauffeur Mode (`AVAILABLE` → `ACCEPTED` → `IN_PROGRESS` → `COMPLETED` in TND). Static analysis: `0` issues. | Flutter `3.35.4` (Dart `3.9.2`) |
| **`admin_angular`** | Angular CLI Production Build | Strict TypeScript compilation (`strict: true`, `strictTemplates: true`) and production bundle optimization (`65.79 kB` gzipped) | Node 20 / Angular `18.2` |

---

## 2. Continuous Integration Pipeline (`.github/workflows/ci.yml`)

Every push to `main` automatically runs **4 parallel GitHub Actions jobs**:
1. **Validate Docker Compose**: Validates syntax of both `infra/docker-compose.yml` and `infra/docker-compose.prod.yml`.
2. **Backend Microservices (Java 17)**: Runs `mvn -f "$pom" -B test` across all 5 Spring Boot services.
3. **Flutter Mobile App**: Pinned to Flutter `3.35.4` — runs `flutter pub get`, `flutter analyze`, and `flutter test`.
4. **Angular Admin Web**: Node 20 — runs `npm ci` and `npm run build` (`--configuration production`).
