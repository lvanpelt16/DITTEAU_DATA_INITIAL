-- ==========================================
-- DITTEAU DATA PLATFORM - DATABASES, SCHEMAS & WAREHOUSES
-- ==========================================
-- Purpose: Initial setup of databases, schemas, and compute warehouses
-- for the Ditteau Data platform across all environments
--
-- Execution Order: Run this script FIRST
-- Required Role: SYSADMIN or ACCOUNTADMIN
-- ==========================================

USE ROLE SYSADMIN;

-- ==========================================
-- CREATE DATABASES
-- ==========================================
-- Creates databases for each environment following the naming convention:
-- DITTEAU_DATA_{ENV} where ENV = DEV | TEST | PROD

CREATE DATABASE IF NOT EXISTS DITTEAU_DATA_DEV
  COMMENT = 'Development environment for Ditteau Data platform';

CREATE DATABASE IF NOT EXISTS DITTEAU_DATA_TEST
  COMMENT = 'Testing environment for Ditteau Data platform - used for CI/CD validation';

CREATE DATABASE IF NOT EXISTS DITTEAU_DATA_PROD
  COMMENT = 'Production environment for Ditteau Data platform';

-- ==========================================
-- CREATE SCHEMAS - DEVELOPMENT
-- ==========================================
-- Implements the medallion architecture with Ditteau-specific naming:
-- - DEPOSIT (Bronze): Raw data ingestion
-- - DETERGE (Silver): Cleaned and integrated data
-- - DISTRIBUTE (Gold): Analytics-ready dimensional models
-- - GOVERNANCE: Platform governance, policies, and monitoring

USE DATABASE DITTEAU_DATA_DEV;

CREATE SCHEMA IF NOT EXISTS deposit
  COMMENT = 'Bronze layer - raw data ingestion, immutable source data';

CREATE SCHEMA IF NOT EXISTS deterge
  COMMENT = 'Silver layer - cleaned, validated, and integrated data';

CREATE SCHEMA IF NOT EXISTS distribute
  COMMENT = 'Gold layer - analytics-ready dimensional models and aggregations';

CREATE SCHEMA IF NOT EXISTS governance
  COMMENT = 'Governance policies, data quality tags, and platform monitoring';

-- ==========================================
-- CREATE SCHEMAS - TESTING
-- ==========================================

USE DATABASE DITTEAU_DATA_TEST;

CREATE SCHEMA IF NOT EXISTS deposit
  COMMENT = 'Bronze layer - raw data ingestion, immutable source data';

CREATE SCHEMA IF NOT EXISTS deterge
  COMMENT = 'Silver layer - cleaned, validated, and integrated data';

CREATE SCHEMA IF NOT EXISTS distribute
  COMMENT = 'Gold layer - analytics-ready dimensional models and aggregations';

CREATE SCHEMA IF NOT EXISTS governance
  COMMENT = 'Governance policies, data quality tags, and platform monitoring';

-- ==========================================
-- CREATE SCHEMAS - PRODUCTION
-- ==========================================

USE DATABASE DITTEAU_DATA_PROD;

CREATE SCHEMA IF NOT EXISTS deposit
  COMMENT = 'Bronze layer - raw data ingestion, immutable source data';

CREATE SCHEMA IF NOT EXISTS deterge
  COMMENT = 'Silver layer - cleaned, validated, and integrated data';

CREATE SCHEMA IF NOT EXISTS distribute
  COMMENT = 'Gold layer - analytics-ready dimensional models and aggregations';

CREATE SCHEMA IF NOT EXISTS governance
  COMMENT = 'Governance policies, data quality tags, and platform monitoring';

-- ==========================================
-- CREATE WAREHOUSES
-- ==========================================
-- Virtual warehouses for data transformation workloads
-- Naming convention: TRANSFORM_{ENV}
-- Sizing philosophy:
--   - DEV: SMALL (4-8 developers, experimentation)
--   - TEST: XSMALL (automated CI/CD, minimal concurrent load)
--   - PROD: MEDIUM (production workloads, optimized for cost/performance)

-- Development Warehouse
CREATE WAREHOUSE IF NOT EXISTS TRANSFORM_DEV
  WAREHOUSE_SIZE = SMALL
  AUTO_SUSPEND = 60           -- Suspend after 1 minute of inactivity
  AUTO_RESUME = TRUE
  INITIALLY_SUSPENDED = TRUE
  COMMENT = 'Development warehouse for dbt transformations and data exploration';

-- Test Warehouse
CREATE WAREHOUSE IF NOT EXISTS TRANSFORM_TEST
  WAREHOUSE_SIZE = XSMALL
  AUTO_SUSPEND = 60           -- Suspend after 1 minute of inactivity
  AUTO_RESUME = TRUE
  INITIALLY_SUSPENDED = TRUE
  COMMENT = 'Test warehouse for CI/CD pipelines and automated validation';

-- Production Warehouse
CREATE WAREHOUSE IF NOT EXISTS TRANSFORM_PROD
  WAREHOUSE_SIZE = MEDIUM
  AUTO_SUSPEND = 300          -- Suspend after 5 minutes (longer for production stability)
  AUTO_RESUME = TRUE
  INITIALLY_SUSPENDED = TRUE
  COMMENT = 'Production warehouse for scheduled dbt transformations';

-- ==========================================
-- VERIFICATION QUERIES
-- ==========================================
-- Uncomment these queries to verify the setup:

-- SHOW DATABASES LIKE 'DITTEAU_DATA%';
-- SHOW SCHEMAS IN DATABASE DITTEAU_DATA_DEV;
-- SHOW WAREHOUSES LIKE 'TRANSFORM%';
