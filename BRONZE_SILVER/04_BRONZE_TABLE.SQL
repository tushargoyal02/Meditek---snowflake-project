create or replace table visitdb.bronze.bronze_json_01(
raw variant,
source_file varchar(50),
load_timestamp timestamp_ntz default current_timestamp
);