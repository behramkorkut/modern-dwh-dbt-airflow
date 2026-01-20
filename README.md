# Modern Data Warehouse with dbt + Airflow + PostgreSQL

[![Python](https://img.shields.io/badge/Python-3.11-blue.svg)](https://www.python.org/)
[![dbt](https://img.shields.io/badge/dbt-1.7.4-orange.svg)](https://www.getdbt.com/)
[![Airflow](https://img.shields.io/badge/Airflow-2.8.1-blue.svg)](https://airflow.apache.org/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-13-blue.svg)](https://www.postgresql.org/)
[![Docker](https://img.shields.io/badge/Docker-Compose-blue.svg)](https://www.docker.com/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

> **A production-ready Data Warehouse implementation using modern data stack: dbt for transformations, Airflow for orchestration, and PostgreSQL as the analytical database.**

---

## Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Tech Stack](#tech-stack)
- [Features](#features)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [Data Models](#data-models)
- [Airflow Pipeline](#airflow-pipeline)
- [dbt Documentation](#dbt-documentation)
- [Sample Queries](#sample-queries)
- [Skills Demonstrated](#skills-demonstrated)
- [Future Enhancements](#future-enhancements)
- [Troubleshooting](#troubleshooting)
- [License](#license)

---

## Overview

This project implements a **modern Data Warehouse** following industry best practices:

- **Medallion Architecture** (Bronze → Silver → Gold layers)
- **Star Schema** for analytical queries
- **dbt** for SQL transformations and testing
- **Airflow** for workflow orchestration
- **Automated data quality checks**
- **Self-documenting pipeline**

### Key Metrics

- **5,000 sales transactions** analyzed
- **500 customers** segmented
- **100 products** across 4 categories
- **10 stores** across 5 countries
- **1,096 days** of calendar dimension (2023-2025)

---

## Architecture

### Medallion Architecture (Data Lake Pattern)



```
┌─────────────────────────────────────────────────────────────┐
│                       BRONZE LAYER (Raw)                    │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │raw_customers │  │ raw_products │  │  raw_orders  │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼ dbt transformations
┌─────────────────────────────────────────────────────────────┐
│                   SILVER LAYER (Staging)                    │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │stg_customers │  │stg_products  │  │  stg_orders  │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼ dbt aggregations
┌─────────────────────────────────────────────────────────────┐
│              GOLD LAYER (Marts - Star Schema)               │
│                                                             │
│                    ┌──────────────┐                         │
│                    │  dim_dates   │                         │
│                    └──────┬───────┘                         │
│                           │                                 │
│              ┌────────────┼────────────┐                    │
│              │            │            │                    │
│         ┌────▼───┐   ┌────▼───┐   ┌───▼────┐               │
│         │  dim_  │   │  FACT  │   │  dim_  │               │
│         │customers│──▶│  SALES │◀──│products│               │
│         └────────┘   └────┬───┘   └────────┘               │
│                           │                                 │
│                      ┌────▼────┐                            │
│                      │  dim_   │                            │
│                      │ stores  │                            │
│                      └─────────┘                            │
└─────────────────────────────────────────────────────────────┘
```

---

## Tech Stack

| Component | Technology | Version | Purpose |
|-----------|-----------|---------|---------|
| **Orchestration** | Apache Airflow | 2.8.1 | Workflow management |
| **Transformation** | dbt (data build tool) | 1.7.4 | SQL transformations & testing |
| **Database** | PostgreSQL | 13 | Data Warehouse |
| **Containerization** | Docker + Docker Compose | Latest | Environment management |
| **Language** | Python | 3.11 | Data generation & scripting |
| **Data Generation** | Faker | 22.0.0 | Realistic sample data |

---

## Features

### Automated ETL Pipeline
- Daily scheduled runs at 6 AM
- Dependency management between tasks
- Automatic retry on failure
- Success/failure notifications

### Data Quality
- 48 automated tests across all layers
- Referential integrity checks (foreign keys)
- Uniqueness and not-null validations
- Accepted values checks
- Custom business logic tests

### Star Schema Design
- **4 Dimension Tables**: Customers, Products, Stores, Dates
- **1 Fact Table**: Sales (5,000 transactions)
- Optimized for analytical queries
- Pre-calculated metrics (profit, margin)

### Self-Documenting
- Automatic documentation generation via dbt
- Column-level descriptions
- Data lineage visualization
- Test results tracking

---

## Project Structure

```
Modern_DWH_dbt_Airflow/
├── dags/
│   └── dbt_sales_pipeline.py          # Airflow DAG orchestration
├── dbt/
│   └── sales_dwh/
│       ├── models/
│       │   ├── staging/                # Silver layer (views)
│       │   │   ├── stg_customers.sql
│       │   │   ├── stg_products.sql
│       │   │   ├── stg_stores.sql
│       │   │   ├── stg_orders.sql
│       │   │   └── schema.yml
│       │   └── marts/                  # Gold layer (tables)
│       │       ├── dimensions/
│       │       │   ├── dim_customers.sql
│       │       │   ├── dim_products.sql
│       │       │   ├── dim_stores.sql
│       │       │   ├── dim_dates.sql
│       │       │   └── schema.yml
│       │       └── facts/
│       │           ├── fact_sales.sql
│       │           └── schema.yml
│       ├── macros/
│       │   └── generate_schema_name.sql
│       ├── dbt_project.yml
│       ├── packages.yml
│       └── profiles.yml
├── scripts/
│   ├── generate_sales_data.py         # Synthetic data generator
│   └── setup_dwh_structure.sql        # Database initialization
├── config/
│   └── db_config.py
├── docker-compose.yml
├── Dockerfile
├── requirements-docker.txt
├── requirements-local.txt
├── .env
├── .env.example
├── .gitignore
└── README.md
```


---

## 🚀 Getting Started

### Prerequisites

- **Docker Desktop** or **Colima** (for Mac M1/M2)
- **Python 3.9+**
- **Git**
- **8 GB RAM** minimum

### Installation

#### 1. Clone the repository

```bash
git clone https://github.com/your-username/modern-dwh-dbt-airflow.git
cd modern-dwh-dbt-airflow
```

2. Create .env file
```bash
cp .env.example .env
# Edit .env and configure variables
```

3. Build and start services
```bash
# Build custom Airflow image
docker-compose build

# Initialize Airflow
docker-compose up airflow-init

# Start all services
docker-compose up -d
```

4. Verify services
```bash
docker-compose ps
```
Expected output:
```bash
NAME                STATUS
postgres-dwh        Up (healthy)
airflow-webserver   Up (healthy)
airflow-scheduler   Up (healthy)
```

5. Generate sample data
```bash
# Create virtual environment
python3 -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements-local.txt

# Generate data
python scripts/generate_sales_data.py
```

6. Access Airflow UI
```bash
Open http://localhost:8080

    Username: airflow
    Password: airflow
```

7. Trigger the pipeline

    Find the DAG dbt_sales_dwh_pipeline
    Toggle ON to activate
    Click ▶️ Trigger DAG


## Data Models
### Dimensions Tables 
dim_customers

    500 customers across 5 countries
    Lifetime metrics: orders, revenue, avg order value
    Customer status: Active / At Risk / Churned / Never Purchased
    Segmentation: Premium / Standard / Budget

dim_products

    100 products across 4 categories (Electronics, Clothing, Home, Sports)
    Performance classification: Top Seller / Good Seller / Low Seller
    Profit margin calculations

dim_stores

    10 stores across 5 countries
    Performance metrics: total orders, unique customers, revenue
    Store classification: High / Medium / Low Performing

dim_dates

    1,096 days (2023-2025)
    Comprehensive calendar attributes: year, quarter, month, week, day
    Useful flags: is_weekend, is_weekday, is_first_day_of_month

### Fact Table
fact_sales

    5,000 transactions
    Grain: One row per order line
    Measures: quantity, revenue, cost, profit, margin
    Foreign keys to all dimensions
    Status flags: is_completed, is_returned, is_cancelled


## Airflow Pipeline
DAG: dbt_sales_dwh_pipeline
```bash 
Schedule: Daily at 6 AM (0 6 * * *)
```

Tasks:

    dbt_deps — Install dbt packages
    dbt_run_staging — Bronze → Silver transformations
    dbt_test_staging — Validate Silver layer
    dbt_run_marts — Silver → Gold transformations
    dbt_test_marts — Validate Gold layer
    dbt_docs_generate — Generate documentation
    success_notification — Log completion

## Execution time: ~30 seconds

dbt Documentation

Generate and view the full dbt documentation:
```bash
# Generate docs
docker exec -it airflow-webserver bash -c "cd /opt/airflow/dbt/sales_dwh && dbt docs generate"

# Serve docs (accessible at http://localhost:8081)
docker exec -d airflow-webserver bash -c "cd /opt/airflow/dbt/sales_dwh && dbt docs serve --port 8081 --host 0.0.0.0"
```
Open http://localhost:8081 to explore:

    Lineage Graph: Visual data flow
    Model Documentation: Column descriptions
    Test Results: Data quality metrics

## Sample Queries
Top 10 Country-Category Combinations by Revenue
```sql
SELECT 
    c.country,
    p.category,
    d.year,
    d.quarter_name,
    COUNT(DISTINCT f.sales_id) AS total_orders,
    SUM(f.quantity) AS total_quantity,
    ROUND(SUM(f.total_amount)::numeric, 2) AS total_revenue,
    ROUND(SUM(f.profit)::numeric, 2) AS total_profit,
    ROUND(AVG(f.profit_margin_percent)::numeric, 2) AS avg_margin_percent
FROM marts.fact_sales f
INNER JOIN marts.dim_customers c ON f.customer_id = c.customer_id
INNER JOIN marts.dim_products p ON f.product_id = p.product_id
INNER JOIN marts.dim_dates d ON f.date_id = d.date_id
WHERE f.is_completed = TRUE
GROUP BY c.country, p.category, d.year, d.quarter_name
ORDER BY total_revenue DESC
LIMIT 10;
```

Customer Lifetime Value Analysis
```sql 

SELECT 
    customer_segment,
    customer_status,
    COUNT(*) AS customers,
    ROUND(AVG(lifetime_revenue)::numeric, 2) AS avg_lifetime_value,
    ROUND(AVG(lifetime_orders)::numeric, 2) AS avg_orders,
    ROUND(AVG(avg_order_value)::numeric, 2) AS avg_order_size
FROM marts.dim_customers
GROUP BY customer_segment, customer_status
ORDER BY avg_lifetime_value DESC;
```

## Screenshots

### Airflow Pipeline

**DAG Overview - All Tasks Successful**
![Airflow DAG Success](docs/images/pipeline.png)

*The complete ETL pipeline running successfully with all 7 tasks in green. The pipeline executes daily at 6 AM, transforming data from Bronze (Raw) through Silver (Staging) to Gold (Marts) layers.*

---

**DAG Graph View**
![Airflow DAG Graph](docs/images/dags.png)

*Visual representation of the data pipeline showing task dependencies: dbt_deps → dbt_run_staging → dbt_test_staging → dbt_run_marts → dbt_test_marts → dbt_docs_generate → success_notification.*

## Future Enhancements

    Add incremental models in dbt
    Implement SCD Type 2 for slowly changing dimensions
    Add data lineage tracking
    Integrate with BI tool (Tableau, Power BI, or Superset)
    Add monitoring & alerting (Prometheus, Grafana)
    Deploy to cloud (AWS, GCP, or Azure)
    Add CI/CD pipeline (GitHub Actions)
    Implement data catalog (DataHub, Amundsen)

## Troubleshooting
Airflow UI not accessible
```bash 
docker-compose logs airflow-webserver
docker-compose restart airflow-webserver
```

dbt commands failing
```bash
# Check profiles.yml
docker exec -it airflow-webserver cat /home/airflow/.dbt/profiles.yml

# Test connection
docker exec -it airflow-webserver bash -c "cd /opt/airflow/dbt/sales_dwh && dbt debug"
```

PostgreSQL connection issues
```bash
docker exec -it postgres-dwh psql -U airflow -d dwh_analytics
```

## License

This project is licensed under the MIT License - see the LICENSE file for details.
Author

Behram Korkut

    GitHub: @ybehramKo
    

## Acknowledgments

    dbt Labs for the amazing transformation tool
    Apache Airflow community
    PostgreSQL team

⭐ If you found this project helpful, please give it a star!










