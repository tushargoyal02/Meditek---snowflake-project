--creating stage for they parquet 
create or replace stage parquet
url = 's3://meditek-snowflake-project/parquet/'
storage_integration = s3_parquets;

-- getting aws external id
desc integration s3_parquets;
desc stage parquet;
-- listing stage 
list @parquet;