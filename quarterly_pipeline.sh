#!/bin/bash

# Check command-line arguments
if [ $# -ne 2 ]; then
    echo "Error: Please provide year and quarter (e.g., ./quarterly_pipeline.sh 2019 1)"
    exit 1
fi

year=$1
quarter=$2

# Start storage service
echo "Starting storage service..."
docker-compose up -d storage

# Wait for storage to be healthy
echo "Waiting for storage to be ready..."
until docker inspect --format='{{.State.Health.Status}}' batch_architecture-storage-1 | grep -q "healthy"; do
    sleep 1
done
echo "Storage is ready."

# Run extraction
echo "Running extraction..."
docker-compose run --rm extraction
if [ $? -ne 0 ]; then
    echo "Error during extraction"
    exit 1
fi


# Run ingestion for the specified quarter
echo "Running ingestion for ${year}_Q${quarter}..."
docker-compose run --rm ingestion spark-submit --packages org.postgresql:postgresql:42.7.4 --conf spark.driver.memory=3g --conf spark.executor.memory=3g /app/ingest.py $year $quarter
if [ $? -ne 0 ]; then
    echo "Error during ingestion for ${year}_Q${quarter}"
    exit 1
fi

# Run processing for the specified quarter
echo "Running processing for ${year}_Q${quarter}..."
docker-compose run --rm processing spark-submit --packages org.postgresql:postgresql:42.7.4 --conf spark.driver.memory=3g --conf spark.executor.memory=3g /app/process.py $year $quarter
if [ $? -ne 0 ]; then
    echo "Error during processing for ${year}_Q${quarter}"
    exit 1
fi


# Run serving,  prometheus, postgres-exporter, grafana
docker-compose up -d serving prometheus postgres-exporter grafana

# Wait for FastAPI to be ready
echo "Waiting for FastAPI to be ready..."
until curl -s http://localhost:8000/aggregated-data/${year}_Q${quarter} > /dev/null; do
    echo "FastAPI not ready, waiting 2 seconds..."
    sleep 2
done


# Verify data
echo "Verifying data for ${year}_Q${quarter}..."
docker exec batch_architecture-storage-1 psql -U fraud_user -d fraud_db -c "SELECT year, quarter, COUNT(*) FROM raw_data WHERE year = $year AND quarter = $quarter GROUP BY year, quarter;"
docker exec batch_architecture-storage-1 psql -U fraud_user -d fraud_db -c "SELECT * FROM table_${year}_Q${quarter} LIMIT 5;"

# Verify API
echo "Verifying API for ${year}_Q${quarter}..."
curl http://localhost:8000/aggregated-data/${year}_Q${quarter}

echo "Quarterly pipeline completed for ${year}_Q${quarter}"