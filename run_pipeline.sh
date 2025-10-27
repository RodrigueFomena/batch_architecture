#!/bin/bash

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

# Define quarters to process (2019_Q1 to 2020_Q4)
quarters=(
    "2019 1"
    "2019 2"
    "2019 3"
    "2019 4"
    "2020 1"
    "2020 2"
    "2020 3"
    "2020 4"
)

# Process each quarter with 2-second delay
for q in "${quarters[@]}"; do
    year=$(echo $q | cut -d' ' -f1)
    quarter=$(echo $q | cut -d' ' -f2)
    echo "Processing ${year}_Q${quarter}..."

    # Run ingestion
    docker-compose run --rm ingestion spark-submit --packages org.postgresql:postgresql:42.7.4 --conf spark.driver.memory=3g --conf spark.executor.memory=3g /app/ingest.py $year $quarter
    if [ $? -ne 0 ]; then
        echo "Error during ingestion for ${year}_Q${quarter}"
        exit 1
    fi

    # Run processing
    docker-compose run --rm processing spark-submit --packages org.postgresql:postgresql:42.7.4 --conf spark.driver.memory=3g --conf spark.executor.memory=3g /app/process.py $year $quarter
    if [ $? -ne 0 ]; then
        echo "Error during processing for ${year}_Q${quarter}"
        exit 1
    fi

    # Start serving, prometheus, postgres-exporter, and grafana
    echo "Starting serving and monitoring services..."
    docker-compose up -d serving prometheus postgres-exporter grafana


    # Verify data
    echo "Verifying data for ${year}_Q${quarter}..."
    docker exec batch_architecture-storage-1 psql -U fraud_user -d fraud_db -c "SELECT year, quarter, COUNT(*) FROM raw_data WHERE year = $year AND quarter = $quarter GROUP BY year, quarter;"
    docker exec batch_architecture-storage-1 psql -U fraud_user -d fraud_db -c "SELECT * FROM table_${year}_Q${quarter} LIMIT 5;"

    # Verify API
    echo "Verifying API for ${year}_Q${quarter}..."
    curl http://localhost:8000/aggregated-data/${year}_Q${quarter}

    # Delay between quarters
    sleep 2
done


echo "Pipeline completed successfully"