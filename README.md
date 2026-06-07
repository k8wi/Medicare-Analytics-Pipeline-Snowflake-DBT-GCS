# Medicare Analytics Pipeline (dbt + Snowflake)

An enterprise-style healthcare analytics pipeline built using **Snowflake**, **dbt**, **Python**, and **Google Cloud Storage (GCS)** for processing large-scale CMS Medicare Part D data.

This project ingests, transforms, validates, and enriches **26.7M+ Medicare prescription claim records** using a modern analytics engineering architecture.

---

## Architecture

```text
GCS
 ↓
Snowflake RAW Layer
 ↓
dbt Staging Models
 ↓
dbt Intermediate Models
 ↓
dbt Marts
 ├── Dimensions
 ├── Facts
 └── Analytics Views
 ↓
dbt Snapshots (SCD Type 2)
 ↓
dbt Tests (Data Quality)
 ↓
Python Analytics Enrichment
```

---

## Tech Stack

* Snowflake
* dbt
* Python
* Google Cloud Storage (GCS)
* Pandas
* NumPy
* SQLAlchemy
* Snowflake Connector
* dbt-utils
* dbt-expectations

---

## Features

### Scalable ELT Architecture

* 26.7M+ CMS Medicare records
* Incremental fact loading
* Medallion-style warehouse design

### dbt Transformation Layer

* Staging models
* Intermediate business logic
* Analytics marts
* Reusable macros

### Historical Tracking

* SCD Type 2 implementation using dbt snapshots

### Data Quality Framework

* Null validation
* Relationship testing
* Negative drug cost validation
* Row reconciliation testing

### Healthcare Security

* Role-based access control
* Dynamic masking policies
* HIPAA-inspired access control patterns

### Analytics Layer

* Provider-level cost metrics
* Drug spend analysis
* Year-over-year drug trends
* Specialty brand/generic ratios

### Python Research Layer

* Percentile clipping
* Provider spend aggregation
* Cost bucketization
* Research-ready parquet datasets

---

## Project Structure

```text
medicare-analytics-pipeline/
│
├── dbt_medicare/
├── infrastructure/
├── orchestration/
├── python/
├── .env
├── README.md
└── requirements.txt
```

---

## Setup

### 1. Install Dependencies

```bash
pip install -r requirements.txt
```

### 2. Configure Environment

Update `.env`

```env
SF_USER=
SF_PASSWORD=
SF_ACCOUNT=
SF_ROLE=
SF_WAREHOUSE=
```

### 3. Run Infrastructure

Execute:

```sql
infrastructure/snowflake_phase_1.sql
```

---

### 4. Install dbt Dependencies

```bash
dbt deps
```

---

### 5. Build Warehouse

```bash
dbt build
```

---

### 6. Run Snapshots

```bash
dbt snapshot
```

---

### 7. Run Full Pipeline

```bash
python orchestration/pipeline.py
```

---

## Example Analytics Questions

* Which providers have the highest prescription spend by state?
* Which specialties prescribe more branded drugs?
* How does drug utilization change year-over-year?
* Which providers are cost outliers?

---

## Future Improvements

* Airflow orchestration
* CI/CD with GitHub Actions
* dbt Cloud deployment
* Great Expectations integration
* Streamlit dashboard
* Cost optimization monitoring

---

## Author

Built as a healthcare analytics engineering project for large-scale Medicare data warehousing and analytics.
