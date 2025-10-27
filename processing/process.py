from pyspark.sql import SparkSession
from pyspark.sql.functions import col, sum as spark_sum, avg as spark_avg, count as spark_count
import os
import sys

# Check command-line arguments
if len(sys.argv) != 3:
    print("Error: Please provide year and quarter (e.g., spark-submit process.py 2019 1)")
    sys.exit(1)

year_arg = int(sys.argv[1])
quarter_arg = int(sys.argv[2])

# Create Spark Session
spark = SparkSession.builder \
    .appName(f"ProcessingFraud_{year_arg}_Q{quarter_arg}") \
    .getOrCreate()

# Read from raw_data table via JDBC
properties = {
    "user": os.environ.get("DB_USER"),
    "password": os.environ.get("DB_PASSWORD"),
    "driver": "org.postgresql.Driver"
}
spark_df = spark.read.jdbc("jdbc:postgresql://storage:5432/fraud_db", "raw_data", properties=properties)

# Select relevant columns and filter by quarter
selected_columns = ["amt", "city_pop", "is_fraud", "trans_date_trans_time", "category", "year", "quarter"]
spark_df = spark_df.select(selected_columns) \
                   .filter((col("year") == year_arg) & (col("quarter") == quarter_arg))

# Perform quarterly aggregations
aggregated_df = spark_df.groupBy("category", "year", "quarter") \
                        .agg(
                            spark_sum("amt").alias("total_amt"),
                            spark_avg("amt").alias("avg_amt"),
                            spark_count("amt").alias("transaction_count"),
                            spark_sum(col("is_fraud").cast("integer")).alias("fraud_count")
                        ) \
                        .withColumn("fraud_rate", col("fraud_count") / col("transaction_count"))

# Write to corresponding table (e.g., table_2019_Q1)
table_name = f"table_{year_arg}_Q{quarter_arg}"
aggregated_df.write.jdbc(f"jdbc:postgresql://storage:5432/fraud_db", table_name, mode="overwrite", properties=properties)

print(f"Processing completed for {table_name}")
spark.stop()