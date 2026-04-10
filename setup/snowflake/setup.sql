-- =============================================================================
-- Snowflake Setup Script — MedFlow
-- Industry: Healthcare
-- Compliance: HIPAA
--
-- Run this script as ACCOUNTADMIN or SYSADMIN to set up the demo environment.
-- =============================================================================

USE ROLE ACCOUNTADMIN;

-- =============================================================================
-- 1. DATABASE & SCHEMAS
-- =============================================================================

CREATE DATABASE IF NOT EXISTS MEDFLOW;
USE DATABASE MEDFLOW;

CREATE SCHEMA IF NOT EXISTS RAW
    COMMENT = 'Raw ingested data from source systems';
CREATE SCHEMA IF NOT EXISTS STAGING
    COMMENT = 'Cleaned and standardized staging models (views)';
CREATE SCHEMA IF NOT EXISTS INTERMEDIATE
    COMMENT = 'Business logic transformations (tables)';
CREATE SCHEMA IF NOT EXISTS MARTS
    COMMENT = 'Final analytical models consumed by BI tools';
CREATE SCHEMA IF NOT EXISTS MARTS_PII
    COMMENT = 'HIPAA restricted — contains PHI, SSNs, diagnosis codes, treatment records data';

-- =============================================================================
-- 2. WAREHOUSES
-- =============================================================================

-- Analytics warehouse for BI queries and dbt runs
CREATE WAREHOUSE IF NOT EXISTS ANALYTICS_WH
    WITH WAREHOUSE_SIZE = 'SMALL'
    AUTO_SUSPEND = 300
    AUTO_RESUME = TRUE
    INITIALLY_SUSPENDED = TRUE
    COMMENT = 'Primary analytics warehouse for dbt and BI tools';

-- Ingestion warehouse for data loading
CREATE WAREHOUSE IF NOT EXISTS INGESTION_WH
    WITH WAREHOUSE_SIZE = 'XSMALL'
    AUTO_SUSPEND = 120
    AUTO_RESUME = TRUE
    INITIALLY_SUSPENDED = TRUE
    COMMENT = 'Data ingestion and loading warehouse';

-- Reporting warehouse for dashboards
CREATE WAREHOUSE IF NOT EXISTS REPORTING_WH
    WITH WAREHOUSE_SIZE = 'MEDIUM'
    AUTO_SUSPEND = 600
    AUTO_RESUME = TRUE
    INITIALLY_SUSPENDED = TRUE
    COMMENT = 'Reporting warehouse for dashboards and scheduled queries';

-- !! INTENTIONAL FLAW: This warehouse has no AUTO_SUSPEND !!
-- This is a cost governance issue — the warehouse will run indefinitely
-- until manually suspended, accumulating unnecessary Snowflake credits.
-- Altimate AI / SDF should flag this in the cost optimization workflow.
CREATE WAREHOUSE IF NOT EXISTS TEMP_WH
    WITH WAREHOUSE_SIZE = 'LARGE'
    AUTO_SUSPEND = 0
    AUTO_RESUME = TRUE
    COMMENT = 'Temporary warehouse — WARNING: no auto-suspend configured';

-- =============================================================================
-- 3. ROLES (RBAC Hierarchy)
-- =============================================================================

CREATE ROLE IF NOT EXISTS DATA_ADMIN
    COMMENT = 'Full admin access to MEDFLOW';
CREATE ROLE IF NOT EXISTS DATA_ENGINEER
    COMMENT = 'Data engineering — can create/modify models';
CREATE ROLE IF NOT EXISTS ANALYST
    COMMENT = 'Analytics — read access to staging, intermediate, marts';
CREATE ROLE IF NOT EXISTS VIEWER
    COMMENT = 'Read-only access to marts only';
CREATE ROLE IF NOT EXISTS PII_VIEWER
    COMMENT = 'HIPAA — access to PHI, SSNs, diagnosis codes, treatment records data in MARTS_PII';

