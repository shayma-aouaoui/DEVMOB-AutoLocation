# Multi-Role User Manual — DEVMOB-AutoLocation

> Practical guide for **Clients**, **Chauffeurs**, **Fleet Managers**, and **Administrators** using DEVMOB-AutoLocation (Currency: **TND**).

---

## 1. Quick Start (Live Stack vs. Demo Mode)

### Option A — Instant Preview (Demo Mode, No Docker Required)
- **Mobile App (Flutter Web)**:
  ```powershell
  cd mobile_flutter
  flutter run -d chrome
  ```
  Tap **Explore Fleet (Client Demo)** or **Chauffeur Mode (Driver Demo)** on the login screen.
- **Admin Dashboard (Angular)**:
  ```powershell
  cd admin_angular
  npm start
  ```
  Open `http://localhost:4200` (automatically enters *Demo Data Mode* if the API Gateway is offline).

### Option B — Full Real-Time Stack (Docker Compose)
```powershell
Copy-Item infra\.env.example infra\.env
docker compose -f infra/docker-compose.yml -f infra/docker-compose.prod.yml up -d --build
```
- **API Gateway & Swagger UI**: `http://localhost:8080/swagger-ui.html`
- **Angular Admin Control Tower**: `http://localhost:4200`
- **Kafka UI**: `http://localhost:8090`
- **pgAdmin**: `http://localhost:5050`

---

## 2. Client Guide (7-Screen Flutter App)

1. **Sign In / Register (`LoginScreen`)**:
   - Create an account as `CLIENT` (minimum 8-character password) or use **Explore Fleet (Client Demo)**.
2. **Explore & Filter Fleet (`VehicleSearchScreen`)**:
   - Search by brand, model, or city (e.g., `Tesla`, `Tunis`, `Hammamet`).
   - Filter by category chips (`ELECTRIC`, `LUXURY`, `SUV`, `ECONOMY`, `VAN`) and toggle **With Chauffeur**.
   - All rates are displayed in **TND / day**.
3. **Configure Trip & Live Price Estimator (`VehicleDetailScreen`)**:
   - Select **Start** and **End** dates, **Pickup** and **Dropoff** cities, and optionally toggle **Include Professional Chauffeur (+45 TND/day)**.
   - Review the **Dynamic Price Breakdown** (weekend surge `+15%`, weekly discount `-10%`, 14+ day discount `-15%`, refundable caution hold `20%` / min `150 TND`).
4. **Stripe Test Mode Checkout & Digital Receipt (`CheckoutReceiptScreen`)**:
   - Review the itemized rental + caution hold summary and tap **Pay Now**.
   - Receive an instant **Digital Receipt (`REC-2026-...`)** with your Stripe Test PaymentIntent ID (`pi_test_...`).
5. **My Bookings (`Bookings` Tab)**:
   - View all `CONFIRMED`, `PENDING_PAYMENT`, or `CANCELLED` reservations, and tap **Cancel** on eligible trips.
6. **Notifications (`Alerts` Tab)**:
   - View real-time Kafka booking & payment alerts; tap any unread alert to mark it read and update the unread badge.
7. **Profile, KYC & RGPD (`Profile` Tab)**:
   - **KYC (`verifierPermis`)**: Enter your driver license number, country (`TN`/`FR`), and category (`B`/`D`), then tap **Submit & Verify License** to confirm eligibility.
   - **RGPD Art. 15/20**: Tap **Export My Personal Data** to inspect your JSON data export.
   - **RGPD Art. 17**: Tap **Erase My Account** to anonymize your account and sign out.

---

## 3. Chauffeur Guide (Dual-Role Mobile Cockpit)

When signed in with role **`CHAUFFEUR`** (or via **Chauffeur Mode (Driver Demo)**):
1. View live KPIs at the top: **Active/Total Missions**, **Completed Trips**, and **Earnings in TND**.
2. Manage assigned chauffeur trips through their 3-step lifecycle:
   - Tap **Accept Mission** (`AVAILABLE` → `ACCEPTED`)
   - Tap **Start Trip** (`ACCEPTED` → `IN_PROGRESS`)
   - Tap **Complete Trip** (`IN_PROGRESS` → `COMPLETED`)
3. Use the **Alerts** and **Profile** tabs to check notifications and maintain a valid Category `D` license.

---

## 4. Admin & Fleet Manager Guide (Angular Control Tower — `:4200`)

1. **Overview & KPIs**: Monitor total fleet (`1,050+` seeded vehicles), confirmed revenue in **TND**, chauffeur bookings, maintenance alert count, and fleet availability percentage.
2. **Fleet Management**: Search vehicles by brand, city, or license plate, and click **Service / Restore** to toggle vehicle availability.
3. **Maintenance Alerts**: Inspect all vehicles currently in `MAINTENANCE` or exceeding the **60,000 km** preventive inspection threshold.
4. **GPS Geofencing**: Select any vehicle, enter GPS coordinates (or click **Preset: Tunis Center** / **Preset: Djerba (Far)**), and run an instant Haversine geofence check (`INSIDE ZONE` vs `GEOFENCE BREACH`).
