from pyspark.sql import SparkSession
from pyspark.sql.functions import to_timestamp, col, year, quarter
import os
import sys

# Check command-line arguments
if len(sys.argv) != 3:
    print("Error: Please provide year and quarter (e.g., spark-submit ingest.py 2019 1)")
    sys.exit(1)

year_arg = int(sys.argv[1])
quarter_arg = int(sys.argv[2])

# Create Spark Session
spark = SparkSession.builder \
    .appName(f"IngestionFraud_{year_arg}_Q{quarter_arg}") \
    .getOrCreate()

# Path to CSV file (mounted via Docker)
csv_file = "/app/data/fraud_combined.csv"
spark_df = spark.read.csv(csv_file, header=True, inferSchema=True)

# Select columns and add year, quarter
columns = ["trans_date_trans_time", "cc_num", "merchant", "category", "amt", "lat", "long", "city_pop", "unix_time", "merch_lat", "merch_long", "is_fraud"]
spark_df = spark_df.select(columns) \
                   .withColumn("trans_date_trans_time", to_timestamp(col("trans_date_trans_time"), "yyyy-MM-dd HH:mm:ss")) \
                   .withColumn("is_fraud", col("is_fraud").cast("boolean")) \
                   .withColumn("year", year(col("trans_date_trans_time"))) \
                   .withColumn("quarter", quarter(col("trans_date_trans_time"))) \
                   .filter((col("year") == year_arg) & (col("quarter") == quarter_arg))

# Write to raw_data table via JDBC
properties = {
    "user": os.environ.get("DB_USER"),
    "password": os.environ.get("DB_PASSWORD"),
    "driver": "org.postgresql.Driver"
}
spark_df.write.jdbc("jdbc:postgresql://storage:5432/fraud_db", "raw_data", mode="append", properties=properties)

print(f"Ingestion completed for {year_arg}_Q{quarter_arg}")
spark.stop()