-- Role hierarchy
GRANT ROLE VIEWER TO ROLE ANALYST;
GRANT ROLE ANALYST TO ROLE DATA_ENGINEER;
GRANT ROLE DATA_ENGINEER TO ROLE DATA_ADMIN;
GRANT ROLE DATA_ADMIN TO ROLE SYSADMIN;

-- !! INTENTIONAL RBAC FLAW !!
-- The PII_VIEWER role is granted directly to ANALYST instead of requiring
-- explicit PII access approval. This means ANY analyst can see PHI, SSNs, diagnosis codes, treatment records
-- data without going through the HIPAA access request process.
-- This is a compliance violation that should be caught during governance review.
GRANT ROLE PII_VIEWER TO ROLE ANALYST;
-- ^ FIX: This should NOT be here. PII_VIEWER should be granted individually
--   after HIPAA compliance training + manager approval.
--   Correct: GRANT ROLE PII_VIEWER TO USER <specific_user>;

-- =============================================================================
-- 4. USERS
-- =============================================================================

CREATE USER IF NOT EXISTS eng_user
    PASSWORD = 'ChangeMe123!'
    DEFAULT_ROLE = DATA_ENGINEER
    DEFAULT_WAREHOUSE = ANALYTICS_WH
    COMMENT = 'Demo user';
GRANT ROLE DATA_ENGINEER TO USER eng_user;

CREATE USER IF NOT EXISTS analyst_user
    PASSWORD = 'ChangeMe123!'
    DEFAULT_ROLE = DATA_ANALYST
    DEFAULT_WAREHOUSE = ANALYTICS_WH
    COMMENT = 'Demo user';
GRANT ROLE DATA_ANALYST TO USER analyst_user;

CREATE USER IF NOT EXISTS clinical_user
    PASSWORD = 'ChangeMe123!'
    DEFAULT_ROLE = CLINICAL_ANALYST
    DEFAULT_WAREHOUSE = ANALYTICS_WH
    COMMENT = 'Demo user';
GRANT ROLE CLINICAL_ANALYST TO USER clinical_user;

CREATE USER IF NOT EXISTS billing_user
    PASSWORD = 'ChangeMe123!'
    DEFAULT_ROLE = BILLING_ROLE
    DEFAULT_WAREHOUSE = ANALYTICS_WH
    COMMENT = 'Demo user';
GRANT ROLE BILLING_ROLE TO USER billing_user;

CREATE USER IF NOT EXISTS research_user
    PASSWORD = 'ChangeMe123!'
    DEFAULT_ROLE = RESEARCH_ROLE
    DEFAULT_WAREHOUSE = ANALYTICS_WH
    COMMENT = 'Demo user';
GRANT ROLE RESEARCH_ROLE TO USER research_user;

CREATE USER IF NOT EXISTS intern_user
    PASSWORD = 'ChangeMe123!'
    DEFAULT_ROLE = INTERN_ROLE
    DEFAULT_WAREHOUSE = ANALYTICS_WH
    COMMENT = 'Demo user';
GRANT ROLE INTERN_ROLE TO USER intern_user;

-- =============================================================================
-- 5. GRANTS
-- =============================================================================

-- Admin: full access
GRANT ALL ON DATABASE MEDFLOW TO ROLE DATA_ADMIN;
GRANT ALL ON ALL SCHEMAS IN DATABASE MEDFLOW TO ROLE DATA_ADMIN;
GRANT ALL ON WAREHOUSE ANALYTICS_WH TO ROLE DATA_ADMIN;
GRANT ALL ON WAREHOUSE INGESTION_WH TO ROLE DATA_ADMIN;
GRANT ALL ON WAREHOUSE REPORTING_WH TO ROLE DATA_ADMIN;
GRANT ALL ON WAREHOUSE TEMP_WH TO ROLE DATA_ADMIN;

