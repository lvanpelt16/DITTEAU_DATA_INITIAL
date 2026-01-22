# DITTEAU_DATA_INITIAL

Initial setup scripts for configuring Snowflake databases, schemas, warehouses, and roles for a new Ditteau client institution.

## Overview

This repository contains the foundational setup scripts for the Ditteau Data platform. These scripts establish the infrastructure needed to implement a medallion architecture (Bronze → Silver → Gold) using Ditteau's naming conventions (Deposit → Deterge → Distribute).

## Repository Structure

```
.
├── setup/
│   ├── 01_databases_schemas_warehouses.sql  # Create databases, schemas, and warehouses
│   └── 02_roles.sql                         # Create roles and configure RBAC
├── docs/
│   └── NAMING_CONVENTIONS.md                # Comprehensive naming standards
└── README.md                                # This file
```

## Quick Start

### Prerequisites

- Snowflake account with ACCOUNTADMIN access
- Snowflake CLI (`snow`) or SnowSQL installed, OR access to Snowflake UI

### Setup Steps

Execute the scripts in order:

1. **Create Infrastructure** (databases, schemas, warehouses)
   ```bash
   snow sql -f setup/01_databases_schemas_warehouses.sql
   ```
   - Creates `DITTEAU_DATA_DEV`, `DITTEAU_DATA_TEST`, `DITTEAU_DATA_PROD` databases
   - Creates schemas: `deposit`, `deterge`, `distribute`, `governance`
   - Creates warehouses: `TRANSFORM_DEV`, `TRANSFORM_TEST`, `TRANSFORM_PROD`

2. **Configure RBAC** (roles and permissions)
   ```bash
   snow sql -f setup/02_roles.sql
   ```
   - Creates administrative roles (`DITTEAU_ADMIN`, `DITTEAU_ENGINEER`)
   - Creates functional roles (`TRANSFORM`, `WRITE`, `READ` per environment)
   - Creates service account roles (`DITTEAU_DBT_{ENV}`)
   - Grants appropriate permissions to each role

### Verification

After running the setup scripts, verify the configuration:

```sql
-- Check databases
SHOW DATABASES LIKE 'DITTEAU_DATA%';

-- Check schemas in DEV
SHOW SCHEMAS IN DATABASE DITTEAU_DATA_DEV;

-- Check warehouses
SHOW WAREHOUSES LIKE 'TRANSFORM%';

-- Check roles
SHOW ROLES LIKE 'DITTEAU%';

-- Verify grants for a specific role
SHOW GRANTS TO ROLE DITTEAU_TRANSFORM_DEV;
```

## Architecture

### Medallion Architecture (The Three D's)

| Layer | Schema | Purpose |
|-------|--------|---------|
| **Bronze** | `deposit` | Raw data ingestion - immutable source data |
| **Silver** | `deterge` | Cleaned, validated, and integrated data |
| **Gold** | `distribute` | Analytics-ready dimensional models |

### Environments

- **DEV** - Development environment for feature development and experimentation
- **TEST** - Testing environment for CI/CD validation and QA
- **PROD** - Production environment for live data and analytics

## Role-Based Access Control (RBAC)

### Role Hierarchy

```
ACCOUNTADMIN
└── SECURITYADMIN
    ├── DITTEAU_ADMIN (full access to all environments)
    ├── DITTEAU_ENGINEER (dev/test + prod read-only)
    └── Environment-specific roles
        ├── DITTEAU_DBT_{ENV} (dbt service accounts)
        ├── DITTEAU_TRANSFORM_{ENV} (read deposit/deterge, write deterge/distribute)
        ├── DITTEAU_WRITE_{ENV} (write to deposit layer)
        └── DITTEAU_READ_{ENV} (read-only access)
```

### Role Descriptions

| Role | Access Level | Use Case |
|------|-------------|----------|
| `DITTEAU_ADMIN` | Full access to all environments | Platform administrators |
| `DITTEAU_ENGINEER` | Dev/test full + prod read | Data engineers |
| `DITTEAU_TRANSFORM_{ENV}` | Read bronze/silver, write silver/gold | dbt transformations |
| `DITTEAU_WRITE_{ENV}` | Write to bronze layer | Data ingestion (Fivetran, etc.) |
| `DITTEAU_READ_{ENV}` | Read-only all layers | Analysts, developers |
| `DITTEAU_DBT_{ENV}` | Inherits from TRANSFORM | dbt service accounts |
| `DITTEAU_REPORTING_PROD` | Read-only gold layer | BI tools, reporting |

## Naming Conventions

See [docs/NAMING_CONVENTIONS.md](docs/NAMING_CONVENTIONS.md) for comprehensive naming standards including:

- Database, schema, and warehouse naming
- Role naming patterns
- dbt model naming (staging, intermediate, facts, dimensions)
- Column naming conventions
- Source and macro naming

## Next Steps

After completing the initial setup:

1. **Create Service Accounts**
   ```sql
   -- Create dbt service account user
   USE ROLE USERADMIN;
   CREATE USER IF NOT EXISTS svc_dbt_prod
     PASSWORD = '<generate-strong-password>'
     DEFAULT_ROLE = DITTEAU_DBT_PROD
     DEFAULT_WAREHOUSE = TRANSFORM_PROD
     COMMENT = 'Service account for dbt production jobs';

   GRANT ROLE DITTEAU_DBT_PROD TO USER svc_dbt_prod;
   ```

2. **Configure dbt Project**
   - Initialize dbt project
   - Configure `profiles.yml` with Snowflake connection
   - Set up dbt Cloud or CI/CD pipelines

3. **Set Up Data Ingestion**
   - Configure Fivetran, Airbyte, or other ingestion tools
   - Grant `DITTEAU_WRITE_{ENV}` role to ingestion service accounts

4. **Implement Governance**
   - Define data quality tests in dbt
   - Set up monitoring and alerting
   - Configure object tagging for PII and sensitive data

## Customization

### Adding New Environments

To add a new environment (e.g., `SANDBOX`):

1. Create database: `DITTEAU_DATA_SANDBOX`
2. Create schemas: `deposit`, `deterge`, `distribute`, `governance`
3. Create warehouse: `TRANSFORM_SANDBOX`
4. Create roles: `DITTEAU_{FUNCTION}_SANDBOX`
5. Grant appropriate permissions

### Adding New Service Accounts

For additional integrations (e.g., Fivetran):

```sql
CREATE ROLE IF NOT EXISTS DITTEAU_FIVETRAN_PROD
  COMMENT = 'Service account for Fivetran data ingestion';

-- Grant write access to deposit layer
GRANT ROLE DITTEAU_WRITE_PROD TO ROLE DITTEAU_FIVETRAN_PROD;
```

## Support

For questions or issues with the Ditteau Data platform setup:

- Review [docs/NAMING_CONVENTIONS.md](docs/NAMING_CONVENTIONS.md)
- Check the [Ditteau Governance Repository](https://github.com/lvanpelt16/DITTEAU_GOVERNANCE)
- Contact the Ditteau Data Platform team

## Related Repositories

- [DITTEAU_GOVERNANCE](https://github.com/lvanpelt16/DITTEAU_GOVERNANCE) - Governance framework and policies
- DITTEAU_DBT (coming soon) - dbt transformation project

## License

See [LICENSE](LICENSE) file for details.
