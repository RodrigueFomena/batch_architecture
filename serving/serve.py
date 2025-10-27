from fastapi import FastAPI
import psycopg2
from psycopg2.extras import RealDictCursor
import os

app = FastAPI()

@app.on_event("startup")
def startup():
    print("Application startup complete")

@app.get("/aggregated-data/{year}_Q{quarter}")
def get_aggregated_data(year: int, quarter: int):
    conn = psycopg2.connect(
        dbname=os.environ.get("DB_NAME"),
        user=os.environ.get("DB_USER"),
        password=os.environ.get("DB_PASSWORD"),
        host="storage"
    )
    cur = conn.cursor(cursor_factory=RealDictCursor)
    table_name = f"table_{year}_Q{quarter}"
    cur.execute(f"SELECT * FROM {table_name}")
    data = cur.fetchall()
    cur.close()
    conn.close()
    if data:
        return data
    else:
        return {"error": "No data for this quarter"}

@app.get("/aggregated-data/all")
def get_all_aggregated_data():
    conn = psycopg2.connect(
        dbname=os.environ.get("DB_NAME"),
        user=os.environ.get("DB_USER"),
        password=os.environ.get("DB_PASSWORD"),
        host="storage"
    )
    cur = conn.cursor(cursor_factory=RealDictCursor)
    quarters = [
        "2019_Q1", "2019_Q2", "2019_Q3", "2019_Q4",
        "2020_Q1", "2020_Q2", "2020_Q3", "2020_Q4"
    ]
    all_data = {}
    for q in quarters:
        year, quarter = q.split("_Q")
        table_name = f"table_{year}_Q{quarter}"
        cur.execute(f"SELECT * FROM {table_name}")
        all_data[q] = cur.fetchall()
    cur.close()
    conn.close()
    return all_data