-- Engineer: create + modify in all schemas
GRANT USAGE ON DATABASE MEDFLOW TO ROLE DATA_ENGINEER;
GRANT USAGE, CREATE TABLE, CREATE VIEW ON ALL SCHEMAS IN DATABASE MEDFLOW TO ROLE DATA_ENGINEER;
GRANT USAGE ON WAREHOUSE ANALYTICS_WH TO ROLE DATA_ENGINEER;
GRANT USAGE ON WAREHOUSE INGESTION_WH TO ROLE DATA_ENGINEER;

-- Analyst: read staging + intermediate + marts
GRANT USAGE ON DATABASE MEDFLOW TO ROLE ANALYST;
GRANT USAGE ON SCHEMA MEDFLOW.STAGING TO ROLE ANALYST;
GRANT USAGE ON SCHEMA MEDFLOW.INTERMEDIATE TO ROLE ANALYST;
GRANT USAGE ON SCHEMA MEDFLOW.MARTS TO ROLE ANALYST;
GRANT SELECT ON ALL TABLES IN SCHEMA MEDFLOW.STAGING TO ROLE ANALYST;
GRANT SELECT ON ALL VIEWS IN SCHEMA MEDFLOW.STAGING TO ROLE ANALYST;
GRANT SELECT ON ALL TABLES IN SCHEMA MEDFLOW.INTERMEDIATE TO ROLE ANALYST;
GRANT SELECT ON ALL TABLES IN SCHEMA MEDFLOW.MARTS TO ROLE ANALYST;
GRANT USAGE ON WAREHOUSE REPORTING_WH TO ROLE ANALYST;

-- Viewer: read marts only
GRANT USAGE ON DATABASE MEDFLOW TO ROLE VIEWER;
GRANT USAGE ON SCHEMA MEDFLOW.MARTS TO ROLE VIEWER;
GRANT SELECT ON ALL TABLES IN SCHEMA MEDFLOW.MARTS TO ROLE VIEWER;
GRANT USAGE ON WAREHOUSE REPORTING_WH TO ROLE VIEWER;

-- PII Viewer: access to MARTS_PII schema
GRANT USAGE ON DATABASE MEDFLOW TO ROLE PII_VIEWER;
GRANT USAGE ON SCHEMA MEDFLOW.MARTS_PII TO ROLE PII_VIEWER;
GRANT SELECT ON ALL TABLES IN SCHEMA MEDFLOW.MARTS_PII TO ROLE PII_VIEWER;
GRANT USAGE ON WAREHOUSE REPORTING_WH TO ROLE PII_VIEWER;

-- Future grants (auto-apply to new objects)
GRANT SELECT ON FUTURE TABLES IN SCHEMA MEDFLOW.MARTS TO ROLE ANALYST;
GRANT SELECT ON FUTURE TABLES IN SCHEMA MEDFLOW.MARTS TO ROLE VIEWER;
GRANT SELECT ON FUTURE VIEWS IN SCHEMA MEDFLOW.STAGING TO ROLE ANALYST;
GRANT SELECT ON FUTURE TABLES IN SCHEMA MEDFLOW.MARTS_PII TO ROLE PII_VIEWER;

-- =============================================================================
-- DONE
-- =============================================================================
-- Summary:
--   Database: MEDFLOW
--   Schemas:  RAW, STAGING, INTERMEDIATE, MARTS, MARTS_PII
--   Warehouses: ANALYTICS_WH, INGESTION_WH, REPORTING_WH, TEMP_WH (flawed)
--   Roles: DATA_ADMIN > DATA_ENGINEER > ANALYST > VIEWER, PII_VIEWER (flawed grant)
--
-- Known issues to discover:
--   1. TEMP_WH has AUTO_SUSPEND = 0 (cost waste)
--   2. PII_VIEWER granted to ANALYST (HIPAA violation)
-- =============================================================================
