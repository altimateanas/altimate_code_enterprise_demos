# MedFlow

> Integrated clinical data platform for hospital networks

A realistic **Healthcare** analytics demo repository built with dbt, Snowflake, DuckDB, PostgreSQL, and Airflow. This project demonstrates modern data stack patterns including:

- **dbt** models (staging, intermediate, marts) with full test coverage
- **Snowflake** warehouse setup with RBAC and cost governance
- **DuckDB** for zero-setup local development
- **PostgreSQL** for application data (via Docker)
- **Airflow** for orchestration and scheduling
- **CI/CD** with GitHub Actions SQL quality gates

---

## Quick Start

### Prerequisites

- Python 3.10+
- [dbt-core](https://docs.getdbt.com/docs/introduction) 1.7+
- Docker & Docker Compose (for PostgreSQL + Airflow)

### 1. Clone & Install

```bash
git clone https://github.com/your-org/medflow-analytics.git
cd medflow-analytics
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
```

### 2. Local Development with DuckDB (Fastest)

No database setup needed. DuckDB runs in-process.

```bash
# Load seed data into DuckDB
dbt seed --target dev

# Run all models
dbt run --target dev

# Run tests
dbt test --target dev

# Generate docs
dbt docs generate && dbt docs serve
```

The DuckDB file is created at `warehouses/medflow.duckdb`.

### 3. Snowflake Setup

```bash
# Set environment variables
export SNOWFLAKE_ACCOUNT="your_account"
export SNOWFLAKE_USER="your_user"
export SNOWFLAKE_PASSWORD="your_password"

# Run the setup script (as ACCOUNTADMIN)
# This creates the database, schemas, warehouses, roles, and grants
snowsql -f setup/snowflake/setup.sql

# Seed + run
dbt seed --target snowflake
dbt run --target snowflake
dbt test --target snowflake
```

### 4. PostgreSQL + Airflow (Docker)

```bash
# Start all services (PostgreSQL, Airflow)
docker-compose up -d

# Wait for Airflow to initialize, then visit:
# http://localhost:8080 (admin / admin)

# Run dbt against PostgreSQL
dbt seed --target postgres
dbt run --target postgres
```

---

## Project Structure

```
medflow-analytics/
├── models/
│   ├── staging/          # stg_* views — clean & rename raw data
│   ├── intermediate/     # int_* tables — joins & business logic
│   └── marts/            # mart_* tables — final analytical models
├── seeds/                # CSV files loaded as raw data
├── tests/                # Custom dbt tests
├── macros/               # Reusable SQL macros
├── dags/                 # Airflow DAG definitions
├── setup/
│   ├── snowflake/        # Snowflake DDL & RBAC setup
│   ├── duckdb/           # DuckDB initialization
│   └── postgres/         # PostgreSQL init scripts
├── analyses/             # Ad-hoc SQL queries
├── legacy/               # Legacy PySpark ETL (migration reference)
├── .github/workflows/    # CI/CD: SQL quality gate, cost reports
├── dbt_project.yml       # dbt project configuration
├── profiles.yml          # dbt connection profiles
├── docker-compose.yml    # Local dev stack
└── style_guide.md        # SQL & dbt conventions```

---

## Data Model

### Staging Layer (`stg_*`)

Staging models are 1:1 with source tables. They clean, rename, and type-cast columns.

| Model | Source Table | Description |
|-------|-------------|-------------|
| `stg_patients` | `patients` | Staged patients data |
| `stg_encounters` | `encounters` | Staged encounters data |
| `stg_diagnoses` | `diagnoses` | Staged diagnoses data |
| `stg_procedures` | `procedures` | Staged procedures data |
| `stg_medications` | `medications` | Staged medications data |
| `stg_lab_results` | `lab_results` | Staged lab_results data |
| `stg_claims` | `claims` | Staged claims data |
| `stg_providers` | `providers` | Staged providers data |
| `stg_departments` | `departments` | Staged departments data |

### Intermediate Layer (`int_*`)

Intermediate models join staging tables and apply business logic.

| Model | Description |
|-------|-------------|
| `int_encounter_enriched` | Encounters joined with patient demographics + provider + department |
| `int_patient_diagnoses` | Patient diagnosis history with chronic condition flags |
| `int_readmission_30day` | 30-day readmission calculation using LAG window |
| `int_claim_reconciliation` | Claims matched to encounters and procedures with variance calculation |
| `int_lab_trending` | Longitudinal lab result trends per patient |
| `int_medication_utilization` | Medication prescribing patterns by provider and department |

### Marts Layer (`mart_*`)

Marts are the final analytical tables consumed by BI tools and stakeholders.

| Model | Description |
|-------|-------------|
| `mart_readmission_rates` | 30-day readmission rates by department, provider, diagnosis |
| `mart_department_utilization` | Bed occupancy, average LOS, volume by department |
| `mart_claim_summary` | Claim approval/denial rates, AR aging, payer mix |
| `mart_provider_scorecard` | Provider-level quality metrics |
| `{'name': 'mart_patient_summary', 'deps': ['stg_encounters', 'stg_diagnoses', 'stg_lab_results', 'stg_patients'], 'description': 'Longitudinal patient summary with diagnosis history, lab trends, and visit frequency', 'metrics': ['total_encounters', 'unique_diagnoses', 'avg_los_hours', 'abnormal_lab_pct', 'days_since_last_visit'], 'dimensions': ['patient_id', 'age_group', 'gender', 'primary_diagnosis', 'payer_type']}` | _(exists but missing schema/tests)_ |

**PII Models** (restricted access, HIPAA):

| Model | Contains |
|-------|----------|
| `{'name': 'mart_patient_360', 'deps': ['stg_patients', 'stg_encounters', 'stg_diagnoses', 'stg_medications', 'stg_lab_results'], 'description': 'Full patient view with all clinical and demographic data', 'pii_columns': ['full_name', 'ssn', 'date_of_birth', 'phone', 'email', 'address', 'icd10_code'], 'dependencies': ['stg_patients', 'stg_encounters', 'stg_diagnoses', 'stg_medications', 'stg_lab_results']}` | PHI, SSNs, diagnosis codes, treatment records |

---

## Compliance & Governance

This project is designed with **HIPAA** compliance in mind:

- **PHI** (Protected Health Information) is isolated in the `marts_pii` schema
- Row-level access via Snowflake RBAC roles
- Audit logging enabled on all PHI table access
- Session timeouts enforced in Airflow

---

## Airflow DAGs

| DAG | Schedule | Description |
|-----|----------|-------------|
| `daily_clinical_etl` | `0 5 * * *` | Daily clinical data pipeline |
| `hourly_lab_results` | `0 * * * *` | Hourly lab result ingestion and trending |
| `weekly_compliance` | `0 8 * * 1` | Weekly HIPAA compliance audit and data quality checks |
| `monthly_claims_reconciliation` | `0 6 1 * *` | Monthly claims reconciliation and AR aging report |

---

## Known Issues (Intentional)

This demo repo contains **intentional issues** designed to be discovered and fixed
using data tooling:

1. **Missing mart schema** - `{'name': 'mart_patient_summary', 'deps': ['stg_encounters', 'stg_diagnoses', 'stg_lab_results', 'stg_patients'], 'description': 'Longitudinal patient summary with diagnosis history, lab trends, and visit frequency', 'metrics': ['total_encounters', 'unique_diagnoses', 'avg_los_hours', 'abnormal_lab_pct', 'days_since_last_visit'], 'dimensions': ['patient_id', 'age_group', 'gender', 'primary_diagnosis', 'payer_type']}` has no YAML schema entry or tests
2. **Snowflake dialect models** - Some staging models use Snowflake-specific functions that fail on DuckDB
3. **RBAC flaw** - The `PII_VIEWER` role is incorrectly granted to all analysts
4. **Cost waste** - `TEMP_WH` warehouse has `AUTO_SUSPEND = 0`
5. **Bad queries** - Files in `analyses/` contain SQL anti-patterns
6. **Legacy ETL** - PySpark scripts in `legacy/` need migration to dbt

---

## Contributing

See [style_guide.md](style_guide.md) for SQL and dbt conventions.

---

_Generated for the MedFlow demo. Industry: Healthcare._
