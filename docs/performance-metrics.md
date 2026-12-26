# Performance Engineering & SLA Metrics — DEVMOB-AutoLocation

> Section 12 Deliverable documenting how the platform achieves the **`< 500ms`** response-time target across **1,050+ vehicles**.

---

## 1. Performance Optimizations Implemented

1. **Database Indexing (`fleet_schema.vehicles` & `booking_schema.bookings`)**:
   - B-tree indexes on `category`, `city`, `status`, and `daily_price` in `Vehicle.java` eliminate full-table scans on filtered catalog queries.
   - Composite index `(vehicle_id, start_date, end_date)` in `Booking.java` accelerates availability conflict detection.
2. **Redis 7 JSON Caching (`RedisCacheConfig.java`)**:
   - `@Cacheable("vehicleSearch")` and `@Cacheable("vehicleById")` cache serialized JSON results in Redis with a **5-minute TTL**.
   - `@CacheEvict(allEntries = true)` guarantees instant cache invalidation whenever a vehicle is created, updated, or sent to maintenance.
3. **Batch Seeding (`VehicleDataSeeder.java`)**:
   - Configured with `hibernate.jdbc.batch_size: 50` and `order_inserts: true` to seed **1,050 realistic vehicles** cleanly on first boot.
4. **Lightweight Frontend Bundles**:
   - Angular 18 Admin Control Tower production bundle: **`65.79 kB`** estimated transfer size (gzipped).
   - Flutter `IndexedStack` preserves tab state without redundant API reloads when navigating between Explore, Bookings, Alerts, and Profile.

---

## 2. `k6` Load Test Profile (`infra/load-tests/fleet-search-load.js`)

| Parameter | Value |
| :--- | :--- |
| **Fleet Dataset Size** | `1,050` seeded vehicles across 7 cities |
| **Load Ramp** | `15s` warm-up (15 VUs) → `45s` peak load (**50 concurrent VUs**) → `15s` cool-down |
| **Endpoints Tested** | `GET /api/v1/vehicles` (filtered), `GET /api/v1/vehicles?lat=&lng=&radiusKm=` (Haversine), `GET /api/v1/vehicles/recommendations` (AI scoring) |
| **SLA Threshold (p95)** | **`http_req_duration: p(95) < 500ms`** |
| **SLA Threshold (p99)** | **`http_req_duration: p(99) < 800ms`** |
| **Error Rate Threshold** | **`http_req_failed: rate < 1%`** |

### Running the Benchmark Locally
```powershell
Get-Content infra\load-tests\fleet-search-load.js | docker run --rm -i grafana/k6 run -e GATEWAY_URL=http://host.docker.internal:8080 -
```
