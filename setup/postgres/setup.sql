-- =============================================================================
-- PostgreSQL Init Script — MedFlow
-- This script runs automatically via docker-entrypoint-initdb.d when the
-- postgres-app container starts for the first time.
--
-- Industry: Healthcare
-- =============================================================================

-- Enable useful extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- =============================================================================
-- Create application tables
-- =============================================================================

-- Patient_portal_accounts table
CREATE TABLE IF NOT EXISTS patient_portal_accounts (
    account_id SERIAL PRIMARY KEY,
    patient_id VARCHAR(50),
    email VARCHAR(255),
    full_name VARCHAR(255),
    phone VARCHAR(50),
    preferred_language VARCHAR(20),
    notifications_enabled BOOLEAN,
    last_login_at TIMESTAMP,
    created_at TIMESTAMP
);

-- Provider_directory table
CREATE TABLE IF NOT EXISTS provider_directory (
    directory_id SERIAL PRIMARY KEY,
    provider_id VARCHAR(50),
    display_name VARCHAR(255),
    accepting_patients BOOLEAN,
    bio TEXT,
    photo_url VARCHAR(500),
    updated_at TIMESTAMP
);

-- =============================================================================
-- Load seed data from CSV files (mounted at /seed_data/)
-- =============================================================================

COPY patient_portal_accounts
    FROM '/seed_data/patient_portal_accounts.csv'
    WITH (FORMAT csv, HEADER true, DELIMITER ',');

COPY provider_directory
    FROM '/seed_data/provider_directory.csv'
    WITH (FORMAT csv, HEADER true, DELIMITER ',');

-- =============================================================================
-- Verify
-- =============================================================================
DO $$
BEGIN
    RAISE NOTICE 'patient_portal_accounts: % rows', (SELECT count(*) FROM patient_portal_accounts);
END $$;
DO $$
BEGIN
    RAISE NOTICE 'provider_directory: % rows', (SELECT count(*) FROM provider_directory);
END $$;

-- =============================================================================
-- Grant access to the application user
-- =============================================================================
GRANT SELECT ON ALL TABLES IN SCHEMA public TO medflow_user;
GRANT USAGE ON ALL SEQUENCES IN SCHEMA public TO medflow_user;

-- Done — PostgreSQL app database is ready.
