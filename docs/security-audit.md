# Security & RGPD Audit Report — DEVMOB-AutoLocation

> Section 12 Compliance Deliverable covering OWASP Top 10 controls, JWT/RBAC enforcement, Stripe PCI-DSS delegation, KYC (`verifierPermis`), and RGPD/GDPR rights.

---

## 1. Authentication & Authorization Controls

| Control | Implementation | Location |
| :--- | :--- | :--- |
| **Password Hashing** | `BCryptPasswordEncoder` (salted adaptive hash; plaintext never stored) | `backend/user-service/.../SecurityConfig.java` |
| **Stateless JWT** | HMAC-SHA signed `ACCESS` (24h) + `REFRESH` (7d) tokens with explicit `type` claim separation | `backend/user-service/.../JwtService.java` |
| **Edge Validation & Anti-Spoofing** | API Gateway validates Bearer JWT on protected routes and **strips any incoming client `X-User-*` headers** before injecting verified `X-User-Id`, `X-User-Email`, `X-User-Role` | `backend/api-gateway/.../JwtAuthenticationGlobalFilter.java` |
| **RBAC Enforcement** | `@EnableMethodSecurity` + `@PreAuthorize("hasAnyRole('ADMIN', 'FLEET_MANAGER')")`; self-registration strictly blocks `ADMIN` and `FLEET_MANAGER` roles (`403 FORBIDDEN`) | `AuthService.java`, `UserController.java`, `VehicleController.java` |
| **CORS Policy** | Scoped to explicit local/emulator origin patterns (`localhost:*`, `127.0.0.1:*`, `10.0.2.2:*`) | `backend/api-gateway/.../application.yml` |

---

## 2. OWASP Top 10 Mitigation Summary

- **A01 Broken Access Control**: Enforced at both Gateway edge and service method level (`@PreAuthorize` + role checks). Verified via integration tests (`CLIENT` → `403` on admin/fleet write endpoints).
- **A02 Cryptographic Failures**: BCrypt password hashing; secrets externalized via `.env` (`.gitignore` excludes `.env`, `*.jks`, `*.p12`, `*.pem`).
- **A03 Injection**: All database queries use Spring Data JPA parameterized queries and `CriteriaBuilder` Specifications—zero raw string SQL concatenation.
- **A04 Insecure Design**: Double-booking prevented via atomic overlap query (`409 CONFLICT`); driver eligibility enforced via `verifierPermis`.
- **A07 Identification & Authentication Failures**: Strict Jakarta Bean Validation (`@Email`, `@Size(min=8)`), uniform `401 UNAUTHORIZED` error messages preventing account enumeration.
- **PCI-DSS Scope Reduction**: Card data is delegated to **Stripe Test Mode** (`PaymentIntent`); raw PAN/CVC numbers are never persisted in `payment_schema`.

---

## 3. RGPD / GDPR Compliance Matrix

| Article | Right | Endpoint | Behavior |
| :--- | :--- | :--- | :--- |
| **Art. 15 & 20** | Right of Access & Data Portability | `GET /api/v1/users/me/export` | Returns structured JSON export of user profile and driver license metadata |
| **Art. 17** | Right to Erasure ("Right to be Forgotten") | `DELETE /api/v1/users/me` | Anonymizes email (`deleted-<uuid>@anonymized.local`), clears name/phone/password, deletes `DriverLicense`, sets `active=false` and `deletedAt`, while preserving referential integrity for financial records |
| **Data Minimization** | Schema Isolation | `init-schemas.sql` | Each microservice accesses only its dedicated PostgreSQL schema |

---

## 4. Production Hardening Checklist (Pre-Go-Live)
- Replace default `JWT_SECRET` in `infra/.env` with a 256-bit cryptographically random key.
- Terminate TLS 1.3 (HTTPS) at reverse proxy / load balancer in front of `api-gateway:8080` and `admin-web:4200`.
- Enable Stripe webhook signature verification (`Stripe-Signature` header) when transitioning from Test Mode to Live Mode.
