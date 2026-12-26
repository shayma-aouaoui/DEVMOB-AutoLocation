# Infrastructure & DevOps (`infra/`)

- `docker-compose.yml` — Local infrastructure stack (PostgreSQL 16, Redis 7, Apache Kafka KRaft, pgAdmin)
- `postgres/init-schemas.sql` — Automatic schema creation per microservice (`user_db`, `fleet_db`, `booking_db`, `payment_db`)
- `.env.example` — Template environment variables (copy to `.env` before running Docker)
- `load-tests/` — `k6` performance scripts (`< 500ms` target on 1,000+ vehicles) *(Day 12)*
