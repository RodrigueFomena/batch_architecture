# Batch Data Pipeline (ETL) · Credit Card Fraud Transactions

Data engineering project · M.Sc. Data Science · IU International University of Applied Sciences (2025)

A **containerized batch ETL pipeline** that downloads about **1.85 million credit card transactions**, loads them into PostgreSQL with **Apache Spark**, aggregates them **per quarter** and exposes the results through a **REST API**. The whole stack runs with **Docker Compose** and is monitored with **Prometheus and Grafana**.

**Tech stack:** Python · PySpark · PostgreSQL · FastAPI · Docker · Docker Compose · Prometheus · Grafana · Bash · cron

## Architecture

```mermaid
flowchart LR
    K[Kaggle dataset] --> E[Extraction<br/>Python + Kaggle API]
    E -->|fraud_combined.csv| I[Ingestion<br/>PySpark]
    I -->|raw_data| DB[(PostgreSQL)]
    DB --> P[Processing<br/>PySpark aggregations]
    P -->|table_YYYY_QN| DB
    DB --> S[Serving<br/>FastAPI REST API]
    DB --> X[Postgres Exporter]
    X --> PR[Prometheus]
    PR --> G[Grafana]
```

| Step | Service | What it does |
|---|---|---|
| 1. Extraction | `extraction` (Python) | Downloads the [Fraud Detection dataset](https://www.kaggle.com/datasets/kartik2112/fraud-detection) with the Kaggle API and merges `fraudTrain.csv` and `fraudTest.csv` into `fraud_combined.csv` |
| 2. Storage | `storage` (PostgreSQL) | Stores the raw transactions (`raw_data`) and one aggregated table per quarter (`table_YYYY_QN`) |
| 3. Ingestion | `ingestion` (PySpark) | Parses timestamps, adds `year` and `quarter`, filters the requested quarter and loads it into `raw_data` via JDBC |
| 4. Processing | `processing` (PySpark) | Aggregates the quarter by merchant category: total and average amount, number of transactions, number of frauds and fraud rate |
| 5. Serving | `serving` (FastAPI) | Exposes the aggregated tables as JSON |
| 6. Monitoring | `prometheus`, `postgres-exporter`, `grafana` | Collects and visualises PostgreSQL metrics |

All services communicate through the Docker network `app-network`, with health checks and memory limits defined in `docker-compose.yml`.

## Quick start

**Prerequisites:** Docker and Docker Compose, a Kaggle account with an API key, and a Linux shell (Linux, macOS or Windows with WSL).

```bash
git clone https://github.com/RodrigueFomena/batch_architecture.git
cd batch_architecture
cp .env.example .env          # then fill in your Kaggle and database credentials
```

`.env` contains the Kaggle credentials and the PostgreSQL settings (`DB_NAME`, `DB_USER`, `DB_PASSWORD`, `DB_HOST`, `DB_PORT`, `DB_URL`). It is excluded from Git.

**Run all quarters (2019 Q1 to 2020 Q4):**

```bash
chmod +x run_pipeline.sh
./run_pipeline.sh
```

**Run a single quarter**, for example 2019 Q1:

```bash
chmod +x quarterly_pipeline.sh
./quarterly_pipeline.sh 2019 1
```

Both scripts start the database, run extraction, ingestion and processing, start the API and monitoring services, then check the results with SQL queries and API calls.

## API

| Endpoint | Returns |
|---|---|
| `GET /aggregated-data/{YYYY}_Q{N}` | Aggregated data for one quarter, e.g. `http://localhost:8000/aggregated-data/2019_Q1` |
| `GET /aggregated-data/all` | Aggregated data for all eight quarters |

## Monitoring

- **Prometheus:** `http://localhost:9090`
- **Grafana:** `http://localhost:3000` (default login `admin` / `admin`). Add Prometheus (`http://prometheus:9090`) as a data source and import a PostgreSQL dashboard, for example ID 9628.

## Scheduling

`quarterly_pipeline.sh` can be scheduled with cron, for example on the first day of each quarter:

```cron
0 0 1 1,4,7,10 * /path/to/batch_architecture/quarterly_pipeline.sh $(cat /tmp/quarter.txt) >> /path/to/batch_architecture/cron.log 2>&1
```

`/tmp/quarter.txt` contains the next quarter to process, e.g. `2020 1`.

## Project structure

```
batch_architecture/
├── extraction/          # extract.py, Dockerfile, requirements.txt
├── ingestion/           # ingest.py (PySpark), Dockerfile, requirements.txt
├── processing/          # process.py (PySpark), Dockerfile, requirements.txt
├── serving/             # serve.py (FastAPI), Dockerfile, requirements.txt
├── storage/             # init.sql (PostgreSQL schema)
├── prometheus/          # prometheus.yml, postgres-exporter config
├── docker-compose.yml
├── run_pipeline.sh      # full run, all quarters
├── quarterly_pipeline.sh
└── .env.example
```

## Possible next steps

- Orchestrate the pipeline with Apache Airflow instead of shell scripts and cron
- Store the processed data in a columnar format (Parquet) for faster analytics
- Add data quality checks between ingestion and processing
- Provision a ready-made Grafana dashboard with the stack

## Author

**Rodrigue Ndountio Fomena** · M.Sc. Data Science · M.Sc. Geosciences
[LinkedIn](https://www.linkedin.com/in/rodrigue-ndountio-fomena-26895428/) · [GitHub](https://github.com/RodrigueFomena)
