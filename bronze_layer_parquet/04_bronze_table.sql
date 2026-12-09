

-- creating bronze table for device vitals
create or replace table EXT_DEVICE_VITALS (
    data variant,
    ingestion_time timestamp_ntz default current_timestamp(),
    ingestion_file varchar(100)
);

-- creating bronze table for lab results
create or replace table LAB_RESULTS_RAW (
    data variant,
    ingestion_time timestamp_ntz default current_timestamp(),
    ingestion_file varchar(100)
);