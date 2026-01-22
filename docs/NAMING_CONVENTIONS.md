# Ditteau Data Platform - Naming Conventions

## Overview

This document defines the naming conventions and standards for the Ditteau Data platform. Consistent naming improves code readability, maintainability, and collaboration across the data team.

## General Principles

1. **Use UPPERCASE for Snowflake objects** (databases, schemas, warehouses, roles)
2. **Use lowercase for dbt models and files** (models, sources, macros)
3. **Use underscores for separation** (snake_case)
4. **Be descriptive but concise** - names should be self-documenting
5. **Use consistent prefixes** for related objects
6. **Avoid abbreviations** unless they are widely understood (e.g., ID, URL)

---

## Database Naming

### Pattern
```
DITTEAU_DATA_{ENVIRONMENT}
```

### Environments
- `DEV` - Development environment for experimentation and feature development
- `TEST` - Testing environment for CI/CD validation and QA
- `PROD` - Production environment for live data

### Examples
```sql
DITTEAU_DATA_DEV
DITTEAU_DATA_TEST
DITTEAU_DATA_PROD
```

---

## Schema Naming

Ditteau uses a **medallion architecture** with Ditteau-specific naming that reflects the data transformation journey:

### The Three D's: Deposit → Deterge → Distribute

| Schema | Layer | Purpose | Data Quality |
|--------|-------|---------|--------------|
| `deposit` | Bronze | Raw data ingestion, immutable source data | As-is from source |
| `deterge` | Silver | Cleaned, validated, and integrated data | Cleansed and validated |
| `distribute` | Gold | Analytics-ready dimensional models | Business-ready |

### Additional Schemas

| Schema | Purpose |
|--------|---------|
| `governance` | Governance policies, data quality tags, monitoring, and audit logs |

### Examples
```sql
DITTEAU_DATA_PROD.deposit     -- Raw data from source systems
DITTEAU_DATA_PROD.deterge     -- Cleaned and integrated data
DITTEAU_DATA_PROD.distribute  -- Analytics-ready dimensional models
DITTEAU_DATA_PROD.governance  -- Platform governance
```

---

## Warehouse Naming

### Pattern
```
TRANSFORM_{ENVIRONMENT}
```

### Examples
```sql
TRANSFORM_DEV    -- Development warehouse (SMALL)
TRANSFORM_TEST   -- Test/CI warehouse (XSMALL)
TRANSFORM_PROD   -- Production warehouse (MEDIUM)
```

### Sizing Philosophy
- **DEV**: SMALL (for 4-8 concurrent developers)
- **TEST**: XSMALL (automated CI/CD, minimal concurrent load)
- **PROD**: MEDIUM (production workloads, balance cost/performance)

---

## Role Naming

### Pattern
```
DITTEAU_{FUNCTION}_{ENVIRONMENT}
```

### Role Types

#### Administrative Roles
```
DITTEAU_ADMIN       -- Platform administrators (all environments)
DITTEAU_ENGINEER    -- Data engineers (dev/test + prod read)
```

#### Functional Roles (per environment)
```
DITTEAU_TRANSFORM_{ENV}   -- Read deposit/deterge, write deterge/distribute
DITTEAU_WRITE_{ENV}       -- Write to deposit layer
DITTEAU_READ_{ENV}        -- Read-only access to all layers
```

#### Service Account Roles
```
DITTEAU_DBT_{ENV}         -- dbt service accounts
DITTEAU_FIVETRAN_{ENV}    -- Fivetran ingestion (future)
DITTEAU_AIRFLOW_{ENV}     -- Airflow orchestration (future)
```

#### Reporting Roles
```
DITTEAU_REPORTING_PROD    -- Read-only access to distribute (gold) layer only
```

### Examples
```sql
DITTEAU_TRANSFORM_DEV
DITTEAU_WRITE_PROD
DITTEAU_READ_TEST
DITTEAU_DBT_PROD
DITTEAU_REPORTING_PROD
```

---

## Table & View Naming

### dbt Model Naming (lowercase)

#### Staging Models (`deposit` → `deterge`)
```
stg_{source_system}__{entity}.sql
```

**Examples:**
```
stg_salesforce__accounts.sql
stg_salesforce__opportunities.sql
stg_workday__employees.sql
stg_canvas__courses.sql
```

#### Intermediate Models (within `deterge`)
```
int_{entity}_{verb}.sql
```

**Examples:**
```
int_students_deduplicated.sql
int_enrollments_with_status.sql
int_revenue_aggregated.sql
```

#### Fact Tables (`distribute`)
```
fct_{entity}_{grain}.sql
```

**Examples:**
```
fct_enrollments.sql              -- One row per enrollment
fct_student_term_snapshots.sql   -- One row per student per term
fct_revenue_daily.sql            -- One row per day
```

#### Dimension Tables (`distribute`)
```
dim_{entity}.sql
```

**Examples:**
```
dim_students.sql
dim_courses.sql
dim_instructors.sql
dim_terms.sql
dim_date.sql
```

