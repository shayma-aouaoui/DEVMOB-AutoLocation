# Disaster Recovery Plan (PRA — Plan de Reprise d'Activité)

> Section 12 Deliverable defining backup strategy, recovery objectives (**RPO / RTO**), and step-by-step restoration procedures for DEVMOB-AutoLocation.

---

## 1. Recovery Objectives

| Tier | Component | Target RPO | Target RTO | Persistence Mechanism |
| :--- | :--- | :--- | :--- | :--- |
| **Critical Data** | PostgreSQL 16 (4 schemas) | `<= 24 hours` (daily automated `pg_dump`; `<= 15 min` with WAL archiving in prod) | `<= 15 minutes` | Named Docker volume `postgres_data` + off-site SQL dumps |
| **Event Bus** | Apache Kafka 3.8 (KRaft) | `<= 5 minutes` | `<= 5 minutes` | Named Docker volume `kafka_data` |
| **Cache** | Redis 7 (AOF enabled) | Non-critical (ephemeral cache) | `<= 2 minutes` | `--appendonly yes` + automatic repopulation from PostgreSQL |
| **Compute** | 5 Spring Boot Microservices + Angular Nginx | `0` (stateless containers) | `<= 5 minutes` | Rebuilt/redeployed from Git tag (`v1.0-final`) via Docker Compose |

---

## 2. Backup Procedure (PostgreSQL)

Schedule daily compressed backups of all 4 schemas (`user_schema`, `fleet_schema`, `booking_schema`, `payment_schema`):
```bash
docker exec autolocation-postgres pg_dump -U autolocation_admin -Fc autolocation > backups/autolocation_$(date +%F).dump
```

---

## 3. Full Recovery Runbook (Cold Restore)

1. **Checkout verified release tag**:
   ```bash
   git checkout v1.0-final
   ```
2. **Recreate infrastructure volumes & start PostgreSQL, Redis, Kafka**:
   ```bash
   docker compose -f infra/docker-compose.yml up -d
   ```
3. **Restore PostgreSQL dump**:
   ```bash
   docker exec -i autolocation-postgres pg_restore -U autolocation_admin -d autolocation --clean --if-exists < backups/autolocation_YYYY-MM-DD.dump
   ```
4. **Start stateless application containers (5 Microservices + Angular Admin)**:
   ```bash
   docker compose -f infra/docker-compose.yml -f infra/docker-compose.prod.yml up -d --build
   ```
5. **Verify health endpoints**:
   - `GET http://localhost:8080/actuator/health` → `{"status":"UP"}`
   - `GET http://localhost:8080/api/v1/vehicles/stats` → confirms restored vehicle count
   - `GET http://localhost:4200` → confirms Angular Control Tower loads
