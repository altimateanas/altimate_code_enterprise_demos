-- =============================================================================
-- DuckDB Setup Script — MedFlow
-- Creates the raw schema and loads CSV seed data for local development.
--
-- Usage: duckdb warehouses/medflow.duckdb < setup/duckdb/setup.sql
-- =============================================================================

-- Create raw schema for source data
CREATE SCHEMA IF NOT EXISTS raw;

-- =============================================================================
-- Load CSV seed data into raw tables
-- =============================================================================

-- Load patients
CREATE TABLE IF NOT EXISTS raw.patients AS
    SELECT * FROM read_csv_auto('seeds/patients.csv', header=true);

-- Load encounters
CREATE TABLE IF NOT EXISTS raw.encounters AS
    SELECT * FROM read_csv_auto('seeds/encounters.csv', header=true);

-- Load diagnoses
CREATE TABLE IF NOT EXISTS raw.diagnoses AS
    SELECT * FROM read_csv_auto('seeds/diagnoses.csv', header=true);

-- Load procedures
CREATE TABLE IF NOT EXISTS raw.procedures AS
    SELECT * FROM read_csv_auto('seeds/procedures.csv', header=true);

-- Load medications
CREATE TABLE IF NOT EXISTS raw.medications AS
    SELECT * FROM read_csv_auto('seeds/medications.csv', header=true);

-- Load lab_results
CREATE TABLE IF NOT EXISTS raw.lab_results AS
    SELECT * FROM read_csv_auto('seeds/lab_results.csv', header=true);

-- Load claims
CREATE TABLE IF NOT EXISTS raw.claims AS
    SELECT * FROM read_csv_auto('seeds/claims.csv', header=true);

-- Load providers
CREATE TABLE IF NOT EXISTS raw.providers AS
    SELECT * FROM read_csv_auto('seeds/providers.csv', header=true);

-- Load departments
CREATE TABLE IF NOT EXISTS raw.departments AS
    SELECT * FROM read_csv_auto('seeds/departments.csv', header=true);

-- =============================================================================
-- Verify row counts
-- =============================================================================
SELECT 'patients' as table_name, count(*) as row_count FROM raw.patients;
SELECT 'encounters' as table_name, count(*) as row_count FROM raw.encounters;
SELECT 'diagnoses' as table_name, count(*) as row_count FROM raw.diagnoses;
SELECT 'procedures' as table_name, count(*) as row_count FROM raw.procedures;
SELECT 'medications' as table_name, count(*) as row_count FROM raw.medications;
SELECT 'lab_results' as table_name, count(*) as row_count FROM raw.lab_results;
SELECT 'claims' as table_name, count(*) as row_count FROM raw.claims;
SELECT 'providers' as table_name, count(*) as row_count FROM raw.providers;
SELECT 'departments' as table_name, count(*) as row_count FROM raw.departments;

-- =============================================================================
-- Create additional schemas for dbt output
-- =============================================================================
CREATE SCHEMA IF NOT EXISTS main;      -- default dbt target schema
CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS intermediate;
CREATE SCHEMA IF NOT EXISTS marts;
CREATE SCHEMA IF NOT EXISTS marts_pii;

-- =============================================================================
-- Summary
-- =============================================================================
-- Tables loaded:
--   raw.patients
--   raw.encounters
--   raw.diagnoses
--   raw.procedures
--   raw.medications
--   raw.lab_results
--   raw.claims
--   raw.providers
--   raw.departments
-- Run `dbt run --target dev` to build all models against this database.
-- =============================================================================