#### Aggregate/Mart Tables (`distribute`)
```
agg_{metric}_{grain}.sql
mart_{business_area}.sql
```

**Examples:**
```
agg_enrollment_by_program_term.sql
mart_student_success.sql
mart_financial_reporting.sql
```

---

## Column Naming

### Primary Keys
```
{entity}_id
```

**Examples:**
```sql
student_id
course_id
enrollment_id
```

### Foreign Keys
```
{referenced_entity}_id
```

**Examples:**
```sql
student_id     -- FK to dim_students
course_id      -- FK to dim_courses
instructor_id  -- FK to dim_instructors
```

### Timestamps
Use consistent timestamp naming:

```sql
created_at          -- When the record was created
updated_at          -- When the record was last modified
deleted_at          -- When the record was soft deleted (if applicable)
loaded_at           -- When the data was loaded into Snowflake
valid_from          -- Start of validity period (SCD Type 2)
valid_to            -- End of validity period (SCD Type 2)
```

### Boolean Flags
Prefix with `is_` or `has_`:

```sql
is_active
is_deleted
has_graduated
has_financial_aid
```

### Amounts and Metrics
Use descriptive suffixes:

```sql
tuition_amount
credit_hours_count
enrollment_rate_percent
gpa_score
```

---

## Source Naming (dbt sources.yml)

### Pattern
```yaml
sources:
  - name: {source_system}
    schema: deposit
    tables:
      - name: {raw_table_name}
```

### Examples
```yaml
sources:
  - name: salesforce
    schema: deposit
    tables:
      - name: account
      - name: opportunity

  - name: workday
    schema: deposit
    tables:
      - name: employee
      - name: position
```

---

## File and Directory Naming

### dbt Project Structure
```
models/
├── staging/           # stg_ models (deposit → deterge)
│   ├── salesforce/
│   ├── workday/
│   └── canvas/
├── intermediate/      # int_ models (within deterge)
│   ├── students/
│   └── enrollments/
└── marts/             # fct_, dim_, agg_ models (distribute)
    ├── core/          # Core business entities
    ├── finance/
    └── academics/
```

### SQL File Naming
- Use **lowercase** for all `.sql` files
- Use **underscores** for separation
- Match the model name exactly: `dim_students.sql` creates model `dim_students`

---

## Special Naming Patterns

### Slowly Changing Dimensions (SCD Type 2)
```
dim_{entity}_scd
```

Include these columns:
```sql
{entity}_key          -- Surrogate key (unique for each version)
{entity}_id           -- Natural key (same across versions)
valid_from
valid_to
is_current
```

### Snapshots
```
snap_{entity}
```

**Examples:**
```
snap_students
snap_courses
```

### Seeds
```
seed_{entity}.csv
```

**Examples:**
```
seed_academic_calendars.csv
seed_course_categories.csv
```

---

## Macros and Tests

### Macro Naming
```
{verb}_{object}.sql
```

**Examples:**
```
generate_schema_name.sql
get_fiscal_year.sql
test_unique_combination_of_columns.sql
```

### Custom Test Naming
```
test_{assertion}.sql
```

**Examples:**
```
test_valid_email.sql
test_positive_amount.sql
test_future_date.sql
```

---

## Tags and Labels

### dbt Model Tags
Use tags for:
- **Layer**: `deposit`, `deterge`, `distribute`
- **Domain**: `finance`, `academics`, `hr`, `enrollment`
- **Frequency**: `daily`, `weekly`, `monthly`
- **PII**: `pii` (for models containing personally identifiable information)

**Example:**
```yaml
models:
  - name: fct_enrollments
    tags: ['distribute', 'academics', 'daily', 'pii']
```

---

## Anti-Patterns to Avoid

❌ **Don't** use abbreviations that aren't universally understood
```sql
-- Bad
dim_stu
fct_enr_by_crs

-- Good
dim_students
fct_enrollments_by_course
```

❌ **Don't** use prefixes like `tbl_` or `vw_`
```sql
-- Bad
tbl_students
vw_active_courses

-- Good
dim_students
active_courses  -- Views don't need special prefix
```

❌ **Don't** mix naming conventions
```sql
-- Bad (mixed case)
Dim_Students
fct_ENROLLMENTS

-- Good (consistent case)
dim_students
fct_enrollments
```

❌ **Don't** use reserved keywords as names
```sql
-- Bad
user, order, table, select

-- Good
dim_users, fct_orders
```

---

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | 2026-01-22 | Initial naming conventions established |

---

## Related Documentation

- [Ditteau Governance Repository](https://github.com/lvanpelt16/DITTEAU_GOVERNANCE) - Governance framework and policies
- [dbt Best Practices](https://docs.getdbt.com/guides/best-practices) - Official dbt style guide
- [Snowflake Naming Best Practices](https://docs.snowflake.com/en/user-guide/admin-object-naming) - Snowflake documentation
