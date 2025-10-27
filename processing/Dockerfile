# Use PySpark base image
FROM jupyter/pyspark-notebook:latest

# Set working directory
WORKDIR /app

# Copy requirements and install dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY process.py .

# Run Spark job with PostgreSQL driver and memory settings
CMD ["spark-submit", "--packages", "org.postgresql:postgresql:42.7.4", "--conf", "spark.driver.memory=3g", "--conf", "spark.executor.memory=3g", "/app/process.py"]