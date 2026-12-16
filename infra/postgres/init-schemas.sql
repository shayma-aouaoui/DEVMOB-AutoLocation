-- ============================================================================
-- DEVMOB-AutoLocation — Microservice Schema Isolation
-- Executed automatically by PostgreSQL on first container initialization.
-- Each microservice connects ONLY to its own schema (Database-per-Service pattern).
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS user_schema;
CREATE SCHEMA IF NOT EXISTS fleet_schema;
CREATE SCHEMA IF NOT EXISTS booking_schema;
CREATE SCHEMA IF NOT EXISTS payment_schema;

-- Useful extension for UUID generation and geospatial distance calculations
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "cube";
CREATE EXTENSION IF NOT EXISTS "earthdistance";
