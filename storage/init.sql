-- Create raw_data table to store raw fraud detection data
CREATE TABLE IF NOT EXISTS raw_data (
    trans_date_trans_time TIMESTAMP,
    cc_num BIGINT,
    merchant VARCHAR(255),
    category VARCHAR(255),
    amt FLOAT,
    lat FLOAT,
    long FLOAT,
    city_pop INTEGER,
    unix_time BIGINT,
    merch_lat FLOAT,
    merch_long FLOAT,
    is_fraud BOOLEAN,
    year INTEGER,
    quarter INTEGER
);

-- Create aggregated tables for each quarter (2019_Q1 to 2020_Q4)
CREATE TABLE IF NOT EXISTS table_2019_Q1 (
    category VARCHAR(255),
    total_amount FLOAT,
    fraud_count INTEGER,
    total_count INTEGER
);

CREATE TABLE IF NOT EXISTS table_2019_Q2 (
    category VARCHAR(255),
    total_amount FLOAT,
    fraud_count INTEGER,
    total_count INTEGER
);

CREATE TABLE IF NOT EXISTS table_2019_Q3 (
    category VARCHAR(255),
    total_amount FLOAT,
    fraud_count INTEGER,
    total_count INTEGER
);

CREATE TABLE IF NOT EXISTS table_2019_Q4 (
    category VARCHAR(255),
    total_amount FLOAT,
    fraud_count INTEGER,
    total_count INTEGER
);

CREATE TABLE IF NOT EXISTS table_2020_Q1 (
    category VARCHAR(255),
    total_amount FLOAT,
    fraud_count INTEGER,
    total_count INTEGER
);

CREATE TABLE IF NOT EXISTS table_2020_Q2 (
    category VARCHAR(255),
    total_amount FLOAT,
    fraud_count INTEGER,
    total_count INTEGER
);

CREATE TABLE IF NOT EXISTS table_2020_Q3 (
    category VARCHAR(255),
    total_amount FLOAT,
    fraud_count INTEGER,
    total_count INTEGER
);

CREATE TABLE IF NOT EXISTS table_2020_Q4 (
    category VARCHAR(255),
    total_amount FLOAT,
    fraud_count INTEGER,
    total_count INTEGER
);