# Design System & Brand Guide — DEVMOB-AutoLocation

Derived directly from Section 6 (*Design et Expérience Utilisateur*) of the specification:
- **Style**: Modern, professional, inspired by premium automotive interfaces
- **Palette**: Deep Automotive Blue & Obsidian Black with Electric Emerald Green accents
- **Typography**: `Roboto` (body/UI readability) + `Inter` (headings, prices, KPI numbers)
- **Motion**: Smooth transitions (200–300ms ease-out) and immediate micro-interaction feedback

---

## 1. Color Tokens

| Role | Name | Hex | Usage |
| :--- | :--- | :--- | :--- |
| **Primary** | Automotive Navy | `#0D47A1` | Primary brand buttons, active tabs, key highlights |
| **Primary Light** | Electric Cobalt | `#1E88E5` | Hover/pressed states, links, map clusters |
| **Background Dark** | Obsidian Carbon | `#0B0F17` | Main dark-mode canvas, automotive dashboard backdrop |
| **Surface Dark** | Slate Graphite | `#141B29` | Vehicle cards, bottom sheets, modals |
| **Background Light** | Clean Mist | `#F4F6FA` | Light-mode canvas (Admin & optional Mobile light mode) |
| **Surface Light** | Pure White | `#FFFFFF` | Cards, inputs, tables |
| **Accent / Success** | Emerald Drive | `#10B981` | Available status badges, confirmed bookings, "Book Now" CTA highlight |
| **Warning** | Amber Alert | `#F59E0B` | Upcoming maintenance, pending KYC verification |
| **Danger / Error** | Crimson Brake | `#EF4444` | Incidents, cancelled bookings, blocked/restricted license |
| **Text Primary (Dark)** | Ice White | `#F8FAFC` | Headings and primary copy on dark surfaces |
| **Text Secondary** | Cool Silver | `#94A3B8` | Metadata (fuel type, seats, km distance) |

---

## 2. Typography Scale

| Style | Font Family | Size / Weight | Usage |
| :--- | :--- | :--- | :--- |
| `Display / Price` | Inter | `28px / Bold (700)` | Daily vehicle price, KPI hero numbers |
| `Headline` | Inter | `20px / SemiBold (600)` | Screen titles, vehicle model name |
| `Title` | Inter | `16px / SemiBold (600)` | Section headers, card titles |
| `Body` | Roboto | `14px / Regular (400)` | Descriptions, terms, booking summary |
| `Caption / Badge` | Roboto | `12px / Medium (500)` | Fuel/transmission chips, status pills |

---

## 3. Component & Layout Tokens
- **Border Radius**: Cards `16px`, Buttons & Inputs `12px`, Status Chips `999px` (pill)
- **Spacing Grid**: 4px base (`8px`, `12px`, `16px`, `24px`, `32px`)
- **Touch Targets**: Minimum `48x48dp` for mobile accessibility (especially in Chauffeur Driving Mode)

---

## 4. Navigation Architecture (Spec Page 5)
- **Flutter Client BottomNavigationBar**: `Explorer` · `Mes résas` · `Carte` · `Assistance` · `Profil`
- **Flutter Chauffeur BottomNavigationBar**: `Missions` · `Stats` · `Messages` · `Revenus` · `Profil`
- **Angular Admin Sidebar**: `Dashboard` · `Flotte` · `Maintenances` · `Réservations & Finances` · `Utilisateurs (KYC)`
