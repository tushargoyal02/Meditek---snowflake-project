-- creating table for parquet file 2
-- for device vitals
create or replace table bronze_device_vitals (
    data variant,
ingestion_time timestamp_ntz default current_timestamp(),
ingestion_file varchar(100)
);

-- for lab results
create or replace table bronze_lab_results (
    data variant,
 ingestion_time timestamp_ntz default current_timestamp(),
    ingestion_file varchar(100)
);