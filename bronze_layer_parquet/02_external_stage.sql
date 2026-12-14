

-- creating stage for parquet files
create or replace stage Meditek_stage
url = 's3://meditek-snowflake-project/parquet/'
storage_integration = s3_integration;

-- getting aws external id
desc integration s3_integration;
desc stage Meditek_stage;
-- listing stage 
list @Meditek_stage;