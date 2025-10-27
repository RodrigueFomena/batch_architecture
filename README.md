# Batch Architecture for Fraud Detection Data Pipeline

This project implements a batch data pipeline to process a fraud detection dataset from Kaggle, aggregating transaction data by quarter and exposing it via a REST API. The pipeline is containerized using Docker, orchestrated with Docker Compose, and monitored with Prometheus and Grafana. It was developed and tested on Windows using WSL (Windows Subsystem for Linux) and PowerShell.

## Overview

- **Dataset**: `fraud_combined.csv` (derived from Kaggle's "Fraud Detection" dataset by kartik2112).
- **Pipeline**: Extraction → Ingestion → Processing → Serving.
- **Monitoring**: Prometheus, Postgres Exporter, and Grafana.
- **Orchestration**: Scripts `run_pipeline.sh` and `quarterly_pipeline.sh`.
- **Environment**: Developed on Windows with WSL (Ubuntu) and PowerShell for command-line operations.

## Architecture
    
    [Data Source: Kaggle]
    |
    [Extraction (Docker: extraction)]
    |--> Generates fraud_combined.csv
    |
    [Ingestion (Docker: ingestion)]
    |--> Loads data into raw_data (PostgreSQL)
    |
    [Processing (Docker: processing)]
    |--> Aggregates data into table_YYYY_QN (PostgreSQL)
    |
    [Serving (Docker: serving)]
    |--> Exposes aggregated data via FastAPI
    |
    [Monitoring]
    |--> Prometheus
    |--> Postgres Exporter
    |--> Grafana
- **Storage**: PostgreSQL container (`storage`) stores raw and aggregated data.
- **Network**: All services communicate via the `app-network` Docker network.

## Prerequisites

- **Operating System**: Windows with WSL (Ubuntu recommended) or a Linux environment.
- **Tools**:
  - [Docker](https://docs.docker.com/get-docker/) and [Docker Compose](https://docs.docker.com/compose/install/).
  - [Git](https://git-scm.com/downloads) for version control.
  - PowerShell for Windows command-line operations.
  - WSL (e.g., Ubuntu) for running shell scripts.
- **Kaggle API**: Install the Kaggle CLI (`pip install kaggle`) and configure `~/.kaggle/kaggle.json` with your credentials.
- **PostgreSQL Driver**: Included via Docker images.

## Installation

1. **Clone the Repository**:
   - Open PowerShell and run:
        ```powershell
        git clone https://github.com/my_username/batch_architecture.git
        cd batch_architecture
     
2. **Configure Environment Variables:**

    - rename .env.example to .env
    - Edit .env with your credentials (e.g., Kaggle username/key, PostgreSQL user/password)

    ```text
    KAGGLE_USERNAME=your_kaggle_username
    KAGGLE_KEY=your_kaggle_key
    DB_NAME=fraud_db
    DB_USER=fraud_user
    DB_PASSWORD=your_secure_password
    DB_HOST=storage
    DB_PORT=5432
    DB_URL=postgresql://fraud_user:your_secure_password@storage:5432/fraud_db


- Note: .env is ignored by .gitignore to keep my credentials secure.


3. **Start Docker Services**
    - Ensure Docker Desktop is running.

    
## Run the Full Pipeline

Execute "run_pipeline.sh" to process all quarters (2019_Q1 to 2020_Q4) with a 2-second delay between each quarter:
In WSL (Ubuntu):

    chmod +x run_pipeline.sh
    ./run_pipeline.sh


- This script:

  - Runs extraction to download and combine the dataset.
  - Runs ingestion and processing for each quarter.
  - Starts serving, prometheus, postgres-exporter, and grafana.
  - Verifies data via API calls.

## Run a specific Quarter

Execute quarterly_pipeline.sh for a specific quarter (2019_Q1, 2019_Q2, 2019_Q3, 2019_Q4, 2020_Q1, 2020_Q2, 2020_Q3, 2020_Q4):

In WSL for 2019_Q1:

    chmod +x quarterly_pipeline.sh
    ./quarterly_pipeline.sh 2019 1

- This script makes the same as "run_pipeline.sh" but only for a specified quarter:

## Access the API
Open a browser or use PowerShell:

    Invoke-WebRequest http://localhost:8000/aggregated-data/2019_Q1
    
- It returns JSON with aggregated data for 2019_Q1.
- Or use /aggregated-data/all for all quarters.


## Monitor with Grafana

- Open http://localhost:3000 in a browser.
- Login with admin/admin.
- Add a Prometheus data source (http://prometheus:9090) and import a dashboard (e.g., ID 9628 for PostgreSQL).

## Services

- Extraction (extraction):
Downloads the Kaggle dataset and combines fraudTrain.csv and fraudTest.csv into fraud_combined.csv.
Files: extract.py, Dockerfile, requirements.txt.


- Storage (storage):
Runs PostgreSQL to store raw data (raw_data) and aggregated data (table_YYYY_QN).
File: init.sql.


- Ingestion (ingestion):
Uses Spark to load fraud_combined.csv into raw_data, filtered by quarter.
Files: ingest.py, Dockerfile, requirements.txt.


- Processing (processing):
Uses Spark to aggregate data by category into table_YYYY_QN.
Files: process.py, Dockerfile, requirements.txt.


- Serving (serving):
Exposes aggregated data via a FastAPI API (e.g., /aggregated-data/2019_Q1).
Files: serve.py, Dockerfile, requirements.txt.


- Monitoring:

    - Prometheus: Collects metrics.

    - Postgres Exporter: Exports PostgreSQL metrics (port 9187).

    - Grafana: Visualizes metrics.

      - Files: prometheus.yml, postgres_exporter.yml.


## Scheduling with Cron

Configure quarterly_pipeline.sh to run quarterly using Cron in WSL:

- Edit the crontab in WSL with: 
    
        crontab -e
- Add an entry (e.g., 1st of January, April, July, October at 00:00):
  
      0 0 1 1,4,7,10 * /c/Users/batch_architecture/quarterly_pipeline.sh $(cat /tmp/quarter.txt) >> /c/Users/batch_architecture/cron.log 2>&1

- Update /tmp/quarter.txt with the next quarter (e.g., 2020 1 for Q1).

